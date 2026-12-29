// Test the functions needed to repaint the window without connecting to any speakers.
#include <windows.h>
#include <dxgi.h>
#include <cstdio>

int main() {
    IDXGIFactory* factory = nullptr;
    if (FAILED(CreateDXGIFactory(__uuidof(IDXGIFactory), reinterpret_cast<void**>(&factory))) || !factory) return 1;
    IDXGIAdapter* adapter = nullptr;
    if (FAILED(factory->EnumAdapters(0, &adapter)) || !adapter) return 2;
    IDXGIAdapter* extra = nullptr;
    if (factory->EnumAdapters(1, &extra) != DXGI_ERROR_NOT_FOUND || extra) return 3;
    UINT count = 0;
    for (; count < 64; ++count) {
        IDXGIOutput* out = nullptr;
        auto hr = adapter->EnumOutputs(count, &out);
        if (hr == DXGI_ERROR_NOT_FOUND) break;
        if (FAILED(hr) || !out) return 4;
        DXGI_OUTPUT_DESC d{};
        if (FAILED(out->GetDesc(&d)) || !d.Monitor || !d.AttachedToDesktop) return 5;
        MONITORINFO info{};
        info.cbSize = sizeof(info);
        if (!GetMonitorInfoW(d.Monitor, &info) || !EqualRect(&d.DesktopCoordinates, &info.rcMonitor)) return 6;
        auto start = GetTickCount64();
        for (int i=0; i<10; ++i) if (out->WaitForVBlank() != S_OK) return 7;
        auto elapsed = GetTickCount64() - start;
        std::printf("output %u, 10 waits: %llu ms\n", count, static_cast<unsigned long long>(elapsed));
        if (elapsed < 100 || elapsed > 2000) return 8;
        out->Release();
    }
    adapter->Release();
    factory->Release();
    return count == 0 || count == 64 ? 9 : 0;
}
