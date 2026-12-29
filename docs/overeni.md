# Ověření na Macu

## 29. 12. 2026 – výchozí stav

- MacBookPro15,1, Intel Core i9-8950HK, macOS 15.7.9 (24G830). V systému již byl GStreamer 1.26.6.
- Po Wine 7.0 zůstala metadata Homebrew. Spustitelný Wine nebyl na PATH ani v obvyklé složce aplikací.
- Na svazku Boot Camp byla nalezena starší instalace Smart IP Manager 1.0.34. Nebyla spuštěna ani aktualizována.
- Stažená verze 1.0.43 má 32bitový instalátor Inno Setup a 64bitovou aplikaci. Instalační balík obsahuje i Bonjour64.msi. Aplikace využívá vyhledávání mDNS se službou `_smart_ip._tcp`.
- Kontrolní součet staženého archivu Wine souhlasí. Instalace a testování pokračují.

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
