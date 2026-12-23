// States exposed to desktop.gd: -1 unavailable, 0 absent, 1 registered,
// 2 registered but disabled in Windows, 3 legacy Run entry.
constexpr wchar_t link_name[] = L"BreakBuddy.lnk";
constexpr wchar_t folder_approval[] = L"Software\\Microsoft\\Windows\\CurrentVersion\\Explorer\\StartupApproved\\StartupFolder";
constexpr wchar_t run_approval[] = L"Software\\Microsoft\\Windows\\CurrentVersion\\Explorer\\StartupApproved\\Run";

// Read-only hint. Explorer owns this undocumented metadata.
bool disabled_in_windows(const wchar_t *key, const wchar_t *name) {
    DWORD data[8]{}, bytes = sizeof(data);
    return RegGetValueW(HKEY_CURRENT_USER,key,name,RRF_RT_REG_BINARY,nullptr,data,&bytes) == ERROR_SUCCESS &&
           bytes >= sizeof(DWORD) && (data[0] == 3 || data[0] == 7);
}

struct StartupLink {
    HRESULT init = CoInitializeEx(nullptr, COINIT_APARTMENTTHREADED);
    IShellLinkW *link = nullptr;
    IPersistFile *file = nullptr;
    wchar_t exe[MAX_PATH]{}, path[MAX_PATH]{};

    ~StartupLink() {
        if (file) file->Release();
        if (link) link->Release();
        if (SUCCEEDED(init)) CoUninitialize();
    }

    bool open(bool create) {
        if (FAILED(init) && init != RPC_E_CHANGED_MODE) return false;
        DWORD n = GetModuleFileNameW(nullptr,exe,MAX_PATH);
        wchar_t dir[MAX_PATH]{};
        if (!n || n >= MAX_PATH || SHGetFolderPathW(nullptr,CSIDL_STARTUP |
                (create ? CSIDL_FLAG_CREATE : CSIDL_FLAG_DONT_VERIFY),nullptr,SHGFP_TYPE_CURRENT,dir) != S_OK ||
                wcslen(dir)+1+wcslen(link_name) >= MAX_PATH) return false;
        swprintf(path,MAX_PATH,L"%ls\\%ls",dir,link_name);
        return SUCCEEDED(CoCreateInstance(CLSID_ShellLink,nullptr,CLSCTX_INPROC_SERVER,
                         IID_IShellLinkW,reinterpret_cast<void **>(&link))) &&
               SUCCEEDED(link->QueryInterface(IID_IPersistFile,reinterpret_cast<void **>(&file)));
    }

    int match() {
        if (GetFileAttributesW(path) == INVALID_FILE_ATTRIBUTES) {
            DWORD error = GetLastError();
            return error == ERROR_FILE_NOT_FOUND || error == ERROR_PATH_NOT_FOUND ? 0 : -1;
        }
        wchar_t target[MAX_PATH]{}, args[MAX_PATH]{};
        // Never replace or remove another installation's shortcut.
        return SUCCEEDED(file->Load(path,STGM_READ)) &&
               link->GetPath(target,MAX_PATH,nullptr,SLGP_RAWPATH) == S_OK &&
               !_wcsicmp(target,exe) && SUCCEEDED(link->GetArguments(args,MAX_PATH)) && !args[0] ? 1 : -1;
    }

    int legacy() {
        wchar_t value[32768]{};
        DWORD bytes = sizeof(value);
        LONG result = RegGetValueW(HKEY_CURRENT_USER,run_key,L"BreakBuddy",RRF_RT_REG_SZ,nullptr,value,&bytes);
        if (result == ERROR_FILE_NOT_FOUND) return 0;
        if (result != ERROR_SUCCESS) return -1;
        wchar_t quoted[MAX_PATH+2];
        swprintf(quoted,MAX_PATH+2,L"\"%ls\"",exe);
        return !_wcsicmp(quoted,value);
    }
};

int64_t login_item_status() {
    StartupLink item;
    if (!item.open(false)) return -1;
    int found = item.match();
    if (found < 0) return -1;
    if (found) return disabled_in_windows(folder_approval,link_name) ? 2 : 1;
    int old = item.legacy();
    if (old <= 0) return old;
    return disabled_in_windows(run_approval,L"BreakBuddy") ? 2 : 3;
}

int64_t enable_login_item() {
    StartupLink item;
    if (!item.open(true) || item.match() != 0 || item.legacy() != 0) return -1;
    wchar_t dir[MAX_PATH];
    wcscpy(dir,item.exe);
    wchar_t *slash = wcsrchr(dir,L'\\');
    if (!slash) return -1;
    slash[1] = 0;
    if (FAILED(item.link->SetPath(item.exe)) || FAILED(item.link->SetWorkingDirectory(dir)) ||
        FAILED(item.link->SetDescription(L"BreakBuddy")) || FAILED(item.file->Save(item.path,TRUE))) return -1;
    SHChangeNotify(SHCNE_CREATE,SHCNF_PATHW,item.path,nullptr);
    int64_t status = login_item_status();
    return status == 1 || status == 2 ? status : -1;
}

int64_t disable_login_item() {
    StartupLink item;
    if (!item.open(false)) return -1;
    int found = item.match(), old = item.legacy();
    if (found < 0 || old < 0) return -1;
    if (old && RegDeleteKeyValueW(HKEY_CURRENT_USER,run_key,L"BreakBuddy") != ERROR_SUCCESS) return -1;
    if (found) {
        if (!DeleteFileW(item.path)) return -1;
        SHChangeNotify(SHCNE_DELETE,SHCNF_PATHW,item.path,nullptr);
    }
    return login_item_status() == 0 ? 0 : -1;
}
