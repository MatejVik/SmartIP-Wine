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
