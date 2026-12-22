// BreakBuddy Windows x64. Godot registration adapted from the original MIT extension.
#define WIN32_LEAN_AND_MEAN
#define NOMINMAX
#include <windows.h>
#include <shellapi.h>
#include <commctrl.h>
#include <objbase.h>
#include <initguid.h>
#include <roapi.h>
#include <winstring.h>
#include <asyncinfo.h>
#include <stdint.h>
#include <stddef.h>
#include <stdio.h>
#include <math.h>
#include "gdextension_interface.h"

namespace {
HANDLE instance;
int64_t claim_desktop_instance() {
    if (instance) return 1;
    instance = CreateMutexW(nullptr, FALSE, L"Local\\BreakBuddy.Desktop");
    if (!instance) return -1;
    return GetLastError() == ERROR_ALREADY_EXISTS ? 0 : 1;
}

double idle_seconds() {
    LASTINPUTINFO last{sizeof(last), 0};
    return GetLastInputInfo(&last) ? DWORD(GetTickCount() - last.dwTime) / 1000.0 : 0;
}

bool shell_surface(HWND w) {
    wchar_t name[128]{};
    GetClassNameW(w, name, 128);
    return !w || w == GetShellWindow() || !wcscmp(name,L"WorkerW") ||
        !wcscmp(name,L"Progman") || !wcscmp(name,L"Shell_TrayWnd");
}
int64_t foreground_is_desktop() { return shell_surface(GetForegroundWindow()); }

const char *frontmost_details() {
    HWND w = GetForegroundWindow();
    DWORD pid = 0;
    GetWindowThreadProcessId(w, &pid);
    if (!pid || pid == GetCurrentProcessId() || shell_surface(w)) return "";
    HANDLE process = OpenProcess(PROCESS_QUERY_LIMITED_INFORMATION, FALSE, pid);
    if (!process) return "";
    wchar_t path[32768];
    DWORD size = 32768;
    BOOL ok = QueryFullProcessImageNameW(process, 0, path, &size);
    CloseHandle(process);
    if (!ok) return "";
    const wchar_t *base = wcsrchr(path, L'\\');
    if (!base) return "";
    char name[1024];
    if (!WideCharToMultiByte(CP_UTF8, 0, base+1, -1, name, sizeof(name), nullptr, nullptr)) return "";
    static char details[2050];
    snprintf(details, sizeof(details), "%s\n%s", name, name);
    return details;
}

int64_t read_desktop_state() {
    HDESK desk = OpenInputDesktop(0,FALSE,DESKTOP_READOBJECTS);
    if (!desk) return 1;
    CloseDesktop(desk);
    HWND w = GetForegroundWindow();
    RECT r;
    MONITORINFO m{};
    m.cbSize = sizeof(m);
    if (shell_surface(w) || IsIconic(w) || !GetWindowRect(w,&r) ||
        !GetMonitorInfoW(MonitorFromWindow(w,MONITOR_DEFAULTTONEAREST),&m)) return 0;
    const RECT &s = m.rcMonitor;
    return r.left <= s.left && r.top <= s.top && r.right >= s.right && r.bottom >= s.bottom &&
        !(IsZoomed(w) && (GetWindowLongW(w,GWL_STYLE) & WS_CAPTION)) ? 2 : 0;
}

BOOL CALLBACK monitor_id(HMONITOR monitor,HDC,LPRECT,LPARAM data) {
    MONITORINFOEXW m{};
    m.cbSize = sizeof(m);
    if (!GetMonitorInfoW(monitor,&m)) return TRUE;
    DISPLAY_DEVICEW dev{};
    dev.cb = sizeof(dev);
    const wchar_t *id = EnumDisplayDevicesW(m.szDevice,0,&dev,EDD_GET_DEVICE_INTERFACE_NAME)
        && dev.DeviceID[0] ? dev.DeviceID : m.szDevice;
    char *list = reinterpret_cast<char *>(data);
    size_t n = strlen(list);
    if (n && n < 32767) list[n++] = '\n';
    WideCharToMultiByte(CP_UTF8,0,id,-1,list+n,32768-n,nullptr,nullptr);
    return TRUE;
}
const char *display_identifiers() {
    static char list[32768];
    list[0] = 0;
    EnumDisplayMonitors(nullptr,nullptr,monitor_id,reinterpret_cast<LPARAM>(list));
    return list;
}

int64_t set_window_opacity(int64_t handle, int64_t percent) {
    HWND w = reinterpret_cast<HWND>(handle);
    DWORD pid = 0;
    GetWindowThreadProcessId(w,&pid);
    if (pid != GetCurrentProcessId() || percent < 50 || percent > 100) return 0;
    LONG_PTR style = GetWindowLongPtrW(w,GWL_EXSTYLE);
    SetWindowLongPtrW(w,GWL_EXSTYLE,(style | WS_EX_TOOLWINDOW | WS_EX_LAYERED | WS_EX_NOACTIVATE) & ~WS_EX_APPWINDOW);
    return SetLayeredWindowAttributes(w,0,BYTE((percent*255+50)/100),LWA_ALPHA) ? percent : 0;
}

#include "input.inc"

constexpr wchar_t run_key[] = L"Software\\Microsoft\\Windows\\CurrentVersion\\Run";
bool command(wchar_t *text) {
    text[0] = L'"';
    DWORD n = GetModuleFileNameW(nullptr,text+1,32765);
    if (!n || n >= 32765) return false;
    text[n+1] = L'"';
    text[n+2] = 0;
    return true;
}
int64_t login_item_status() {
    wchar_t text[32768], value[32768];
    DWORD bytes = sizeof(value);
    LONG result = RegGetValueW(HKEY_CURRENT_USER,run_key,L"BreakBuddy",RRF_RT_REG_SZ,nullptr,value,&bytes);
    if (result == ERROR_FILE_NOT_FOUND) return 0;
    if (result != ERROR_SUCCESS || !command(text)) return -1;
    return !_wcsicmp(text,value);
}
int64_t enable_login_item() {
    wchar_t text[32768];
    return command(text) && RegSetKeyValueW(HKEY_CURRENT_USER,run_key,L"BreakBuddy",REG_SZ,text,
        (wcslen(text)+1)*sizeof(wchar_t)) == ERROR_SUCCESS ? 1 : -1;
}
int64_t disable_login_item() {
    return login_item_status() == 1 && RegDeleteKeyValueW(HKEY_CURRENT_USER,run_key,L"BreakBuddy") == ERROR_SUCCESS ? 0 : -1;
}

#include "location.inc"
#include "context_menu.inc"
void cleanup() {
    ContextMenu::detach();
    cancel_weather_location();
    if (instance) CloseHandle(instance);
    Counts::shutdown();
}
#define BB_EXPORT __declspec(dllexport)
#include "bindings.inc"
