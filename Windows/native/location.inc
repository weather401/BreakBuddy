// WinRT ABI subset for Windows.Devices.Geolocation, as declared in Windows.winmd.
// All operations run on the settings UI thread. No callbacks survive DLL teardown.
namespace Geo {
constexpr IID statics_id = {0x9a8e7571,0x2df5,0x4591,{0x9f,0x87,0xeb,0x5f,0xd8,0x94,0xe9,0xb7}};
constexpr IID locator_id = {0xa9c3bf62,0x4524,0x4989,{0x8a,0xa9,0xde,0x01,0x9d,0x2e,0x55,0x1f}};
constexpr wchar_t type[] = L"Windows.Devices.Geolocation.Geolocator";
template<class T> struct Operation : IInspectable {
    virtual HRESULT STDMETHODCALLTYPE put_Completed(IUnknown *) = 0;
    virtual HRESULT STDMETHODCALLTYPE get_Completed(IUnknown **) = 0;
    virtual HRESULT STDMETHODCALLTYPE GetResults(T *) = 0;
};
struct Coordinate : IInspectable {
    virtual HRESULT STDMETHODCALLTYPE get_Latitude(double *) = 0;
    virtual HRESULT STDMETHODCALLTYPE get_Longitude(double *) = 0;
};
struct Position : IInspectable {
    virtual HRESULT STDMETHODCALLTYPE get_Coordinate(Coordinate **) = 0;
};
struct Statics : IInspectable {
    virtual HRESULT STDMETHODCALLTYPE RequestAccessAsync(Operation<int> **) = 0;
};
struct Locator : IInspectable {
    virtual HRESULT STDMETHODCALLTYPE get_DesiredAccuracy(int *) = 0;
    virtual HRESULT STDMETHODCALLTYPE put_DesiredAccuracy(int) = 0;
    virtual HRESULT STDMETHODCALLTYPE get_MovementThreshold(double *) = 0;
    virtual HRESULT STDMETHODCALLTYPE put_MovementThreshold(double) = 0;
    virtual HRESULT STDMETHODCALLTYPE get_ReportInterval(UINT32 *) = 0;
    virtual HRESULT STDMETHODCALLTYPE put_ReportInterval(UINT32) = 0;
    virtual HRESULT STDMETHODCALLTYPE get_LocationStatus(int *) = 0;
    virtual HRESULT STDMETHODCALLTYPE GetGeopositionAsync(Operation<Position *> **) = 0;
};

template<class T> void release(T *&p) {
    if (p) p->Release();
    p = nullptr;
}
bool initialized;
HSTRING name;
Operation<int> *permission;
Locator *locator;
Operation<Position *> *fix;
IAsyncInfo *info;
constexpr int waiting = -5, locating = -1, denied = -2, unavailable = -4, no_fix = -6;
int failure(HRESULT hr) {
    return hr == E_ACCESSDENIED || hr == HRESULT_FROM_WIN32(ERROR_ACCESS_DISABLED_BY_POLICY)
        ? denied : unavailable;
}
void clear_operation() {
    if (info) {
        AsyncStatus state;
        if (SUCCEEDED(info->get_Status(&state)) && state == Started) info->Cancel();
        else info->Close();
        release(info);
    }
    release(permission);
    release(fix);
}
void reset() {
    clear_operation();
    release(locator);
    if (name) WindowsDeleteString(name);
    name = nullptr;
    if (initialized) RoUninitialize();
    initialized = false;
}
int start() {
    reset();
    HRESULT hr = RoInitialize(RO_INIT_SINGLETHREADED);
    if (hr == RPC_E_CHANGED_MODE) hr = RoInitialize(RO_INIT_MULTITHREADED);
    if (FAILED(hr)) return failure(hr);
    initialized = true;
    hr = WindowsCreateString(type, ARRAYSIZE(type)-1, &name);
    Statics *factory = nullptr;
    if (SUCCEEDED(hr)) hr = RoGetActivationFactory(name,statics_id,reinterpret_cast<void **>(&factory));
    if (SUCCEEDED(hr)) hr = factory->RequestAccessAsync(&permission);
    release(factory);
    if (SUCCEEDED(hr)) hr = permission->QueryInterface(IID_IAsyncInfo,reinterpret_cast<void **>(&info));
    return FAILED(hr) ? failure(hr) : waiting;
}
int begin_fix() {
    clear_operation();
    IInspectable *instance = nullptr;
    HRESULT hr = RoActivateInstance(name,&instance);
    if (SUCCEEDED(hr)) hr = instance->QueryInterface(locator_id,reinterpret_cast<void **>(&locator));
    release(instance);
    if (SUCCEEDED(hr)) hr = locator->GetGeopositionAsync(&fix);
    if (SUCCEEDED(hr)) hr = fix->QueryInterface(IID_IAsyncInfo,reinterpret_cast<void **>(&info));
    return FAILED(hr) ? failure(hr) : locating;
}
int poll() {
    if (!info) return unavailable;
    AsyncStatus state;
    HRESULT hr = info->get_Status(&state);
    if (FAILED(hr)) return failure(hr);
    if (state == Started) return permission ? waiting : locating;
    if (state != Completed) {
        HRESULT error = E_FAIL;
        info->get_ErrorCode(&error);
        return failure(error) == denied ? denied : (fix ? no_fix : unavailable);
    }
    if (permission) {
        int access = 0;
        hr = permission->GetResults(&access);
        if (FAILED(hr)) return failure(hr);
        if (access != 1) return access == 2 ? denied : unavailable;
        return begin_fix();
    }
    Position *point = nullptr;
    Coordinate *coordinate = nullptr;
    double lat = 0, lon = 0;
    hr = fix->GetResults(&point);
    if (SUCCEEDED(hr) && point) hr = point->get_Coordinate(&coordinate);
    release(point);
    if (!coordinate) return failure(hr) == denied ? denied : no_fix;
    hr = coordinate->get_Latitude(&lat);
    if (SUCCEEDED(hr)) hr = coordinate->get_Longitude(&lon);
    release(coordinate);
    if (FAILED(hr)) return failure(hr);
    if (!(fabs(lat)<=90 && fabs(lon)<=180)) return no_fix;
    return (lround(lat*10)+900)*3601+lround(lon*10)+1800;
}
int finish(int result) {
    if (result != waiting && result != locating) reset();
    return result;
}
}
int64_t request_weather_location() { return Geo::finish(Geo::start()); }
int64_t poll_weather_location() { return Geo::finish(Geo::poll()); }
int64_t cancel_weather_location() { Geo::reset(); return 0; }
