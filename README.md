# Smart IP Manager na macOS přes Wine

Cílem je používat Genelec Smart IP Manager 1.0.43 na Intel Macu bez restartu do Windows. Projekt dokumentuje lokální provoz a ověření, zda aplikace najde reproduktory v síti a přečte jejich stav. Genelec uvádí jako podporované systémy [Windows 10 a 11](https://support.genelec.com/hc/en-us/articles/360013237019-How-can-I-control-the-system).

## Rozsah

- Samostatný Wine v uživatelské knihovně a vlastní 64bitové prostředí Windows (prefix). Instalace v Boot Campu a ostatní prostředí Wine zůstávají oddělená.
- Původní [instalátor Genelec](https://www.genelec.com/smart-ip-manager) beze změn. Tento repozitář neobsahuje binární soubory Genelec, Apple ani Wine.
- Ověření začíná spuštěním aplikace. Následuje kontrola služby Bonjour, vyhledání zařízení a načtení stavu. Každý krok má vlastní výsledek.
- Do Gitu patří postupy, zdroje pomocných nástrojů a shrnutí měření. Logy, údaje o zařízeních, adresy v síti a soukromé soubory zůstávají lokální.

[Postup a kontrolní součty](docs/postup.md) · [Průběh ověření](docs/overeni.md)
