// Stand-in for the Hikvision SDK: a recorder whose picture shows the recording time, for testing
// playback without hardware. Built twice by tests/fake_recorder.sh (network and decoder library).
//   FAKE_SETTIME=ok|refuse|ignore   how "move to this time" behaves
//   FAKE_OPEN_MS / FAKE_SEEK_MS     how long opening / moving takes
//   FAKE_NO_TIME=1                  frames carry no recording time
// Each hour is recorded from :45 to :40 of the next one. Requests are logged to stderr as FAKE.
#include "hcnetsdk_compat.h"

#include <atomic>
#include <chrono>
#include <cstdio>
#include <cstdlib>
#include <ctime>
#include <deque>
#include <map>
#include <memory>
#include <mutex>
#include <thread>

namespace {
struct Packet { int64_t ms; int32_t channel; };
int env(const char *name, int fallback) { const char *v = std::getenv(name); return v ? std::atoi(v) : fallback; }
bool envIs(const char *name, const char *value) { const char *v = std::getenv(name); return v && !std::strcmp(v, value); }
void sleepMs(int ms) { std::this_thread::sleep_for(std::chrono::milliseconds(ms)); }
}

#ifdef FAKE_NETWORK
namespace {
typedef void (CALLBACK *DataCallback)(LONG, DWORD, BYTE *, DWORD, void *);
struct Playback {
    std::atomic<int64_t> pos{0}, end{0};
    std::atomic<bool> run{false}, paused{false}, quit{false};
    int channel = 1;
    DataCallback callback = nullptr;
    void *user = nullptr;
    std::thread thread;
};
std::mutex g_mutex;
std::map<LONG, std::shared_ptr<Playback>> g_playbacks;
LONG g_next = 1;
std::map<LONG, int64_t> g_finds, g_findEnds;

int64_t toMs(const NET_DVR_TIME &t)
{
    std::tm tm{}; tm.tm_year = t.dwYear - 1900; tm.tm_mon = t.dwMonth - 1; tm.tm_mday = t.dwDay;
    tm.tm_hour = t.dwHour; tm.tm_min = t.dwMinute; tm.tm_sec = t.dwSecond; tm.tm_isdst = -1;
    return static_cast<int64_t>(std::mktime(&tm)) * 1000;
}
NET_DVR_TIME fromMs(int64_t ms)
{
    std::time_t s = ms / 1000; std::tm tm{}; localtime_r(&s, &tm);
    NET_DVR_TIME t; t.dwYear = tm.tm_year + 1900; t.dwMonth = tm.tm_mon + 1; t.dwDay = tm.tm_mday;
    t.dwHour = tm.tm_hour; t.dwMinute = tm.tm_min; t.dwSecond = tm.tm_sec; return t;
}
std::shared_ptr<Playback> find(LONG h)
{
    std::lock_guard<std::mutex> l(g_mutex); auto it = g_playbacks.find(h);
    return it == g_playbacks.end() ? nullptr : it->second;
}
void pump(LONG handle, std::shared_ptr<Playback> p)
{
    while (!p->run && !p->quit) sleepMs(2);
    BYTE head[40] = {0};
    if (!p->quit) p->callback(handle, NET_DVR_SYSHEAD, head, sizeof(head), p->user);
    while (!p->quit) {
        if (p->paused || p->pos >= p->end) { sleepMs(5); continue; }
        Packet k{p->pos.load(), p->channel};
        int64_t next = k.ms + 40;
        p->callback(handle, NET_DVR_STREAMDATA, reinterpret_cast<BYTE *>(&k), sizeof(k), p->user);
        p->pos.compare_exchange_strong(k.ms, next);
    }
}
}
#include "stubs.inc" // everything else KVision links to: returns 0

extern "C" {
BOOL NET_DVR_Init() { return TRUE; }
BOOL NET_DVR_Cleanup() { return TRUE; }
BOOL NET_DVR_SetSDKInitCfg(NET_SDK_INIT_CFG_TYPE, void *const) { return TRUE; }
BOOL NET_DVR_SetConnectTime(DWORD, DWORD) { return TRUE; }
BOOL NET_DVR_SetReconnect(DWORD, BOOL) { return TRUE; }
BOOL NET_DVR_Logout(LONG) { return TRUE; }
DWORD NET_DVR_GetLastError() { return 23; } // not supported
LONG NET_DVR_Login_V40(LPNET_DVR_USER_LOGIN_INFO, LPNET_DVR_DEVICEINFO_V40 d)
{
    d->struDeviceV30.byStartChan = 1; d->struDeviceV30.byIPChanNum = 8; d->struDeviceV30.byStartDChan = 33;
    return 0;
}
LONG NET_DVR_FindFile_V40(LONG, LPNET_DVR_FILECOND_V40 c)
{
    std::lock_guard<std::mutex> l(g_mutex); LONG h = g_next++;
    int64_t start = toMs(c->struStartTime);
    g_finds[h] = start - start % 3600000 - 900000; g_findEnds[h] = std::min<int64_t>(toMs(c->struStopTime), std::time(nullptr) * 1000LL);
    return h;
}
LONG NET_DVR_FindNextFile_V40(LONG h, LPNET_DVR_FINDDATA_V40 d)
{
    std::lock_guard<std::mutex> l(g_mutex);
    int64_t start = g_finds[h], stop = std::min(start + 55 * 60000, g_findEnds[h]);
    if (start >= g_findEnds[h]) return NET_DVR_NOMOREFILE;
    g_finds[h] += 3600000; d->struStartTime = fromMs(start); d->struStopTime = fromMs(stop);
    return NET_DVR_FILE_SUCCESS;
}
BOOL NET_DVR_FindClose_V30(LONG) { return TRUE; }
LONG NET_DVR_PlayBackByTime_V40(LONG, NET_DVR_VOD_PARA const *v)
{
    sleepMs(env("FAKE_OPEN_MS", 350));
    auto p = std::make_shared<Playback>();
    p->pos = toMs(v->struBeginTime); p->end = toMs(v->struEndTime); p->channel = v->struIDInfo.dwChannel;
    std::lock_guard<std::mutex> l(g_mutex); LONG h = g_next++; g_playbacks[h] = p;
    std::fprintf(stderr, "FAKE open ch%d %02u:%02u:%02u\n", p->channel, v->struBeginTime.dwHour, v->struBeginTime.dwMinute, v->struBeginTime.dwSecond);
    return h;
}
BOOL NET_DVR_SetPlayDataCallBack_V40(LONG h, DataCallback cb, void *user)
{
    auto p = find(h); if (!p) return FALSE;
    p->callback = cb; p->user = user; p->thread = std::thread(pump, h, p); return TRUE;
}
BOOL NET_DVR_PlayBackControl_V40(LONG h, DWORD code, LPVOID in, DWORD, LPVOID, DWORD *)
{
    auto p = find(h); if (!p) return FALSE;
    if (code == NET_DVR_PLAYSTART) p->run = true;
    if (code == NET_DVR_PLAYPAUSE) p->paused = true;
    if (code == NET_DVR_PLAYRESTART) p->paused = false;
    if (code == NET_DVR_PLAYSETTIME) {
        const NET_DVR_TIME &t = *static_cast<NET_DVR_TIME *>(in);
        const bool refuse = envIs("FAKE_SETTIME", "refuse"), ignore = envIs("FAKE_SETTIME", "ignore");
        std::fprintf(stderr, "FAKE move ch%d %02u:%02u:%02u%s\n", p->channel, t.dwHour, t.dwMinute, t.dwSecond, refuse ? " refused" : ignore ? " ignored" : "");
        sleepMs(env("FAKE_SEEK_MS", 60));
        if (refuse) return FALSE;
        if (!ignore) { int64_t ms = toMs(t); p->pos = ms - ms % 2000; } // key frame every 2 s
    }
    return TRUE;
}
BOOL NET_DVR_StopPlayBack(LONG h)
{
    auto p = find(h); if (!p) return FALSE;
    p->quit = true; if (p->thread.joinable()) p->thread.join();
    std::lock_guard<std::mutex> l(g_mutex); g_playbacks.erase(h); return TRUE;
}
}
#endif

#ifdef FAKE_DECODER
namespace {
typedef void (*DecodeCallback)(long, char *, long, FRAME_INFO *, long, long);
struct Port {
    std::mutex mutex; std::deque<Packet> queue; std::atomic<int64_t> now{0};
    std::atomic<bool> play{false}, paused{false}, quit{false}; DecodeCallback callback = nullptr; std::thread thread;
};
std::mutex g_mutex;
std::map<LONG, std::shared_ptr<Port>> g_ports;
LONG g_next = 0;
std::map<LONG, DWORD> g_errors;
constexpr int W = 1280, H = 720;
const char *const kDigits[11] = {"755557", "262227", "717447", "717117", "557111", "747117", "747557", "711111", "757757", "757117", "020020"};

std::shared_ptr<Port> find(LONG n) { std::lock_guard<std::mutex> l(g_mutex); auto it = g_ports.find(n); return it == g_ports.end() ? nullptr : it->second; }
void draw(std::vector<char> &buf, const Packet &k)
{
    std::fill(buf.begin(), buf.begin() + W * H, static_cast<char>(60));
    const int hue = static_cast<int>(k.ms / 600000 % 12) * 21; // colour changes every 10 minutes
    std::fill(buf.begin() + W * H, buf.begin() + W * H * 5 / 4, static_cast<char>(hue));
    std::fill(buf.begin() + W * H * 5 / 4, buf.end(), static_cast<char>(255 - hue));
    std::time_t s = k.ms / 1000; std::tm tm{}; localtime_r(&s, &tm);
    char text[16]; std::strftime(text, sizeof(text), "%H:%M:%S", &tm);
    for (int i = 0; text[i]; ++i) {
        const char *glyph = kDigits[text[i] == ':' ? 10 : text[i] - '0'];
        for (int y = 0; y < 6 * 40; ++y)
            for (int x = 0; x < 3 * 40; ++x)
                if ((glyph[y / 40] - '0') >> (2 - x / 40) & 1) buf[(240 + y) * W + 20 + i * 155 + x] = static_cast<char>(235);
    }
}
void decode(LONG n, std::shared_ptr<Port> p)
{
    std::vector<char> buf(W * H * 3 / 2);
    int32_t info[6] = {W, H, 0, 3, 25, 0};
    while (!p->quit) {
        Packet k{0, 0};
        { std::lock_guard<std::mutex> l(p->mutex); if (p->play && !p->paused && !p->queue.empty()) { k = p->queue.front(); p->queue.pop_front(); } }
        if (!k.ms) { sleepMs(3); continue; }
        draw(buf, k); p->now = k.ms;
        if (p->callback) p->callback(n, buf.data(), buf.size(), reinterpret_cast<FRAME_INFO *>(info), 0, 0);
        sleepMs(36);
    }
}
}
extern "C" {
BOOL PlayM4_GetPort(LONG *n) { std::lock_guard<std::mutex> l(g_mutex); *n = g_next++; g_ports[*n] = std::make_shared<Port>(); return TRUE; }
BOOL PlayM4_FreePort(LONG n) { std::lock_guard<std::mutex> l(g_mutex); g_ports.erase(n); return TRUE; }
BOOL PlayM4_SetStreamOpenMode(LONG, DWORD) { return TRUE; }
BOOL PlayM4_OpenStream(LONG n, PBYTE, DWORD, DWORD) { auto p = find(n); if (!p) return FALSE; p->thread = std::thread(decode, n, p); return TRUE; }
BOOL PlayM4_CloseStream(LONG n) { auto p = find(n); if (!p) return FALSE; p->quit = true; if (p->thread.joinable()) p->thread.join(); return TRUE; }
BOOL PlayM4_InputData(LONG n, PBYTE b, DWORD) { auto p = find(n); if (!p) return FALSE; std::lock_guard<std::mutex> l(p->mutex); if (p->queue.size() >= 50) return FALSE; p->queue.push_back(*reinterpret_cast<Packet *>(b)); return TRUE; }
DWORD PlayM4_GetLastError(LONG) { return 11; } // buffer full
BOOL PlayM4_Play(LONG n, HWND) { auto p = find(n); if (p) p->play = true; return p != nullptr; }
BOOL PlayM4_Stop(LONG n) { auto p = find(n); if (p) p->play = false; return p != nullptr; }
BOOL PlayM4_Pause(LONG n, DWORD v) { auto p = find(n); if (p) p->paused = v != 0; return p != nullptr; }
BOOL PlayM4_ResetSourceBuffer(LONG n) { auto p = find(n); if (!p) return FALSE; std::lock_guard<std::mutex> l(p->mutex); p->queue.clear(); return TRUE; }
BOOL PlayM4_SetDecCallBack(LONG n, DecodeCallback cb) { auto p = find(n); if (p) p->callback = cb; return p != nullptr; }
BOOL PlayM4_SetDisplayBuf(LONG, DWORD) { return TRUE; }
BOOL PlayM4_GetSystemTime(LONG n, PLAYM4_SYSTEM_TIME *t)
{
    auto p = find(n); if (!p || !p->now || env("FAKE_NO_TIME", 0)) return FALSE;
    std::time_t s = p->now / 1000; std::tm tm{}; localtime_r(&s, &tm);
    t->dwYear = tm.tm_year + 1900; t->dwMon = tm.tm_mon + 1; t->dwDay = tm.tm_mday; t->dwHour = tm.tm_hour; t->dwMin = tm.tm_min; t->dwSec = tm.tm_sec; t->dwMs = p->now % 1000;
    return TRUE;
}
}
#endif
