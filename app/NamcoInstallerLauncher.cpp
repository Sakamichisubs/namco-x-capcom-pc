#define WIN32_LEAN_AND_MEAN
#include <windows.h>
#include <string>
#include <vector>

int WINAPI wWinMain(HINSTANCE, HINSTANCE, PWSTR, int) {
    std::vector<wchar_t> path(32768);
    DWORD n = GetModuleFileNameW(nullptr, path.data(), static_cast<DWORD>(path.size()));
    if (!n || n >= path.size()) return 1;
    std::wstring root(path.data(), n);
    root.resize(root.find_last_of(L"\\/"));
    std::wstring script = root + L"\\app\\namco-install.ps1";
    if (GetFileAttributesW(script.c_str()) == INVALID_FILE_ATTRIBUTES) {
        MessageBoxW(nullptr, L"Missing app\\namco-install.ps1. Extract the entire installer package.", L"Namco x Capcom PC", MB_OK | MB_ICONERROR);
        return 1;
    }
    wchar_t system[MAX_PATH];
    UINT len = GetSystemDirectoryW(system, MAX_PATH);
    if (!len || len >= MAX_PATH) return 1;
    std::wstring exe = std::wstring(system) + L"\\WindowsPowerShell\\v1.0\\powershell.exe";
    std::wstring cmd = L"\"" + exe + L"\" -NoProfile -ExecutionPolicy Bypass -STA -File \"" + script + L"\"";
    STARTUPINFOW si{}; si.cb = sizeof(si);
    PROCESS_INFORMATION pi{};
    if (!CreateProcessW(exe.c_str(), cmd.data(), nullptr, nullptr, FALSE, CREATE_NO_WINDOW, nullptr, root.c_str(), &si, &pi)) {
        std::wstring error = L"Unable to start the installer. Windows error: " + std::to_wstring(GetLastError());
        MessageBoxW(nullptr, error.c_str(), L"Namco x Capcom PC", MB_OK | MB_ICONERROR);
        return 1;
    }
    CloseHandle(pi.hThread); CloseHandle(pi.hProcess);
    return 0;
}
