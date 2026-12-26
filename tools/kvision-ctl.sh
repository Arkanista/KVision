#!/usr/bin/env bash
# ==============================================================================
# KVision VMS - Remote SSH Control Script
# Start, stop, restart, and inspect KVision inside a target user's graphical
# session (Wayland or X11) over SSH.
# ==============================================================================
set -euo pipefail

readonly FLATPAK_APP_ID="io.github.arkanista.KVision"
if [[ -f "${BASH_SOURCE[0]:-}" ]]; then
    readonly SCRIPT_NAME="$(basename "${BASH_SOURCE[0]}")"
else
    readonly SCRIPT_NAME="kvision-ctl"
fi

TARGET_USER=""
TARGET_UID=""
TARGET_HOME=""
BIN_OVERRIDE="${KVISION_BIN:-}"
USE_FLATPAK=0
CONFIG_PATH=""
ACTIVATE_SESSION=0
FORCE_KILL=0
TIMEOUT_SECS=10
INSTALL_LOCAL=0
CUSTOM_PREFIX=""
GIT_REF="master"
TMP_DOWNLOAD=""
COMMAND=""
EXTRA_ARGS=()

cleanup_tmp() {
    if [[ -n "${TMP_DOWNLOAD:-}" ]]; then
        rm -f "$TMP_DOWNLOAD"
    fi
}
trap cleanup_tmp EXIT

is_piped_execution() {
    [[ ! -f "${BASH_SOURCE[0]:-}" ]]
}

IS_FLATPAK=0
KVISION_CMD=()
LAUNCH_ARGS=()
MATCH_NAME="kvision"

SESSION_ID=""
SESSION_TYPE=""
SESSION_ACTIVE=""
SESSION_DISPLAY=""

usage() {
    cat <<EOF
Usage:
  ${SCRIPT_NAME} [options] <start|stop|restart|status|install|update|uninstall> [-- <kvision args...>]

Commands:
  start      Launch KVision in the target user's graphical session (Wayland/X11).
  stop       Gracefully stop KVision (main + auxiliary windows) for the target user.
  restart    Stop (if running) and start KVision for the target user.
  status     Show KVision status and detected graphical session for the target user.
  install    Install globally to /usr/local/bin/kvision-ctl (or ~/.local/bin/kvision-ctl with --local).
  update     Download and install the latest version from GitHub.
  uninstall  Remove installed kvision-ctl from /usr/local/bin (or ~/.local/bin with --local).

Options:
  -u, --user <username>   Target Linux user account (default: current user).
  -b, --bin <path>        Path to kvision binary or AppImage (default: auto-detect).
  --flatpak               Use 'flatpak run ${FLATPAK_APP_ID}'.
  -c, --config <path>     Custom KVision config path (passed to KVision and status checks).
  --activate              Switch active VT/display to target user's session via 'loginctl activate'.
  --force                 With stop/restart: send SIGKILL if KVision does not exit within timeout.
  --timeout <seconds>     Timeout in seconds for start/stop wait (default: 10).
  --local                 With install/update/uninstall: target ~/.local/bin/kvision-ctl without sudo (useful on NixOS).
  --prefix <dir>          Custom install directory (default: /usr/local/bin, or ~/.local/bin with --local).
  --ref <branch|tag>      Git branch or tag for remote install/update (default: master).
  --uninstall             Alias for the 'uninstall' command.
  -h, --help              Show usage help.

Environment variables:
  KVISION_BIN             Default path to kvision binary or AppImage.
  KVISION_CTL_URL         Override download URL for remote install/update (mirrors/testing).

Global install from GitHub:
  curl -fsSL https://raw.githubusercontent.com/Arkanista/KVision/master/tools/kvision-ctl.sh | bash
  curl -fsSL https://raw.githubusercontent.com/Arkanista/KVision/master/tools/kvision-ctl.sh | bash -s -- --local

Examples:
  ${SCRIPT_NAME} -u user start -- -f -k
  ${SCRIPT_NAME} -u user status
  ${SCRIPT_NAME} -u user --activate restart
  ${SCRIPT_NAME} -u user --force stop
  ${SCRIPT_NAME} update
  ${SCRIPT_NAME} uninstall
EOF
}

die() {
    echo "[-] Error: $*" >&2
    exit 1
}

parse_args() {
    while [[ $# -gt 0 ]]; do
        case "$1" in
            --)
                shift
                EXTRA_ARGS+=("$@")
                break
                ;;
            -u|--user)
                [[ $# -ge 2 ]] || die "Option $1 requires a username."
                TARGET_USER="$2"
                shift 2
                ;;
            --user=*)
                TARGET_USER="${1#*=}"
                shift
                ;;
            -b|--bin)
                [[ $# -ge 2 ]] || die "Option $1 requires a path."
                BIN_OVERRIDE="$2"
                shift 2
                ;;
            --bin=*)
                BIN_OVERRIDE="${1#*=}"
                shift
                ;;
            --flatpak)
                USE_FLATPAK=1
                shift
                ;;
            -c|--config)
                [[ $# -ge 2 ]] || die "Option $1 requires a config file path."
                CONFIG_PATH="$2"
                shift 2
                ;;
            --config=*)
                CONFIG_PATH="${1#*=}"
                shift
                ;;
            --activate)
                ACTIVATE_SESSION=1
                shift
                ;;
            --force)
                FORCE_KILL=1
                shift
                ;;
            --timeout)
                [[ $# -ge 2 ]] || die "Option $1 requires a number of seconds."
                TIMEOUT_SECS="$2"
                shift 2
                ;;
            --timeout=*)
                TIMEOUT_SECS="${1#*=}"
                shift
                ;;
            --local)
                INSTALL_LOCAL=1
                shift
                ;;
            --prefix)
                [[ $# -ge 2 ]] || die "Option $1 requires a directory path."
                CUSTOM_PREFIX="$2"
                shift 2
                ;;
            --prefix=*)
                CUSTOM_PREFIX="${1#*=}"
                shift
                ;;
            --ref)
                [[ $# -ge 2 ]] || die "Option $1 requires a git branch or tag."
                GIT_REF="$2"
                shift 2
                ;;
            --ref=*)
                GIT_REF="${1#*=}"
                shift
                ;;
            --uninstall)
                if [[ -n "$COMMAND" ]]; then
                    die "Multiple commands specified: '$COMMAND' and 'uninstall'."
                fi
                COMMAND="uninstall"
                shift
                ;;
            -h|--help)
                usage
                exit 0
                ;;
            start|stop|restart|status|install|update|uninstall)
                if [[ -n "$COMMAND" ]]; then
                    die "Multiple commands specified: '$COMMAND' and '$1'."
                fi
                COMMAND="$1"
                shift
                ;;
            -*)
                die "Unknown option: '$1'. Run '${SCRIPT_NAME} --help' for usage."
                ;;
            *)
                die "Unknown argument: '$1'. Run '${SCRIPT_NAME} --help' for usage."
                ;;
        esac
    done

    if [[ -z "$COMMAND" ]]; then
        if is_piped_execution; then
            COMMAND="install"
        else
            usage >&2
            exit 1
        fi
    fi

    if ! [[ "$TIMEOUT_SECS" =~ ^[0-9]+$ ]] || [[ "$TIMEOUT_SECS" -lt 1 ]]; then
        die "Invalid --timeout value '${TIMEOUT_SECS}': must be a positive integer."
    fi

    if [[ "$USE_FLATPAK" -eq 1 && -n "$BIN_OVERRIDE" ]]; then
        die "Options --flatpak and --bin cannot be used together."
    fi
}

resolve_target_user() {
    if [[ -z "$TARGET_USER" ]]; then
        TARGET_USER="$(id -un)"
    fi

    if ! TARGET_UID="$(id -u "$TARGET_USER" 2>/dev/null)"; then
        die "User '${TARGET_USER}' does not exist."
    fi

    local passwd_entry
    passwd_entry="$(getent passwd "$TARGET_USER" 2>/dev/null || true)"
    TARGET_HOME="$(printf '%s' "$passwd_entry" | cut -d: -f6)"
    if [[ -z "$TARGET_HOME" ]]; then
        die "Could not determine home directory for user '${TARGET_USER}'."
    fi
}

run_as_user() {
    local current_uid
    current_uid="$(id -u)"
    if [[ "$current_uid" -eq "$TARGET_UID" ]]; then
        env HOME="$TARGET_HOME" "$@"
    elif [[ "$current_uid" -eq 0 ]]; then
        if command -v runuser >/dev/null 2>&1; then
            runuser -u "$TARGET_USER" -- env HOME="$TARGET_HOME" "$@"
        else
            su -s /bin/sh "$TARGET_USER" -c 'exec env "$@"' -- "HOME=$TARGET_HOME" "$@"
        fi
    else
        command -v sudo >/dev/null 2>&1 || die "sudo is required to act as user '${TARGET_USER}'."
        sudo -H -u "$TARGET_USER" -- env HOME="$TARGET_HOME" "$@"
    fi
}

run_as_root() {
    if [[ "$(id -u)" -eq 0 ]]; then
        "$@"
    else
        command -v sudo >/dev/null 2>&1 || die "sudo is required to run: $*"
        sudo "$@"
    fi
}

resolve_kvision_cmd() {
    if [[ "$USE_FLATPAK" -eq 1 ]]; then
        command -v flatpak >/dev/null 2>&1 || die "flatpak is not installed."
        if ! flatpak info "$FLATPAK_APP_ID" >/dev/null 2>&1; then
            if ! run_as_user flatpak info "$FLATPAK_APP_ID" >/dev/null 2>&1; then
                die "Flatpak app '${FLATPAK_APP_ID}' is not installed for system or user '${TARGET_USER}'."
            fi
        fi
        KVISION_CMD=("flatpak" "run" "$FLATPAK_APP_ID")
        IS_FLATPAK=1
        MATCH_NAME="kvision"
    elif [[ -n "$BIN_OVERRIDE" ]]; then
        local resolved=""
        if [[ -x "$BIN_OVERRIDE" ]]; then
            resolved="$BIN_OVERRIDE"
        elif command -v "$BIN_OVERRIDE" >/dev/null 2>&1; then
            resolved="$(command -v "$BIN_OVERRIDE")"
        elif [[ "$BIN_OVERRIDE" == */* ]] && run_as_user test -x "$BIN_OVERRIDE" 2>/dev/null; then
            resolved="$BIN_OVERRIDE"
        else
            die "KVision binary '${BIN_OVERRIDE}' was not found or is not executable."
        fi
        KVISION_CMD=("$resolved")
        IS_FLATPAK=0
        MATCH_NAME="$(basename "$resolved")"
    else
        local user_bin=""
        if command -v kvision >/dev/null 2>&1; then
            KVISION_CMD=("$(command -v kvision)")
            IS_FLATPAK=0
            MATCH_NAME="$(basename "${KVISION_CMD[0]}")"
        elif user_bin="$(run_as_user sh -lc 'command -v kvision' 2>/dev/null || true)" && [[ -n "$user_bin" ]]; then
            KVISION_CMD=("$user_bin")
            IS_FLATPAK=0
            MATCH_NAME="$(basename "$user_bin")"
        elif run_as_user test -x "${TARGET_HOME}/.nix-profile/bin/kvision" 2>/dev/null; then
            KVISION_CMD=("${TARGET_HOME}/.nix-profile/bin/kvision")
            IS_FLATPAK=0
            MATCH_NAME="kvision"
        elif run_as_user test -x "/etc/profiles/per-user/${TARGET_USER}/bin/kvision" 2>/dev/null; then
            KVISION_CMD=("/etc/profiles/per-user/${TARGET_USER}/bin/kvision")
            IS_FLATPAK=0
            MATCH_NAME="kvision"
        elif command -v flatpak >/dev/null 2>&1 && {
            flatpak info "$FLATPAK_APP_ID" >/dev/null 2>&1 ||
            run_as_user flatpak info "$FLATPAK_APP_ID" >/dev/null 2>&1
        }; then
            KVISION_CMD=("flatpak" "run" "$FLATPAK_APP_ID")
            IS_FLATPAK=1
            MATCH_NAME="kvision"
        else
            die "Could not find 'kvision' in PATH, Nix profiles, or Flatpak app '${FLATPAK_APP_ID}'. Use --bin or --flatpak."
        fi
    fi

    LAUNCH_ARGS=()
    if [[ -n "$CONFIG_PATH" ]]; then
        LAUNCH_ARGS+=("--config" "$CONFIG_PATH")
    fi
    if [[ ${#EXTRA_ARGS[@]} -gt 0 ]]; then
        LAUNCH_ARGS+=("${EXTRA_ARGS[@]}")
    fi
}

detect_graphical_session() {
    SESSION_ID=""
    SESSION_TYPE=""
    SESSION_ACTIVE=""
    SESSION_DISPLAY=""

    if ! command -v loginctl >/dev/null 2>&1; then
        return 0
    fi

    local sessions_out
    sessions_out="$(loginctl list-sessions --no-legend 2>/dev/null || true)"
    [[ -n "$sessions_out" ]] || return 0

    local best_sid="" best_type="" best_active="" best_display=""
    local sid _uid suser _rest
    while read -r sid _uid suser _rest; do
        [[ -n "$sid" && "$suser" == "$TARGET_USER" ]] || continue

        local s_type="" s_state="" s_active="" s_class="" s_display=""
        local prop_line k v
        while IFS= read -r prop_line; do
            k="${prop_line%%=*}"
            v="${prop_line#*=}"
            case "$k" in
                Type)    s_type="$v" ;;
                State)   s_state="$v" ;;
                Active)  s_active="$v" ;;
                Class)   s_class="$v" ;;
                Display) s_display="$v" ;;
            esac
        done < <(loginctl show-session "$sid" -p Type -p State -p Active -p Class -p Display 2>/dev/null || true)

        if [[ "$s_class" != "user" ]]; then
            continue
        fi
        if [[ "$s_type" != "wayland" && "$s_type" != "x11" ]]; then
            continue
        fi
        if [[ "$s_state" != "active" && "$s_state" != "online" ]]; then
            continue
        fi

        if [[ "$s_active" == "yes" ]]; then
            best_sid="$sid"
            best_type="$s_type"
            best_active="$s_active"
            best_display="$s_display"
            break
        fi

        if [[ -z "$best_sid" ]]; then
            best_sid="$sid"
            best_type="$s_type"
            best_active="$s_active"
            best_display="$s_display"
        fi
    done <<< "$sessions_out"

    SESSION_ID="$best_sid"
    SESSION_TYPE="$best_type"
    SESSION_ACTIVE="$best_active"
    SESSION_DISPLAY="$best_display"
}

proc_is_hidepid() {
    grep -qE ' /proc proc [^ ]*hidepid=([12]|invisible|noaccess)' /proc/mounts 2>/dev/null
}

scan_kvision_pids_local() {
    local target_uid="$1"
    local is_flatpak="$2"
    local match_name="$3"
    local config_path="$4"
    local script_name="$5"
    local skip_pid1="$6"
    local skip_pid2="$7"
    local proc_root="${8:-/proc}"

    local proc_dir pid status_uid comm cmdline argv0_base
    local match_lower
    match_lower="$(printf '%s' "$match_name" | tr '[:upper:]' '[:lower:]')"

    for proc_dir in "${proc_root}"/[0-9]*; do
        [[ -d "$proc_dir" ]] || continue
        pid="${proc_dir##*/}"
        [[ "$pid" != "$skip_pid1" && "$pid" != "$skip_pid2" ]] || continue

        status_uid=""
        if [[ -r "$proc_dir/status" ]]; then
            status_uid="$(awk '/^Uid:/{print $2; exit}' "$proc_dir/status" 2>/dev/null || true)"
        fi
        [[ "$status_uid" == "$target_uid" ]] || continue

        comm=""
        if [[ -r "$proc_dir/comm" ]]; then
            comm="$(<"$proc_dir/comm")"
        fi
        # Never match this control script or its helpers.
        if [[ "$comm" == "kvision-ctl.sh" || "$comm" == "$script_name" ]]; then
            continue
        fi

        cmdline=""
        if [[ -r "$proc_dir/cmdline" ]]; then
            cmdline="$(tr '\0' ' ' < "$proc_dir/cmdline" 2>/dev/null || true)"
        fi
        [[ -n "$cmdline" ]] || continue

        # Skip headless CLI queries / script wrapper processes.
        if [[ "$cmdline" == *"kvision-ctl"* ]]; then
            continue
        fi
        if [[ "$cmdline" == *" status"* || "$cmdline" == *" version"* || "$cmdline" == *" remote "* || "$cmdline" == *"--probe-gpu"* ]]; then
            continue
        fi

        local matched=0
        if [[ "$is_flatpak" -eq 1 ]]; then
            if [[ "$comm" == "kvision" || "$comm" == "KVision" ]]; then
                matched=1
            fi
        else
            local comm_lower
            comm_lower="$(printf '%s' "$comm" | tr '[:upper:]' '[:lower:]')"
            argv0_base="$(basename "${cmdline%% *}" 2>/dev/null || true)"
            local argv0_lower
            argv0_lower="$(printf '%s' "$argv0_base" | tr '[:upper:]' '[:lower:]')"

            # Match native kvision, NixOS wrapQtAppsHook (.kvision-wrapped / truncated 15-char comm),
            # or custom binary name (excluding *.appimage so we only signal the inner kvision process
            # and let the FUSE wrapper unmount cleanly).
            if [[ "$comm_lower" == "kvision" || "$comm_lower" == ".kvision-wrappe" ]]; then
                matched=1
            elif [[ "$argv0_lower" == "kvision" || "$argv0_lower" == ".kvision-wrapped" ]]; then
                matched=1
            elif [[ "$match_lower" != *".appimage" && ( "$comm_lower" == "$match_lower" || "$argv0_lower" == "$match_lower" ) ]]; then
                matched=1
            fi
        fi

        [[ "$matched" -eq 1 ]] || continue

        if [[ -n "$config_path" ]]; then
            if [[ "$cmdline" != *"$config_path"* ]]; then
                continue
            fi
        fi

        printf '%s\n' "$pid"
    done | sort -n -u
}

find_kvision_pids() {
    local current_uid
    current_uid="$(id -u)"
    if [[ "$current_uid" -ne 0 && "$current_uid" -ne "$TARGET_UID" ]] && proc_is_hidepid; then
        run_as_user bash -c "$(declare -f scan_kvision_pids_local); scan_kvision_pids_local \"\$@\"" -- \
            "$TARGET_UID" "$IS_FLATPAK" "$MATCH_NAME" "$CONFIG_PATH" "$SCRIPT_NAME" "$$" "$PPID"
    else
        scan_kvision_pids_local "$TARGET_UID" "$IS_FLATPAK" "$MATCH_NAME" "$CONFIG_PATH" "$SCRIPT_NAME" "$$" "$PPID"
    fi
}

try_cli_status() {
    [[ "$IS_FLATPAK" -eq 0 ]] || return 1

    local args=("status")
    if [[ -n "$CONFIG_PATH" ]]; then
        args+=("--config" "$CONFIG_PATH")
    fi

    local runner=()
    if command -v timeout >/dev/null 2>&1; then
        runner=("timeout" "3")
    fi

    local out=""
    local rc=0
    out="$(run_as_user env -u DISPLAY -u WAYLAND_DISPLAY -u QT_QPA_PLATFORM "${runner[@]}" "${KVISION_CMD[0]}" "${args[@]}" 2>/dev/null)" || rc=$?
    # Reject fallback output from older binaries that do not support headless 'status'.
    if [[ "$rc" -eq 0 && "$out" == *"KVision status: running"* ]]; then
        printf '%s\n' "$out"
        return 0
    fi
    return 1
}

print_session_summary() {
    if [[ -n "$SESSION_ID" ]]; then
        echo "Session:        ${SESSION_ID} (${SESSION_TYPE}, active=${SESSION_ACTIVE}${SESSION_DISPLAY:+, display=${SESSION_DISPLAY}})"
    else
        echo "Session:        none detected"
    fi
}

print_pids_table() {
    local -a pids=("$@")
    [[ ${#pids[@]} -gt 0 ]] || return 0
    local joined current_uid
    joined="$(IFS=,; echo "${pids[*]}")"
    current_uid="$(id -u)"
    if [[ "$current_uid" -ne 0 && "$current_uid" -ne "$TARGET_UID" ]] && proc_is_hidepid; then
        run_as_user ps -o pid=,etimes=,args= -p "$joined" 2>/dev/null | sed 's/^/  /' || true
    else
        ps -o pid=,etimes=,args= -p "$joined" 2>/dev/null | sed 's/^/  /' || true
    fi
}

cmd_status() {
    detect_graphical_session
    echo "User:           ${TARGET_USER} (UID ${TARGET_UID})"
    print_session_summary
    echo "Command:        ${KVISION_CMD[*]}"

    local cli_out=""
    if cli_out="$(try_cli_status)"; then
        echo "---"
        printf '%s\n' "$cli_out"
        mapfile -t running_pids < <(find_kvision_pids || true)
        if [[ ${#running_pids[@]} -gt 0 ]]; then
            echo "Processes (${#running_pids[@]}):"
            print_pids_table "${running_pids[@]}"
        fi
        return 0
    fi

    mapfile -t running_pids < <(find_kvision_pids || true)
    if [[ ${#running_pids[@]} -gt 0 ]]; then
        echo "Status:         running (${#running_pids[@]} process(es))"
        print_pids_table "${running_pids[@]}"
        return 0
    fi

    echo "Status:         not running"
    return 1
}

systemd_user_has_gui_env() {
    local runtime_dir="/run/user/${TARGET_UID}"
    local user_bus="unix:path=${runtime_dir}/bus"

    command -v systemd-run >/dev/null 2>&1 || return 1
    command -v systemctl >/dev/null 2>&1 || return 1
    [[ -S "${runtime_dir}/bus" ]] || return 1

    local sys_env=""
    sys_env="$(run_as_user env \
        XDG_RUNTIME_DIR="$runtime_dir" \
        DBUS_SESSION_BUS_ADDRESS="$user_bus" \
        systemctl --user show-environment 2>/dev/null || true)"

    if printf '%s\n' "$sys_env" | grep -qE '^(WAYLAND_DISPLAY|DISPLAY)=.+'; then
        return 0
    fi
    return 1
}

discover_gui_env_fallback() {
    local runtime_dir="/run/user/${TARGET_UID}"
    FALLBACK_ENV=()

    if [[ -d "$runtime_dir" ]]; then
        FALLBACK_ENV+=("XDG_RUNTIME_DIR=${runtime_dir}")
        if [[ -S "${runtime_dir}/bus" ]]; then
            FALLBACK_ENV+=("DBUS_SESSION_BUS_ADDRESS=unix:path=${runtime_dir}/bus")
        fi
    fi

    local found_gui=0

    # Prefer Wayland socket when present (skip .lock files).
    if [[ -d "$runtime_dir" ]]; then
        local wl_sock
        for wl_sock in "${runtime_dir}"/wayland-*; do
            [[ -S "$wl_sock" && "$wl_sock" != *.lock ]] || continue
            FALLBACK_ENV+=("WAYLAND_DISPLAY=$(basename "$wl_sock")")
            found_gui=1
            break
        done
    fi

    # Detect X11 display as primary (when no Wayland) or secondary (XWayland).
    local x_disp=""
    if [[ -n "$SESSION_DISPLAY" ]]; then
        x_disp="$SESSION_DISPLAY"
    elif [[ -S "/tmp/.X11-unix/X0" ]]; then
        x_disp=":0"
    else
        local x_sock x_num
        for x_sock in /tmp/.X11-unix/X*; do
            [[ -S "$x_sock" ]] || continue
            x_num="${x_sock##*/X}"
            x_disp=":${x_num}"
            break
        done
    fi

    if [[ -n "$x_disp" ]]; then
        FALLBACK_ENV+=("DISPLAY=${x_disp}")
        found_gui=1

        local xauth_candidate=""
        for xauth_candidate in \
            "${TARGET_HOME}/.Xauthority" \
            "${runtime_dir}/gdm/Xauthority" \
            "${runtime_dir}"/xauth_*; do
            if [[ -r "$xauth_candidate" && -f "$xauth_candidate" ]]; then
                FALLBACK_ENV+=("XAUTHORITY=${xauth_candidate}")
                break
            fi
        done
    fi

    [[ "$found_gui" -eq 1 ]]
}

wait_for_pids() {
    local max_iters=$(( TIMEOUT_SECS * 4 ))
    local i
    for (( i = 0; i < max_iters; i++ )); do
        mapfile -t WAIT_PIDS < <(find_kvision_pids || true)
        if [[ ${#WAIT_PIDS[@]} -gt 0 ]]; then
            return 0
        fi
        sleep 0.25
    done
    WAIT_PIDS=()
    return 1
}

wait_for_exit() {
    local max_iters=$(( TIMEOUT_SECS * 4 ))
    local i
    for (( i = 0; i < max_iters; i++ )); do
        mapfile -t REMAINING_PIDS < <(find_kvision_pids || true)
        if [[ ${#REMAINING_PIDS[@]} -eq 0 ]]; then
            return 0
        fi
        sleep 0.25
    done
    mapfile -t REMAINING_PIDS < <(find_kvision_pids || true)
    return 1
}

cmd_start() {
    detect_graphical_session

    if try_cli_status >/dev/null 2>&1; then
        mapfile -t existing_pids < <(find_kvision_pids || true)
        echo "[*] KVision is already running for user '${TARGET_USER}'${existing_pids[*]:+ (PID: ${existing_pids[*]})}. Skipping start."
        return 0
    fi

    mapfile -t existing_pids < <(find_kvision_pids || true)
    if [[ ${#existing_pids[@]} -gt 0 ]]; then
        echo "[*] KVision is already running for user '${TARGET_USER}' (PID: ${existing_pids[*]}). Skipping start."
        return 0
    fi

    if [[ "$ACTIVATE_SESSION" -eq 1 && -n "$SESSION_ID" && "$SESSION_ACTIVE" != "yes" ]]; then
        echo "[*] Activating session '${SESSION_ID}' for user '${TARGET_USER}'..."
        run_as_root loginctl activate "$SESSION_ID"
    fi

    local runtime_dir="/run/user/${TARGET_UID}"
    local user_bus="unix:path=${runtime_dir}/bus"
    local launch_method=""

    if systemd_user_has_gui_env; then
        launch_method="systemd-run --user"
        echo "[*] Starting KVision for '${TARGET_USER}' via ${launch_method}..."
        run_as_user env \
            XDG_RUNTIME_DIR="$runtime_dir" \
            DBUS_SESSION_BUS_ADDRESS="$user_bus" \
            systemd-run --user --collect --description="KVision VMS (remote SSH launch)" \
            -- "${KVISION_CMD[@]}" "${LAUNCH_ARGS[@]}"
    else
        local -a FALLBACK_ENV=()
        if ! discover_gui_env_fallback; then
            die "No active graphical session (Wayland/X11) found for user '${TARGET_USER}'. Ensure the user is logged into a desktop session first."
        fi
        launch_method="setsid (fallback env)"
        echo "[*] Starting KVision for '${TARGET_USER}' via ${launch_method}..."
        run_as_user env "${FALLBACK_ENV[@]}" \
            setsid -f "${KVISION_CMD[@]}" "${LAUNCH_ARGS[@]}" </dev/null >/dev/null 2>&1
    fi

    local -a WAIT_PIDS=()
    if ! wait_for_pids; then
        echo "[-] Error: KVision did not appear within ${TIMEOUT_SECS}s." >&2
        if [[ "$launch_method" == "systemd-run --user" ]]; then
            echo "    Hint: check logs with:" >&2
            echo "      sudo -H -u ${TARGET_USER} -- env XDG_RUNTIME_DIR=${runtime_dir} DBUS_SESSION_BUS_ADDRESS=${user_bus} journalctl --user -n 40" >&2
        fi
        exit 1
    fi

    # Verify it stays alive briefly after initial spawn.
    sleep 0.5
    mapfile -t alive_pids < <(find_kvision_pids || true)
    if [[ ${#alive_pids[@]} -eq 0 ]]; then
        echo "[-] Error: KVision exited immediately after launch." >&2
        if [[ "$launch_method" == "systemd-run --user" ]]; then
            echo "    Hint: check logs with:" >&2
            echo "      sudo -H -u ${TARGET_USER} -- env XDG_RUNTIME_DIR=${runtime_dir} DBUS_SESSION_BUS_ADDRESS=${user_bus} journalctl --user -n 40" >&2
        fi
        exit 1
    fi

    echo "[+] KVision started for user '${TARGET_USER}' via ${launch_method} (PID: ${alive_pids[*]})."
    print_session_summary
}

cmd_stop() {
    mapfile -t pids < <(find_kvision_pids || true)
    if [[ ${#pids[@]} -eq 0 ]]; then
        echo "[*] KVision is not running for user '${TARGET_USER}'."
        return 0
    fi

    echo "[*] Stopping KVision for user '${TARGET_USER}' (PID: ${pids[*]}) with SIGTERM..."
    run_as_user kill -TERM "${pids[@]}" 2>/dev/null || true

    local -a REMAINING_PIDS=()
    if wait_for_exit; then
        echo "[+] KVision stopped for user '${TARGET_USER}'."
        return 0
    fi

    if [[ "$FORCE_KILL" -eq 1 ]]; then
        echo "[*] Process(es) still alive (${REMAINING_PIDS[*]}). Sending SIGKILL (--force)..."
        run_as_user kill -KILL "${REMAINING_PIDS[@]}" 2>/dev/null || true
        local i
        for (( i = 0; i < 8; i++ )); do
            mapfile -t REMAINING_PIDS < <(find_kvision_pids || true)
            if [[ ${#REMAINING_PIDS[@]} -eq 0 ]]; then
                echo "[+] KVision force-stopped for user '${TARGET_USER}'."
                return 0
            fi
            sleep 0.25
        done
        echo "[-] Error: Process(es) still running after SIGKILL: ${REMAINING_PIDS[*]}" >&2
        return 1
    fi

    echo "[-] Error: KVision did not stop within ${TIMEOUT_SECS}s (remaining PID: ${REMAINING_PIDS[*]})." >&2
    echo "    Re-run with --force to send SIGKILL." >&2
    return 1
}

cmd_restart() {
    cmd_stop
    cmd_start
}

resolve_install_dir() {
    if [[ -n "$CUSTOM_PREFIX" ]]; then
        printf '%s\n' "$CUSTOM_PREFIX"
    elif [[ "$INSTALL_LOCAL" -eq 1 ]]; then
        printf '%s\n' "${HOME}/.local/bin"
    else
        printf '%s\n' "/usr/local/bin"
    fi
}

auto_detect_local_self() {
    if [[ "$INSTALL_LOCAL" -eq 0 && -z "$CUSTOM_PREFIX" && -f "${BASH_SOURCE[0]:-}" ]]; then
        local self_real
        self_real="$(readlink -f "${BASH_SOURCE[0]}" 2>/dev/null || printf '%s' "${BASH_SOURCE[0]}")"
        if [[ "$self_real" == "${HOME}/.local/bin/kvision-ctl" ]]; then
            INSTALL_LOCAL=1
        fi
    fi
}

needs_sudo_for_dir() {
    local dir="$1"
    if [[ "$(id -u)" -eq 0 ]]; then
        return 1
    fi
    if [[ "$INSTALL_LOCAL" -eq 1 && -z "$CUSTOM_PREFIX" ]]; then
        return 1
    fi
    if [[ -d "$dir" ]]; then
        [[ ! -w "$dir" ]]
        return
    fi
    local parent
    parent="$(dirname "$dir")"
    while [[ ! -d "$parent" && "$parent" != "/" ]]; do
        parent="$(dirname "$parent")"
    done
    [[ ! -w "$parent" ]]
}

download_and_validate_self() {
    local out_file="$1"
    local url="${KVISION_CTL_URL:-https://raw.githubusercontent.com/Arkanista/KVision/${GIT_REF}/tools/kvision-ctl.sh}"

    echo "[*] Downloading kvision-ctl from: ${url}"
    if command -v curl >/dev/null 2>&1; then
        curl -fsSL "$url" -o "$out_file"
    elif command -v wget >/dev/null 2>&1; then
        wget -qO "$out_file" "$url"
    else
        die "Neither 'curl' nor 'wget' is installed. Please install one of them and retry."
    fi

    [[ -s "$out_file" ]] || die "Downloaded file is empty."

    local first_line=""
    IFS= read -r first_line < "$out_file" || true
    case "$first_line" in
        "#!/usr/bin/env bash"*|"#!/bin/bash"*) ;;
        *)
            die "Downloaded file does not look like a Bash script (unexpected header: '${first_line}')."
            ;;
    esac

    bash -n "$out_file" || die "Downloaded script failed Bash syntax validation."
}

cmd_install() {
    local force_remote="${1:-0}"
    if [[ "$force_remote" -eq 1 ]]; then
        auto_detect_local_self
    fi

    local install_dir dest src_file
    install_dir="$(resolve_install_dir)"
    dest="${install_dir}/kvision-ctl"

    if [[ "$force_remote" -eq 0 && -f "${BASH_SOURCE[0]:-}" ]]; then
        src_file="$(readlink -f "${BASH_SOURCE[0]}" 2>/dev/null || printf '%s' "${BASH_SOURCE[0]}")"
        if [[ "$src_file" == "$dest" ]]; then
            echo "[*] Already installed at '${dest}'. Run 'kvision-ctl update' to fetch the latest version."
            return 0
        fi
    else
        TMP_DOWNLOAD="$(mktemp)"
        download_and_validate_self "$TMP_DOWNLOAD"
        src_file="$TMP_DOWNLOAD"
    fi

    if needs_sudo_for_dir "$install_dir"; then
        run_as_root mkdir -p "$install_dir"
        run_as_root install -m 0755 "$src_file" "$dest"
    else
        mkdir -p "$install_dir"
        install -m 0755 "$src_file" "$dest"
    fi

    if [[ "$force_remote" -eq 1 ]]; then
        echo "[+] Updated '${dest}'."
    else
        echo "[+] Installed '${dest}'."
    fi

    if [[ ":${PATH}:" != *":${install_dir}:"* ]]; then
        echo "[*] Note: '${install_dir}' is not in your PATH. Add this to your shell profile:"
        echo "    export PATH=\"${install_dir}:\$PATH\""
    fi

    echo "[*] Quick start:"
    echo "    kvision-ctl --help"
    echo "    kvision-ctl -u user status"
}

cmd_update() {
    cmd_install 1
}

cmd_uninstall() {
    auto_detect_local_self

    local install_dir dest
    install_dir="$(resolve_install_dir)"
    dest="${install_dir}/kvision-ctl"

    if [[ ! -e "$dest" && ! -L "$dest" ]]; then
        echo "[*] Not installed at '${dest}'."
        return 0
    fi

    if needs_sudo_for_dir "$install_dir"; then
        run_as_root rm -f "$dest"
    else
        rm -f "$dest"
    fi

    echo "[+] Removed '${dest}'."
}

main() {
    parse_args "$@"

    case "$COMMAND" in
        install)   cmd_install 0; return 0 ;;
        update)    cmd_update; return 0 ;;
        uninstall) cmd_uninstall; return 0 ;;
    esac

    resolve_target_user
    resolve_kvision_cmd

    case "$COMMAND" in
        start)   cmd_start ;;
        stop)    cmd_stop ;;
        restart) cmd_restart ;;
        status)  cmd_status ;;
    esac
}

main "$@"
