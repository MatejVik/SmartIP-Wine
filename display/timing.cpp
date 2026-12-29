// Minimal DXGI implementation for software rendering in this version of Smart IP Manager.
// Win32 enumerates the actual monitors. The timer runs independently of the display's vertical sync.
#include <windows.h>
#include <dxgi.h>
#include <new>
#include <cwchar>

template<class Interface> class Object : public Interface {
    LONG refs = 1;
protected:
    virtual ~Object() = default;
public:
    HRESULT STDMETHODCALLTYPE QueryInterface(REFIID id, void** out) override {
        if (!out) return E_POINTER;
        *out = nullptr;
        if (id != __uuidof(IUnknown) && id != __uuidof(IDXGIObject) && id != __uuidof(Interface))
            return E_NOINTERFACE;
        *out = static_cast<Interface*>(this);
        AddRef();
        return S_OK;
    }
    ULONG STDMETHODCALLTYPE AddRef() override { return InterlockedIncrement(&refs); }
    ULONG STDMETHODCALLTYPE Release() override {
        const auto count = InterlockedDecrement(&refs);
        if (!count) delete this;
        return count;
    }
    HRESULT STDMETHODCALLTYPE SetPrivateData(REFGUID, UINT, const void*) override { return E_NOTIMPL; }
    HRESULT STDMETHODCALLTYPE SetPrivateDataInterface(REFGUID, const IUnknown*) override { return E_NOTIMPL; }
    HRESULT STDMETHODCALLTYPE GetPrivateData(REFGUID, UINT*, void*) override { return DXGI_ERROR_NOT_FOUND; }
    HRESULT STDMETHODCALLTYPE GetParent(REFIID, void** out) override {
        if (out) *out = nullptr;
        return E_NOINTERFACE;
    }
};

class Output final : public Object<IDXGIOutput> {
    HMONITOR monitor;
public:
    explicit Output(HMONITOR handle) : monitor(handle) {}
    HRESULT STDMETHODCALLTYPE GetDesc(DXGI_OUTPUT_DESC* desc) override {
        if (!desc) return E_POINTER;
        *desc = {};
        MONITORINFOEXW info{};
        info.cbSize = sizeof(info);
        if (!GetMonitorInfoW(monitor, &info)) return DXGI_ERROR_NOT_FOUND;
        desc->Monitor = monitor;
        desc->DesktopCoordinates = info.rcMonitor;
        desc->AttachedToDesktop = TRUE;
        desc->Rotation = DXGI_MODE_ROTATION_IDENTITY;
        lstrcpynW(desc->DeviceName, info.szDevice, 32);
        return S_OK;
    }
    HRESULT STDMETHODCALLTYPE WaitForVBlank() override {
        // Approximate 60 Hz without busy-waiting or changing the system timer resolution.
        Sleep(16);
        return S_OK;
    }
    HRESULT STDMETHODCALLTYPE GetDisplayModeList(DXGI_FORMAT, UINT, UINT*, DXGI_MODE_DESC*) override { return E_NOTIMPL; }
    HRESULT STDMETHODCALLTYPE FindClosestMatchingMode(const DXGI_MODE_DESC*, DXGI_MODE_DESC*, IUnknown*) override { return E_NOTIMPL; }
    HRESULT STDMETHODCALLTYPE TakeOwnership(IUnknown*, BOOL) override { return DXGI_ERROR_UNSUPPORTED; }
    void STDMETHODCALLTYPE ReleaseOwnership() override {}
    HRESULT STDMETHODCALLTYPE GetGammaControlCapabilities(DXGI_GAMMA_CONTROL_CAPABILITIES*) override { return E_NOTIMPL; }
    HRESULT STDMETHODCALLTYPE SetGammaControl(const DXGI_GAMMA_CONTROL*) override { return E_NOTIMPL; }
    HRESULT STDMETHODCALLTYPE GetGammaControl(DXGI_GAMMA_CONTROL*) override { return E_NOTIMPL; }
    HRESULT STDMETHODCALLTYPE SetDisplaySurface(IDXGISurface*) override { return E_NOTIMPL; }
    HRESULT STDMETHODCALLTYPE GetDisplaySurfaceData(IDXGISurface*) override { return E_NOTIMPL; }
    HRESULT STDMETHODCALLTYPE GetFrameStatistics(DXGI_FRAME_STATISTICS*) override { return E_NOTIMPL; }
};

class Adapter final : public Object<IDXGIAdapter> {
    struct Selection { UINT index; HMONITOR monitor; };
    static BOOL CALLBACK selectMonitor(HMONITOR monitor, HDC, LPRECT, LPARAM data) {
        auto& selection = *reinterpret_cast<Selection*>(data);
        if (selection.index > 0) { --selection.index; return TRUE; }
        selection.monitor = monitor;
        return FALSE;
    }
public:
    HRESULT STDMETHODCALLTYPE EnumOutputs(UINT index, IDXGIOutput** out) override {
        if (!out) return E_POINTER;
        *out = nullptr;
        Selection selection{index, nullptr};
        EnumDisplayMonitors(nullptr, nullptr, selectMonitor, reinterpret_cast<LPARAM>(&selection));
        if (!selection.monitor) return DXGI_ERROR_NOT_FOUND;
        *out = new (std::nothrow) Output(selection.monitor);
        return *out ? S_OK : E_OUTOFMEMORY;
    }
    HRESULT STDMETHODCALLTYPE GetDesc(DXGI_ADAPTER_DESC* desc) override {
        if (!desc) return E_POINTER;
        *desc = {};
        lstrcpynW(desc->Description, L"Smart IP software display", 128);
        return S_OK;
    }
    HRESULT STDMETHODCALLTYPE CheckInterfaceSupport(REFGUID, LARGE_INTEGER*) override { return DXGI_ERROR_UNSUPPORTED; }
};

class Factory final : public Object<IDXGIFactory> {
public:
    HRESULT STDMETHODCALLTYPE EnumAdapters(UINT index, IDXGIAdapter** out) override {
        if (!out) return E_POINTER;
        *out = nullptr;
        if (index != 0) return DXGI_ERROR_NOT_FOUND;
        *out = new (std::nothrow) Adapter();
        return *out ? S_OK : E_OUTOFMEMORY;
    }
    HRESULT STDMETHODCALLTYPE MakeWindowAssociation(HWND, UINT) override { return E_NOTIMPL; }
    HRESULT STDMETHODCALLTYPE GetWindowAssociation(HWND*) override { return E_NOTIMPL; }
    HRESULT STDMETHODCALLTYPE CreateSwapChain(IUnknown*, DXGI_SWAP_CHAIN_DESC*, IDXGISwapChain**) override { return DXGI_ERROR_UNSUPPORTED; }
    HRESULT STDMETHODCALLTYPE CreateSoftwareAdapter(HMODULE, IDXGIAdapter**) override { return DXGI_ERROR_UNSUPPORTED; }
};

extern "C" HRESULT WINAPI CreateDXGIFactory(REFIID id, void** out) {
    if (!out) return E_POINTER;
    *out = nullptr;
    auto* factory = new (std::nothrow) Factory();
    if (!factory) return E_OUTOFMEMORY;
    const auto hr = factory->QueryInterface(id, out);
    factory->Release();
    return hr;
}
