// Godot buffers raw input on the render thread. A separate message queue
// lets us count background events without inspecting virtual keys or text.
namespace Counts {
HANDLE worker, stop;
alignas(8) volatile LONG64 keys, clicks, motion;
volatile LONG ready;
ULONGLONG next_check;
LRESULT CALLBACK receive(HWND window,UINT msg,WPARAM wp,LPARAM lp) {
    if (msg == WM_INPUT) {
        RAWINPUT input{};
        UINT size = sizeof(input);
        if (GetRawInputData(reinterpret_cast<HRAWINPUT>(lp),RID_INPUT,&input,&size,sizeof(RAWINPUTHEADER)) != UINT(-1)) {
            if (input.header.dwType == RIM_TYPEKEYBOARD && !(input.data.keyboard.Flags & RI_KEY_BREAK))
                InterlockedIncrement64(&keys);
            if (input.header.dwType == RIM_TYPEMOUSE) {
                if (input.data.mouse.usButtonFlags & (RI_MOUSE_LEFT_BUTTON_DOWN | RI_MOUSE_RIGHT_BUTTON_DOWN |
                    RI_MOUSE_MIDDLE_BUTTON_DOWN | RI_MOUSE_BUTTON_4_DOWN | RI_MOUSE_BUTTON_5_DOWN))
                    InterlockedIncrement64(&clicks);
                InterlockedIncrement64(&motion);
            }
        }
    }
    return DefWindowProcW(window,msg,wp,lp);
}

bool subscribe(HWND w) {
    RAWINPUTDEVICE devices[] = {{1,6,RIDEV_INPUTSINK,w},{1,2,RIDEV_INPUTSINK,w}};
    return RegisterRawInputDevices(devices,2,sizeof(RAWINPUTDEVICE)) != FALSE;
}
bool registered(HWND w) {
    RAWINPUTDEVICE list[32]{};
    UINT count = ARRAYSIZE(list);
    UINT n = GetRegisteredRawInputDevices(list,&count,sizeof(RAWINPUTDEVICE));
    if (n == UINT(-1)) return false;
    bool keyboard = false, mouse = false;
    for (UINT i=0; i<n; ++i) {
        const auto &d = list[i];
        if (d.usUsagePage!=1 || d.hwndTarget!=w || !(d.dwFlags & RIDEV_INPUTSINK)) continue;
        if (d.usUsage==6) keyboard=true;
        if (d.usUsage==2) mouse=true;
    }
    return keyboard && mouse;
}
DWORD WINAPI pump(void *) {
    WNDCLASSW cls{};
    cls.lpfnWndProc = receive;
    cls.lpszClassName = L"BreakBuddyCounters";
    cls.hInstance = GetModuleHandleW(nullptr);
    if (!RegisterClassW(&cls)) return 1;
    HWND w = CreateWindowExW(0,cls.lpszClassName,L"",0,0,0,0,0,HWND_MESSAGE,nullptr,cls.hInstance,nullptr);
    if (w) {
        InterlockedExchange(&ready,subscribe(w));
        ULONGLONG check = GetTickCount64()+1000;
        for (;;) {
            DWORD wait = MsgWaitForMultipleObjects(1,&stop,FALSE,1000,QS_ALLINPUT);
            if (wait==WAIT_OBJECT_0 || wait==WAIT_FAILED) break;
            MSG msg;
            while (PeekMessageW(&msg,nullptr,0,0,PM_REMOVE)) {
                DispatchMessageW(&msg);
                if (WaitForSingleObject(stop,0)==WAIT_OBJECT_0) break;
            }
            // Godot may retarget the mouse when a window is recreated.
            if (GetTickCount64()>=check) {
                InterlockedExchange(&ready,registered(w) || subscribe(w));
                check = GetTickCount64()+1000;
            }
        }
        InterlockedExchange(&ready,0);
        RAWINPUTDEVICE remove[]={{1,6,RIDEV_REMOVE,nullptr},{1,2,RIDEV_REMOVE,nullptr}};
        RegisterRawInputDevices(remove,2,sizeof(RAWINPUTDEVICE));
        DestroyWindow(w);
    }
    UnregisterClassW(cls.lpszClassName,cls.hInstance);
    return 0;
}
void start() {
    if (worker && WaitForSingleObject(worker,0)==WAIT_TIMEOUT) return;
    if (GetTickCount64()<next_check) return;
    next_check=GetTickCount64()+5000;
    if (worker) CloseHandle(worker);
    if (!stop) stop=CreateEventW(nullptr,TRUE,FALSE,nullptr);
    worker = stop ? CreateThread(nullptr,0,pump,nullptr,0,nullptr) : nullptr;
}
void shutdown() {
    if (worker) {
        SetEvent(stop);
        WaitForSingleObject(worker,INFINITE);
        CloseHandle(worker);
        worker=nullptr;
    }
    if (stop) CloseHandle(stop);
    stop=nullptr;
}
}
int64_t key_down_count() { Counts::start(); return InterlockedCompareExchange64(&Counts::keys,0,0); }
int64_t mouse_down_count() { Counts::start(); return InterlockedCompareExchange64(&Counts::clicks,0,0); }
int64_t mouse_activity_count() { Counts::start(); return InterlockedCompareExchange64(&Counts::motion,0,0); }
int64_t counters_ready() { Counts::start(); return InterlockedCompareExchange(&Counts::ready,0,0); }
// A click-through window does not receive matching press/release messages.
int64_t pointer_buttons() {
    return ((GetAsyncKeyState(VK_LBUTTON)&0x8000) ? 1 : 0) |
           ((GetAsyncKeyState(VK_RBUTTON)&0x8000) ? 2 : 0);
}
