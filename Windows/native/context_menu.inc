// Only observe BreakBuddy's own main HWND, on its UI thread. The Godot 4.7.2
// status indicator posts WM_USER+1 to that window (display_server_windows.cpp).
namespace ContextMenu {
constexpr UINT indicator = WM_USER + 1;
constexpr UINT_PTR subclass_id = 0x42424d;
HWND owner;
int pending;
LRESULT CALLBACK receive(HWND w, UINT msg, WPARAM wp, LPARAM lp, UINT_PTR id, DWORD_PTR) {
    if (msg == indicator) {
        switch (LOWORD(lp)) {
            case WM_RBUTTONUP: case WM_CONTEXTMENU: pending = 2; break;
        }
    } else if (msg == WM_RBUTTONUP || (msg == WM_CONTEXTMENU && reinterpret_cast<HWND>(wp)==w)) {
        pending = 1;
    } else if (msg == WM_NCDESTROY) {
        RemoveWindowSubclass(w,receive,id);
        owner = nullptr;
    }
    return DefSubclassProc(w,msg,wp,lp);
}
void detach() {
    if (owner) RemoveWindowSubclass(owner,receive,subclass_id);
    owner = nullptr;
    pending = 0;
}
}
// 0 attaches to the main window, 1 raises only the separate menu window,
// 2 checks actual OS foreground state without waiting for Godot's WM_ACTIVATE timer.
int64_t context_window(int64_t handle, int64_t operation) {
    HWND w = reinterpret_cast<HWND>(handle);
    DWORD pid = 0;
    if (!w || GetWindowThreadProcessId(w,&pid)!=GetCurrentThreadId() || pid!=GetCurrentProcessId()) return 0;
    if (operation==0) {
        ContextMenu::detach();
        if (!SetWindowSubclass(w,ContextMenu::receive,ContextMenu::subclass_id,0)) return 0;
        ContextMenu::owner=w;
        return 1;
    }
    // Exercise the real tray callback path during --verify-desktop.
    if (operation==4 && w==ContextMenu::owner)
        return PostMessageW(w,ContextMenu::indicator,0,WM_RBUTTONUP);
    if (w==ContextMenu::owner) return 0;
    if (operation==3) {
        RECT r;
        if (!GetWindowRect(w,&r) || !IsWindowVisible(w)) return 0;
        POINT center{(r.left+r.right)/2,(r.top+r.bottom)/2};
        HWND hit=WindowFromPoint(center);
        return hit && GetAncestor(hit,GA_ROOT)==w;
    }
    if (operation==1) {
        SetWindowPos(w,HWND_TOPMOST,0,0,0,0,SWP_NOMOVE|SWP_NOSIZE|SWP_SHOWWINDOW|SWP_NOACTIVATE);
        SetForegroundWindow(w);
    }
    return GetForegroundWindow()==w;
}
int64_t take_context_event() {
    int event = ContextMenu::pending;
    ContextMenu::pending = 0;
    return event;
}
