# Ověření na Macu

## 29. 12. 2026 – výchozí stav

- MacBookPro15,1, Intel Core i9-8950HK, macOS 15.7.9 (24G830). V systému již byl GStreamer 1.26.6.
- Po Wine 7.0 zůstala metadata Homebrew. Spustitelný Wine nebyl na PATH ani v obvyklé složce aplikací.
- Na svazku Boot Camp byla nalezena starší instalace Smart IP Manager 1.0.34. Nebyla spuštěna ani aktualizována.
- Stažená verze 1.0.43 má 32bitový instalátor Inno Setup a 64bitovou aplikaci. Instalační balík obsahuje i Bonjour64.msi. Aplikace využívá vyhledávání mDNS se službou `_smart_ip._tcp`.
- Kontrolní součet staženého archivu Wine souhlasí. Instalace a testování pokračují.
