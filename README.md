# Smart IP Manager na macOS přes Wine

Cílem je používat Genelec Smart IP Manager 1.0.43 na Intel Macu bez restartu do Windows. Projekt dokumentuje lokální provoz a ověření, zda aplikace najde reproduktory v síti a přečte jejich stav. Genelec uvádí jako podporované systémy [Windows 10 a 11](https://support.genelec.com/hc/en-us/articles/360013237019-How-can-I-control-the-system).

## Spuštění na tomto Macu

Ve Finderu otevřít **Přejít → Přejít do složky** (⇧⌘G), zadat `~/Applications` a otevřít **Smart IP Manager.app**. Aplikace se spouští bez Terminálu. V horní liště macOS je během jejího běhu nabídka **Smart IP** s přístupem k souborům a možností ukončení.

Na Macu s macOS 15.7.9 a Wine 11.0 se při startu přes spouštěč 1.1 připojily oba skutečné reproduktory do pěti sekund od začátku logu. Aplikace zaznamenala oba jako **Online**. Při jedné pozdější obnově byla obě zařízení přibližně sekundu Offline. Řádné ukončení přes File → Exit bylo ověřeno. Dlouhodobá stabilita, změny konfigurace, aktualizace firmwaru ani zvukový přenos nebyly součástí ověření.

## Ukončení

Přednostně použít **File → Exit** v okně Manageru. Pokud okno nereaguje, v horní liště macOS použít **Smart IP → Ukončit Smart IP Manager…**. Po osmi sekundách může spouštěč nabídnout vynucení. Nejprve zkontrolovat případný dialog a neuložené změny. Volba **Nechat běžet** zachová relaci. Vynucení ukončí jen proces spuštěný tímto spouštěčem a může zahodit neuloženou práci.

## Rozsah

- Samostatný Wine v uživatelské knihovně a vlastní 64bitové prostředí Windows (prefix). Instalace v Boot Campu a ostatní prostředí Wine zůstávají oddělená.
- Původní [instalátor Genelec](https://www.genelec.com/smart-ip-manager) beze změn. Tento repozitář neobsahuje binární soubory Genelec, Apple ani Wine.
- Ověření začíná spuštěním aplikace. Následuje kontrola služby Bonjour, vyhledání zařízení a načtení stavu. Každý krok má vlastní výsledek.
- Do Gitu patří postupy, zdroje pomocných nástrojů a shrnutí měření. Logy, údaje o zařízeních, adresy v síti a soukromé soubory zůstávají lokální.

[Postup a kontrolní součty](docs/postup.md) · [Průběh ověření](docs/overeni.md)
