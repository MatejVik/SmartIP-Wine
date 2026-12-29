# Instalace na Intel Macu

## Vstupní soubory

| Soubor | SHA-256 |
| --- | --- |
| SmartIPSetup_1.0.43.exe | `c9f5226937147aa1c46ae57220c0f64926d0e431b26951f568927b73e01a41ea` |
| wine-stable-11.0_1-macos-x64.tar.xz | `b50dc50ec7f41d58b115a6b685d4d1315ba3c797bd3aa0f49213f2703cb82388` |

Otisk EXE je vypočtený z místní kopie. Verze je uvedena na [stránce výrobce](https://www.genelec.com/smart-ip-manager). Instalátor obsahuje certifikát Genelec Oy a kontrolní součet Authenticode odpovídá obsahu souboru. Úplná validace řetězce důvěry ani odvolání certifikátu neproběhly.

Archiv Wine pochází z [vydání 11.0_1](https://github.com/Gcenx/macOS_Wine_builds/releases/tag/11.0_1). Otisk odpovídá GitHub Releases i [katalogu Homebrew](https://formulae.brew.sh/api/cask/wine-stable.json). Homebrew uvádí `fails_gatekeeper_check` a starší název souboru s příponou `-osx64.tar.xz`. Používáme přímo archiv z vydání s příponou `-macos-x64.tar.xz`. Neměníme nastavení Gatekeeperu.

## Rozložení

Pod `~/Library/Application Support/SmartIP-Wine/` je adresář `Runtime` pro rozbalený Wine, `Prefix` pro Windows a `Logs` pro lokální diagnostiku. Oddělený prefix izoluje konfiguraci Windows. Procesy Wine mají oprávnění aktuálního uživatele macOS.

## Zopakování instalace

Postup platí pro novou instalaci na Intel Macu se stejnou verzí systému a předem dostupným GStreamerem. Shellové bloky na sebe navazují. Pro sestavení spouštěče jsou potřeba vývojářské nástroje Apple. K diagnostice slouží Python 3.

1. Získat původní instalátor od Genelecu a archiv z odkazu výše. Porovnat oba kontrolní součty. Cesty níže předpokládají oba soubory ve Stažených. Při prvním ověření byl archiv Wine v dočasné pracovní složce mimo Git.
2. V čistém shellu připravit vlastní adresář a odmítnout přepis existující instalace.

```bash
set -eu
umask 077
root="$HOME/Library/Application Support/SmartIP-Wine"
archive="$HOME/Downloads/wine-stable-11.0_1-macos-x64.tar.xz"
exe="$HOME/Downloads/SmartIPSetup_1.0.43.exe"
test "$(shasum -a 256 "$archive" | cut -d' ' -f1)" = b50dc50ec7f41d58b115a6b685d4d1315ba3c797bd3aa0f49213f2703cb82388
test "$(shasum -a 256 "$exe" | cut -d' ' -f1)" = c9f5226937147aa1c46ae57220c0f64926d0e431b26951f568927b73e01a41ea
test ! -e "$root"
mkdir -m 700 "$root" "$root/Logs" "$root/Runtime"
tar -xf "$archive" -C "$root/Runtime"
export WINEPREFIX="$root/Prefix" WINEARCH=win64 WINEDEBUG=fixme-all
export WINEDLLOVERRIDES='winemenubuilder.exe,mscoree,mshtml=d'
export PATH="$root/Runtime/Wine Stable.app/Contents/Resources/wine/bin:/usr/bin:/bin:/usr/sbin:/sbin"
export MVK_CONFIG_LOG_LEVEL=0
wine --version
wine wineboot -i > "$root/Logs/wineboot.log" 2>&1
wine cmd /c ver
```

3. V čistém prefixu oddělit běžné složky Windows od macOS. Wine používá vlastní adresáře pro projekty a při startu nepotřebuje přístup k osobním Dokumentům. Výchozí mapování Z: nadále umožňuje přístup k souborům v rozsahu práv uživatele a nastavení soukromí macOS. Pro tento prefix nepoužíváme automatickou tvorbu zástupců v macOS, Mono ani Gecko.

```bash
desk="$WINEPREFIX/drive_c/users/$USER/Desktop"
if [ "$(readlink "$desk")" = "$HOME/Desktop" ]; then
  mv "$desk" "$root/OriginalDesktopLink"
  mkdir -m 700 "$desk"
fi
u="$WINEPREFIX/drive_c/users/$USER"
mkdir -p "$root/OriginalLinks"
for folder in Documents Downloads Music Pictures Videos; do
  target="$HOME/$folder"
  if [ "$folder" = Videos ]; then target="$HOME/Movies"; fi
  if [ -L "$u/$folder" ] && [ "$(readlink "$u/$folder")" = "$target" ]; then
    test ! -e "$root/OriginalLinks/$folder"
    mv "$u/$folder" "$root/OriginalLinks/$folder"
    mkdir -m 700 "$u/$folder"
  fi
done
```

4. Použít originální instalátor. Instalací přijímá uživatel licence dodavatelů, včetně licence Genelec přiložené k EXE. Interaktivní varianta umožní pročtení podmínek.

```bash
wine "$exe" /NORESTART '/LOG=C:\smartip-install.log'
wine sc.exe query 'Bonjour Service'
```

Při místní instalaci se navíc použily přepínače `/VERYSILENT /SUPPRESSMSGBOXES /SP- /NOICONS /MERGETASKS=!desktopicon` a výstup šel do `Logs/setup.log`. Instalátor zavolal `msiexec.exe` pro přibalený Bonjour64.msi. Ověřit v `Prefix/drive_c/smartip-install.log` úspěch Inno Setup i návratovou hodnotu 0 u MSI. Služba běží ve Wine, systémový Bonjour v macOS se nemění.

5. Při běžícím prefixu je možné získat ikonu z místního zástupce v nabídce Start. Jde o soubor PNG, i když původní pokus měl příponu .icns. Skript pro sestavení provede převod do ICNS. Bez ikony Genelecu použije ikonu Wine.

```bash
lnk="$WINEPREFIX/drive_c/ProgramData/Microsoft/Windows/Start Menu/Programs/Genelec/SmartIP/Smart IP Manager.lnk"
if [ -f "$lnk" ]; then
  XDG_DATA_HOME="$root/MenuData" XDG_CONFIG_HOME="$root/MenuConfig" \
    WINEDLLOVERRIDES='mscoree,mshtml=d' wine winemenubuilder.exe -t "$lnk" 'C:\SmartIP-icon.png'
fi
```

6. Po ukončení Manageru připravit [opravu zobrazení a běhovou kopii](zobrazeni.md) příkazem `./display/stage.sh` s nastaveným CXX. Následně v kořeni repozitáře sestavit spouštěč příkazem `./launcher/build.sh`. Skript ověří instalaci, sestaví lokální aplikaci a podepíše ji ad hoc. Existující spouštěč nepřepisuje. Volitelně lze jako první argument uvést jinou absolutní cestu k novému souboru .app. Samotný spouštěč obsahuje cestu relativní k domovskému adresáři a vyžaduje funkční runtime a prefix.

## Spouštěč 1.2

`launcher/main.swift` spouští Wine jako vlastní podřízený proces. Nabídka **Smart IP** v liště macOS zůstává dostupná i při problému s oknem Windows. Po ukončení podřízeného procesu spouštěč sám skončí. Neinstaluje žádnou položku po přihlášení.

Položka **Otevřít složku projektů** otevře Dokumenty prefixu. Výchozí pracovní data jsou v `Prefix/drive_c/users/<uživatel>/Documents/Genelec`. Při přenosu projektů zkontrolovat jejich skutečné umístění a zálohovat je.

Volba **Ukončit Smart IP Manager…** žádá v tomto konkrétním prefixu `taskkill /IM SmartIP.exe` bez přepínače /F. Pokud proces do osmi sekund neodejde, objeví se potvrzení s výchozí volbou **Nechat běžet**. Po výslovném potvrzení použije spouštěč TERM jen na vlastní podřízený proces. Nikdy nezastavuje všechny instance Wine. Vynucené ukončení může zahodit neuložené změny.

## Diagnostika

- V macOS otevřít uživatelské Aplikace přes Finder → Přejít → Přejít do složky → `~/Applications`. Spustit **Smart IP Manager**. Případná oprávnění k místní síti spravuje macOS. Provoz vyžaduje přístup do sítě s reproduktory.
- Při ověřování porovnat `dns-sd -B _smart_ip._tcp local.` s výsledkem v Manageru. Příkaz se zastaví pomocí Ctrl+C. Stejná instance může být viditelná na více rozhraních.
- V kořeni repozitáře spustit `python3 -B scripts/status.py`. Skript čte poslední relaci z logu a kontroluje živé spojení se službou Bonjour přes místní TCP port 5354. Stav Online je poslední zaznamenaný stav zařízení. Živý socket ke službě sám o sobě nedokazuje dostupnost reproduktoru.
- Log programu je v `Prefix/drive_c/users/<uživatel>/AppData/Roaming/SmartIP/log.txt`. Obsahuje identifikátory zařízení. Výstup Wine po startu z Finderu se při každém spuštění přepíše v `Logs/launcher.log`. Do repozitáře logy nevkládat.
- Při prvním startu s aktivní Wi-Fi a Ethernetem vyčkat až dvě minuty. Pokud zařízení zůstává Offline, lze zkontrolovat směrování přes `route -n get <IP-reproduktoru>` a zdrojové adresy přes `lsof -nP -iTCP:9000`. Zkontrolovat skutečné porty publikované službou Bonjour. V tomto testu obě zařízení nabízela port 9000.

## Návrat zpět

Ukončit Manager. Přesunout do zálohy spouštěč `~/Applications/Smart IP Manager.app` i celý adresář `~/Library/Application Support/SmartIP-Wine`. Uchovat vlastní projekty a uložené konfigurace také mimo prefix. Obnovení spočívá ve vrácení obou položek na původní místo. Tento postup nevyžaduje odebrání systémové služby ani zásah do Boot Campu.
