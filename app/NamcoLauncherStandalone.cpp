#define WIN32_LEAN_AND_MEAN
#define NOMINMAX
#include <windows.h>
#include <filesystem>
#include <string>
#include <vector>
#include <stdexcept>
namespace fs = std::filesystem;
int WINAPI wWinMain(HINSTANCE,HINSTANCE,PWSTR,int) {
 try {
  wchar_t path[32768]{};
  DWORD n=GetModuleFileNameW(nullptr,path,32768);
  if (!n || n>=32768) throw std::runtime_error("Cannot locate launcher");
  const auto root=fs::path(path).parent_path();
  const auto ini=root/L"settings.ini";
  wchar_t aspect[32]{};
  GetPrivateProfileStringW(L"Graphics",L"AspectRatio",L"16:9",aspect,32,ini.c_str());
  bool wide=std::wstring(aspect)!=L"4:3";
  auto game=root/L"games"/(wide?L"wide":L"classic");
  auto exe=root/(wide?L"Game169.exe":L"Game43.exe");
  auto elf=game/(wide?L"patched":L"disc")/L"SLPS_255.05";
  auto iso=root/L"disc.iso";
  auto saves=root/L"saves";
  auto quick=saves/(wide?L"states169":L"states43");
  fs::create_directories(quick);
  for (auto p:{exe,elf,iso}) if (!fs::is_regular_file(p)) {MessageBoxW(nullptr,p.c_str(),L"Missing game file",MB_OK|MB_ICONERROR);return 1;}
  auto quote=[](const fs::path& p){return L"\""+p.wstring()+L"\"";};
  std::wstring cmd=quote(exe)+L" "+quote(elf)+L" --disc "+quote(iso)+L" --window --game-dir "+quote(game)+L" --memcard "+quote(saves/L"memcard.ps2")+L" --quick-dir "+quote(quick);
  if(wide){auto patches=game/L"patches.txt";if(!fs::is_regular_file(patches))throw std::runtime_error("Missing patches.txt");cmd+=L" --widescreen --patches "+quote(patches);}
  SetEnvironmentVariableW(L"NAMCO_PC_STANDALONE",L"1");
  SetEnvironmentVariableW(L"PS2_WINDOW_TITLE",L"Namco x Capcom PC");
  SetEnvironmentVariableW(L"PS2_SCALE",nullptr);
  SetEnvironmentVariableW(L"NAMCO_HD_ACTIVE",GetPrivateProfileIntW(L"Graphics",L"HDTextures",1,ini.c_str())?L"1":L"0");
  auto hd=root/L"textures"/L"replacements";
  SetEnvironmentVariableW(L"NAMCO_PCSX2_PACK",fs::is_directory(hd)?hd.c_str():nullptr);
  SetEnvironmentVariableW(L"NAMCO_HASH_DIAG",nullptr);
  SetEnvironmentVariableW(L"PS2_TEX_DUMP",nullptr);
  SetEnvironmentVariableW(L"PS2_TEX_OVERRIDES",nullptr);
  SetEnvironmentVariableW(L"PS2_TEX_OVERRIDE_DIR",nullptr);
  STARTUPINFOW si{};si.cb=sizeof(si);PROCESS_INFORMATION pi{};
  if(!CreateProcessW(exe.c_str(),cmd.data(),nullptr,nullptr,FALSE,0,nullptr,root.c_str(),&si,&pi)){MessageBoxW(nullptr,(L"Windows error: "+std::to_wstring(GetLastError())).c_str(),L"Cannot start game",MB_OK|MB_ICONERROR);return 1;}
  CloseHandle(pi.hThread);CloseHandle(pi.hProcess);return 0;
 } catch(const std::exception& e){MessageBoxA(nullptr,e.what(),"Namco x Capcom launcher",MB_OK|MB_ICONERROR);return 1;}
}
