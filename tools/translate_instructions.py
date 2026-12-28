#!/usr/bin/env python3
"""
Translate INSTRUCTIONS.md (English source) into all 20 localized INSTRUCTIONS_*.md
files using Google Translate via tools/translate_ts.py, preserving Markdown syntax,
code blocks, inline code, {ICON:...} placeholders, raw HTML badges, and link targets.

Usage:
  python3 tools/translate_instructions.py
  python3 tools/translate_instructions.py --langs de fr es
"""

import argparse
import concurrent.futures
import re
import sys
import threading
import time
from pathlib import Path

ROOT_DIR = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT_DIR / "tools"))

from translate_ts import google_translate  # noqa: E402

SOURCE_FILE = ROOT_DIR / "INSTRUCTIONS.md"

LANG_MAP = {
    "ar": "ar",
    "bg": "bg",
    "cs": "cs",
    "da": "da",
    "de": "de",
    "el": "el",
    "es": "es",
    "fi": "fi",
    "fr": "fr",
    "hu": "hu",
    "it": "it",
    "nl": "nl",
    "no": "no",
    "pt": "pt",
    "ro": "ro",
    "sk": "sk",
    "sv": "sv",
    "tr": "tr",
    "uk": "uk",
    "zh": "zh-CN",
}

_PRINT_LOCK = threading.Lock()


def log(msg: str) -> None:
    with _PRINT_LOCK:
        print(msg, flush=True)


def protect_inline(text: str) -> tuple[str, dict[str, str]]:
    """Replace inline code, {ICON:...}, and Markdown link targets with safe tokens."""
    tokens: dict[str, str] = {}

    def stash(value: str) -> str:
        key = f"[[KVP{len(tokens)}]]"
        tokens[key] = value
        return key

    # Inline code spans (`...`)
    text = re.sub(r"`[^`\n]+`", lambda m: stash(m.group(0)), text)
    # Icon placeholders ({ICON:...})
    text = re.sub(r"\{ICON:[^}\n]+\}", lambda m: stash(m.group(0)), text)
    # Raw HTML tags left inline (e.g. <br/>, <a ...>, </a>)
    text = re.sub(r"<[^>\n]+>", lambda m: stash(m.group(0)), text)
    # Markdown link targets: ](target) -> ](TOKEN)
    text = re.sub(r"\]\(([^)\n]+)\)", lambda m: "](" + stash(m.group(1)) + ")", text)
    return text, tokens


def restore_inline(text: str, tokens: dict[str, str]) -> str:
    """Restore stashed tokens, tolerating minor whitespace inserted by Google Translate."""
    for key, val in tokens.items():
        if key in text:
            text = text.replace(key, val)
        else:
            idx = key[5:-2]
            pattern = re.compile(rf"\[\s*\[?\s*KVP\s*{idx}\s*\]?\s*\]", re.IGNORECASE)
            text = pattern.sub(lambda _, v=val: v, text)
    return text


def translate_line(line: str, target_lang: str) -> str:
    stripped = line.strip()
    if not stripped:
        return line
    # Horizontal rules and table separator lines
    if re.match(r"^(-{3,}|\*{3,}|_{3,})$", stripped):
        return line
    if re.match(r"^\|[\s:\-|]+\|$", stripped):
        return line
    # Standalone raw HTML lines (e.g. Buy Me a Coffee badge)
    if re.match(r"^<a\s+[^>]*>.*</a>$", stripped, re.IGNORECASE):
        return line
    # Standalone GitHub alert markers
    if re.match(r"^>\s*\[![A-Z]+\]\s*$", stripped):
        return line

    # Table row: translate cell-by-cell
    if stripped.startswith("|") and stripped.endswith("|") and "|" in stripped[1:-1]:
        leading = line[: len(line) - len(line.lstrip())]
        inner = stripped[1:-1]
        cells = inner.split("|")
        out_cells = []
        for cell in cells:
            c_strip = cell.strip()
            if not c_strip:
                out_cells.append(" ")
                continue
            protected, tokens = protect_inline(c_strip)
            tr = google_translate(protected, target_lang, "en").strip()
            out_cells.append(" " + restore_inline(tr, tokens) + " ")
        return leading + "|" + "|".join(out_cells) + "|"

    # Preserve Markdown structural prefixes
    prefix_match = re.match(
        r"^(\s*(?:#{1,6}\s+|>\s*(?:\[![A-Z]+\]\s*)?|[-*+]\s+|\d+\.\s+))",
        line,
    )
    prefix = prefix_match.group(1) if prefix_match else line[: len(line) - len(line.lstrip())]
    body = line[len(prefix) :]
    if not body.strip():
        return line

    protected, tokens = protect_inline(body)
    translated = google_translate(protected, target_lang, "en")
    translated = restore_inline(translated, tokens)
    return prefix + translated


def split_into_segments(text: str) -> list[tuple[bool, str]]:
    """Return list of (is_code_block, content) segments."""
    segments: list[tuple[bool, str]] = []
    lines = text.splitlines(keepends=False)
    buf: list[str] = []
    in_code = False
    fence_re = re.compile(r"^\s*```")

    for line in lines:
        if fence_re.match(line):
            if not in_code:
                if buf:
                    segments.append((False, "\n".join(buf)))
                    buf = []
                in_code = True
                buf.append(line)
            else:
                buf.append(line)
                segments.append((True, "\n".join(buf)))
                buf = []
                in_code = False
        else:
            buf.append(line)

    if buf:
        segments.append((in_code, "\n".join(buf)))
    return segments


def translate_chunk_lines(lines: list[str], target_lang: str, max_chars: int = 3800) -> list[str]:
    """Translate a list of non-code Markdown lines in batches joined by unique newline markers."""
    result: list[str] = [""] * len(lines)
    translatable_indices: list[int] = []
    batches: list[list[int]] = []
    current_batch: list[int] = []
    current_len = 0

    for idx, line in enumerate(lines):
        stripped = line.strip()
        is_table = stripped.startswith("|") and stripped.endswith("|") and "|" in stripped[1:-1]
        is_passthrough = (
            not stripped
            or bool(re.match(r"^(-{3,}|\*{3,}|_{3,})$", stripped))
            or bool(re.match(r"^\|[\s:\-|]+\|$", stripped))
            or bool(re.match(r"^<a\s+[^>]*>.*</a>$", stripped, re.IGNORECASE))
            or bool(re.match(r"^>\s*\[![A-Z]+\]\s*$", stripped))
        )
        if is_passthrough:
            result[idx] = line
            continue
        if is_table:
            result[idx] = translate_line(line, target_lang)
            continue

        translatable_indices.append(idx)
        line_len = len(line) + 12
        if current_batch and current_len + line_len > max_chars:
            batches.append(current_batch)
            current_batch = []
            current_len = 0
        current_batch.append(idx)
        current_len += line_len

    if current_batch:
        batches.append(current_batch)

    sep = "\n[[KVLN]]\n"
    for batch in batches:
        prefixes: list[str] = []
        protected_bodies: list[str] = []
        all_tokens: list[dict[str, str]] = []
        for idx in batch:
            line = lines[idx]
            prefix_match = re.match(
                r"^(\s*(?:#{1,6}\s+|>\s*(?:\[![A-Z]+\]\s*)?|[-*+]\s+|\d+\.\s+))",
                line,
            )
            prefix = prefix_match.group(1) if prefix_match else line[: len(line) - len(line.lstrip())]
            body = line[len(prefix) :]
            protected, tokens = protect_inline(body)
            prefixes.append(prefix)
            protected_bodies.append(protected)
            all_tokens.append(tokens)

        joined = sep.join(protected_bodies)
        tr_joined = google_translate(joined, target_lang, "en")
        parts = re.split(r"\s*\[\s*\[\s*KVLN\s*\]\s*\]\s*", tr_joined)

        if len(parts) == len(batch):
            for i, idx in enumerate(batch):
                result[idx] = prefixes[i] + restore_inline(parts[i].strip(), all_tokens[i])
        else:
            # Fallback to line-by-line if the batch delimiter was altered
            for idx in batch:
                result[idx] = translate_line(lines[idx], target_lang)

    return result


def translate_manual(code: str, google_lang: str, source_text: str) -> None:
    t0 = time.monotonic()
    out_path = ROOT_DIR / f"INSTRUCTIONS_{code}.md"
    segments = split_into_segments(source_text)
    out_parts: list[str] = []

    for is_code, content in segments:
        if is_code:
            out_parts.append(content)
        else:
            translated_lines = translate_chunk_lines(content.splitlines(), google_lang)
            out_parts.append("\n".join(translated_lines))

    final_text = "\n".join(out_parts) + "\n"
    out_path.write_text(final_text, encoding="utf-8")
    elapsed = time.monotonic() - t0
    log(f"[OK] {out_path.name} ({google_lang}) in {elapsed:.1f}s")


def main() -> int:
    parser = argparse.ArgumentParser(description="Translate INSTRUCTIONS.md to INSTRUCTIONS_*.md")
    parser.add_argument("--langs", nargs="*", help="Subset of language codes (e.g. de fr es)")
    parser.add_argument("--workers", type=int, default=4, help="Parallel worker threads (default: 4)")
    args = parser.parse_args()

    if not SOURCE_FILE.is_file():
        print(f"Source file not found: {SOURCE_FILE}", file=sys.stderr)
        return 1

    targets = {k: v for k, v in LANG_MAP.items() if not args.langs or k in args.langs}
    if not targets:
        print("No matching target languages.", file=sys.stderr)
        return 1

    source_text = SOURCE_FILE.read_text(encoding="utf-8")
    log(f"Translating {SOURCE_FILE.name} into {len(targets)} languages ({args.workers} workers)...")

    failed: list[str] = []
    with concurrent.futures.ThreadPoolExecutor(max_workers=args.workers) as pool:
        futures = {
            pool.submit(translate_manual, code, glang, source_text): code
            for code, glang in targets.items()
        }
        for fut in concurrent.futures.as_completed(futures):
            code = futures[fut]
            try:
                fut.result()
            except Exception as exc:
                log(f"[FAIL] INSTRUCTIONS_{code}.md: {exc}")
                failed.append(code)

    if failed:
        log(f"Failed languages: {', '.join(sorted(failed))}")
        return 1
    log("All manual translations completed.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
