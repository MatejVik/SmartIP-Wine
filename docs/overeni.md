# Ověření na Macu

## 29. 12. 2026 – výchozí stav

- MacBookPro15,1, Intel Core i9-8950HK, macOS 15.7.9 (24G830). V systému již byl GStreamer 1.26.6.
- Po Wine 7.0 zůstala metadata Homebrew. Spustitelný Wine nebyl na PATH ani v obvyklé složce aplikací.
- Na svazku Boot Camp byla nalezena starší instalace Smart IP Manager 1.0.34. Nebyla spuštěna ani aktualizována.
- Stažená verze 1.0.43 má 32bitový instalátor Inno Setup a 64bitovou aplikaci. Instalační balík obsahuje i Bonjour64.msi. Aplikace využívá vyhledávání mDNS se službou `_smart_ip._tcp`.
- Kontrolní součet staženého archivu Wine souhlasí.

## Instalace a první běh

| Ověření | Výsledek | Pozorování |
| --- | --- | --- |
| Wine a prefix | OVĚŘENO | wine-11.0, win64, cmd hlásí Windows 10.0.19045 |
| Instalace | OVĚŘENO | Inno Setup 6.2.2 instalaci dokončil, Bonjour64.msi vrátil 0 |
| Genelec | OVĚŘENO | SmartIP.exe je x86-64, běžící aplikace zaznamenala vlastní verzi 1.0.43 |
| Služba Bonjour | OVĚŘENO | RUNNING, spojení aplikace a mDNSResponder.exe přes loopback TCP 5354 |
| Nativní mDNS | OVĚŘENO | Dvě odlišné služby Smart IP na USB Ethernetu AX88179A, obě na portu 9000 |
| Vyhledání pod Wine | OVĚŘENO | Úspěšný vstup do multicastové skupiny, obě zařízení v logu Manageru |
| První spojení | NEÚSPĚCH | Dva pokusy přes zdrojovou adresu Wi-Fi zůstaly v SYN_SENT, WinINet 12029 |
| Automatické opakování | OVĚŘENO | Obě zařízení přešla do Online, u obou Manager zaevidoval události |
| Změny na reproduktorech | NETESTOVÁNO | Nebyly zadány změny profilů, úrovní, zpoždění, firmwaru ani síťové konfigurace |

Časy v místním čase Macu. První start v 11:03:21, detekce obou zařízení v 11:03:28. První spojení skončilo v 11:04:43 chybou. Obě zařízení byla Online v 11:04:46. MAC adresy, názvy ani IP adresy zde nejsou uloženy.

Při následné kontrole macOS směroval obě link-local adresy na Ethernet. Neautentizovaný GET na cestu /device/info dosáhl obou zařízení přes automatický výběr i při explicitní volbě Ethernetu. Odpověď HTTP 401 potvrzuje dostupnost služby, sama o sobě nepotvrzuje načtení stavu. Stav Online zaznamenal přímo Manager. Příčinu počáteční volby zdrojové adresy jsme neprokázali. Nastavení macOS, pořadí rozhraní ani směrovací tabulka se ručně neměnily.

Wine při prvním spuštění vypsal upozornění na rozlišení jména hostitele, deaktivovaný winemenubuilder a chybějící třídu COM. Inicializace prefixu hlásila také chyby OLE a chybějící položky USB a Bluetooth. Při testu nezabránily připojení obou zařízení. Protokol aplikace hned po připojení uváděl i události Clip detected a profile changed. Samotný záznam neurčuje čas jejich skutečného vzniku ani aktuální přebuzení.

## Opravy po prvním startu

- Uživatel potvrdil viditelné okno. První instance po žádosti o zavření zůstávala spuštěná a uživatel ji také nedokázal zavřít. Po kontrole PID i pracovního adresáře byla zastavena signálem TERM. Důvod nereagujícího okna nebyl jednoznačně určen.
- První verze spouštěče při spuštění z macOS čekala na přístup k Dokumentům. Systémový záznam TCC obsahoval žádost pro DocumentsFolder, proces čekal v getxattr. Tento start skončil před inicializací Manageru. Oprava zachovala původní odkazy z prefixu a nahradila je vlastními složkami Windows. Oprávnění macOS jsme neměnili.
- Verze 1.1 přidala vlastní nabídku v macOS a samostatný proces spouštěče, který sleduje životní cyklus programu. Starší spouštěč je uložen jako Launcher-1.0.backup v lokální složce SmartIP-Wine.

## Opakovaný start ze spouštěče 1.1

Log nové relace začal v 11:21:37. V 11:21:42 byla obě zařízení Online. Log neobsahoval hlášení Could not connect. Ověřili jsme připojení k multicastu a živé spojení na port 5354. Kontrola příbuznosti procesů potvrdila, že SmartIP.exe spustila aplikace z uživatelské složky Applications. Záznam o čekání na přístup k Dokumentům se neopakoval. Wine rovněž hlásil nedostupný Kerberos. Vliv na spojení s těmito dvěma zařízeními se neprojevil.

Automatizace ovládání macOS nedokázala číst obsah okna Wine. Síťový výsledek je založen na přímých záznamech Manageru a systému.

## Závěr ověření

Uživatel potvrdil, že nabídka **File** funguje a po **Exit** se okno zavřelo. Log zaznamenal `Shutting down...` a `Stopping Bonjour browser`. Kontrola procesů po ukončení potvrdila, že skončil Manager, nativní spouštěč, wineserver i mDNSResponder.exe. Port 5354 už nebyl obsazen. Systémové služby Apple zůstaly v provozu. Nouzové vynucení z nabídky spouštěče 1.1 jsme netestovali.

Během druhé relace bylo deset záznamů `Speaker not found in event monitor`. V 11:23:15 se u obou zařízení objevil stav Offline a následná inicializace. V 11:23:16 byla obě opět Online. Důvod této obnovy nebyl prokázán. Test potvrdil funkční detekci, připojení i ukončení, dlouhodobá stabilita zatím není ověřena.

Manager si v izolovaných Dokumentech vytvořil i lokální soubor firmwaru. Žádnou aktualizaci zařízení jsme nespouštěli. Složka Genelec vytvořená v osobních Dokumentech při prvním pokusu obsahovala jen mezipaměť a prázdný dočasný soubor. Po kontrole vzniku a obsahu byla přesunuta do `~/Library/Application Support/SmartIP-Wine/FirstRun-Genelec`.
