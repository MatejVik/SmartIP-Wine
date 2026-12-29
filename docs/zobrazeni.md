# Oprava prázdného seznamu v Manageru 1.0.43

## Projev a kontrolovaný pokus

Na Intel Macu se současně aktivní Wi-Fi a USB Ethernetem mělo okno několik minut po startu stav **Uninitialized…**, vlevo pouze **root**. Stejná instance hlásila v logu dvě odlišná zařízení Online. Snímek samotného okna je důležitý, protože služba vyhledávání a překreslení okna se mohou lišit.

| Spuštění na Wine 11.0 | Pozorování |
| --- | --- |
| Standardní DXGI a Direct2D | Uninitialized, root, dva stavy Online v logu |
| Standardní DXGI, vypnuté Direct2D | Stejný problém. Diagnostika Wine zachytila volání `dxgi_output_WaitForVBlank` jako stub |
| Samostatná funkce čekání přes vyhledávací cestu WINEPATH nebo pracovní adresář | Loader DXGI nenalezl, chyba c0000135, varianta se nepoužívá |
| Softwarové vykreslení a lokální DXGI vedle nezměněné běhové kopie SmartIP.exe | **Found 2 devices**, rozbalená zóna **Default**, dva samostatné řádky se stavem **Online** |

Oba poslední běhy s fungujícím procesem používaly stejné zařízení, síť, prefix a uloženou konfiguraci. Do nastavení reproduktorů jsme nic nezapisovali. Připojení monitoru nebo změna sítě nebyly potřeba.

## Princip

[Zdroj Wine 11.0](https://github.com/wine-mirror/wine/blob/wine-11.0/dlls/dxgi/output.c#L337-L347) v metodě WaitForVBlank vrací E_NOTIMPL. Podobný problém překreslení řeší [hlášení Wine 56799](https://list.winehq.org/hyperkitty/list/wine-bugs@list.winehq.org/thread/JCBRA5FGEUAHOI6O3FULJJGXJ4WMGBOB/). Diagnostický pokus s `WINEDEBUG=fixme-all,fixme+dxgi,warn+dxgi,warn+timer` doložil, že tuto funkci volá i aktuální proces.

[display/timing.cpp](../display/timing.cpp) implementuje úzkou část veřejného rozhraní DXGI pro softwarové vykreslování. Nabízí seznam skutečných monitorů z Win32 a poskytuje periodické čekání 16 ms s návratovou hodnotou S_OK. Doba čekání se mění podle plánovače. Nejde o synchronizaci s hardwarem ani o časování zvuku. Knihovna neposkytuje obecný 3D renderer, swap chain ani správu barev. Do systému ani do jiných aplikací nepatří.

Jen pro tento proces používá spouštěč `d2d1=d;dxgi=n` v proměnné WINEDLLOVERRIDES. Původní instalace, systémové knihovny Wine i systém macOS zůstávají nedotčeny. Běhová kopie a knihovna jsou vedle sebe v `Prefix/drive_c/SmartIP-Display`. Spouštěč při startu porovnává kopii SmartIP.exe s originálem a při neshodě upozorní na nutnost obnovy.

## Reprodukce

Na Macu byl použit přenosný [LLVM-MinGW 20261215](https://github.com/mstorsjo/llvm-mingw/releases/tag/20261215), archiv llvm-mingw-20261215-ucrt-macos-universal.tar.xz. Otisk SHA-256 ověřený proti vydání je `b4351e7d29b9b0a706802a29e9006b0c617e06608d8d781d521d463c783bf46c`. Do Gitu nepatří překladač, sestavená DLL, kopie EXE ani zařízení v síti.

V kořeni repozitáře nastavit proměnnou CXX na absolutní cestu k překladači. Pro test je potřeba již existující prefix. Příkazy spouštět v samostatném shellu.

```bash
set -eu
export CXX="/cesta/k/llvm-mingw/bin/x86_64-w64-mingw32-clang++"
root="$HOME/Library/Application Support/SmartIP-Wine"
testdir="$(mktemp -d "${TMPDIR:-/tmp}/smartip-check.XXXXXXXX")"
./display/build.sh "$testdir"
"$CXX" -std=c++17 -Wall -Wextra -Werror -O2 -static display/test.cpp -o "$testdir/check.exe" -ldxgi -luser32
(
    cd "$testdir"
    export WINEPREFIX="$root/Prefix" WINEARCH=win64 WINEDEBUG=fixme-all
    export WINEDLLOVERRIDES='winemenubuilder.exe,mscoree,mshtml=d;d2d1=d;dxgi=n'
    export PATH="$root/Runtime/Wine Stable.app/Contents/Resources/wine/bin:/usr/bin:/bin:/usr/sbin:/sbin"
    wine ./check.exe
)
```

Dva nezávislé buildy daly shodný SHA-256 `c956587e2d667345e21edde864f5ccc7fa2bb32dc6dddd4132a3bddca1dac289`. Test porovnal rozměry přes rozhraní DXGI a Win32, ověřil konec enumerace a deset čekání na jednom monitoru za 186 ms. Návratový kód 0. Test nekomunikuje s reproduktory.

Při první instalaci po dokončení originálního setupu Genelec ukončit Manager a spustit `./display/stage.sh` a následně `./launcher/build.sh`. Oba skripty odmítnou přepsat existující cíl. Na již opraveném Macu tyto kroky neopakovat.

## Aktualizace a návrat

Před změnou ukončit program přes File → Exit, zálohovat projekty a přesunout složku SmartIP-Display i spouštěč do verzované zálohy. Aktualizovat originální aplikaci pouze původním instalátorem. Potom zopakovat přípravu kopie se stejnou verzí knihoven a prověřit kompatibilitu nové verze na obrazovce. Tento test je platný pouze pro 1.0.43.

Pro návrat na tomto Macu po ukončení přesunout spouštěč 1.2 do zálohy a zkopírovat `~/Library/Application Support/SmartIP-Wine/Launcher-1.1.backup` zpět pod názvem `~/Applications/Smart IP Manager.app`. Verze 1.1 spouští původní instalaci se standardním DXGI a vrací také původní problém prázdného okna.

## Ověření instalovaného balíčku

Spouštěč verze 1.2 prošel kontrolou podpisu `codesign --verify --strict`. Po spuštění z uživatelských Aplikací bylo ověřeno, že SmartIP.exe je podřízeným procesem spouštěče a používá právě DXGI ze složky SmartIP-Display. V okně byly dva řádky Online, při pozdější vizuální kontrole zůstaly oba řádky viditelné s oznámením dostupné aktualizace. Spouštěč jsme nechali běžet.

V oddělené pracovní složce byl znovu proveden stage.sh. Výsledná DLL byla po bajtech shodná s nasazenou knihovnou, kopie EXE s původním EXE. Opakované spuštění stage.sh nad stejným cílem a pokus sestavit již existující spouštěč oba skončily ochranou proti přepsání.
