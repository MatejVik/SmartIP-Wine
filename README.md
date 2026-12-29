# Smart IP Manager na macOS přes Wine

Cílem je používat Genelec Smart IP Manager 1.0.43 na Intel Macu bez restartu do Windows. Projekt dokumentuje lokální provoz a ověření, zda aplikace najde reproduktory v síti a přečte jejich stav. Genelec uvádí jako podporované systémy [Windows 10 a 11](https://support.genelec.com/hc/en-us/articles/360013237019-How-can-I-control-the-system).

## Spuštění na tomto Macu

Ve Finderu otevřít **Přejít → Přejít do složky** (⇧⌘G), zadat `~/Applications` a otevřít **Smart IP Manager.app**. Aplikace se spouští bez Terminálu. V horní liště macOS je během jejího běhu nabídka **Smart IP** s přístupem k souborům a možností ukončení.

**Ověřená verze spouštěče 1.2** na macOS 15.7.9 a Wine 11.0 opravuje prázdné okno `Uninitialized… / root`. Při startu jsme viděli **Found 2 devices**, dva řádky v zóně **Default** a stav **Online** u obou.

**29. 12. 2026 jsme přes Wine postupně aktualizovali dva Genelecy 4430 z 1.3.6 a 1.4.5 na 1.5.2.** Každý se automaticky restartoval a po návratu jsme aktualizaci potvrdili. Verzi ověřilo API obou zařízení a nová relace Manageru ukázala oba Online s aktuálním firmwarem. [Protokol aktualizací](docs/firmware.md) vysvětluje také dočasný stav Error u prvního kusu. Výsledek platí pro tuto dvojici a sestavu.

Manager automaticky prohledává síťová rozhraní. V ověřené verzi 1.0.43 [Settings → Audio network](docs/stabilita.md#settings--audio-network-v-1043) obsahuje přihlašovací údaje a port pro monitorování. Síťovou kartu tam ručně vybrat nelze. Na testovaném Macu byla současně aktivní Wi-Fi a USB Ethernet a obě zařízení byla dostupná na Ethernetu bez ručního přepínání. Pro zobrazení detailu vybrat jméno zařízení vlevo, pravý panel před výběrem čeká na zvolení reproduktoru. Hlasitost, zvukové profily, změny konfigurace ani přenos zvuku tento projekt neověřuje.

Při **File → Query/refresh devices** jsme u obou zařízení zopakovali krátký stav Offline. Oba řádky se vrátily do Online ve stejné sekundě. Pokud zařízení po obnově zůstanou Offline, zkontrolovat spojení samostatně podle protokolu.

- [Oprava zobrazení, sestavení a návrat](docs/zobrazeni.md)
- [Výsledky měření stability a příčina krátkého Offline](docs/stabilita.md)
- [Firmware 44x0 1.5.2, změny a rizika aktualizace přes Wine](docs/firmware.md)

## Ukončení

Přednostně použít **File → Exit** v okně Manageru. Pokud okno nereaguje, v horní liště macOS použít **Smart IP → Ukončit Smart IP Manager…**. Po osmi sekundách může spouštěč nabídnout vynucení. Nejprve zkontrolovat případný dialog a neuložené změny. Volba **Nechat běžet** zachová relaci. Vynucení ukončí jen proces spuštěný tímto spouštěčem a může zahodit neuloženou práci.

## Rozsah

- Samostatný Wine v uživatelské knihovně a vlastní 64bitové prostředí Windows (prefix). Instalace v Boot Campu a ostatní prostředí Wine zůstávají oddělená.
- Původní [instalátor Genelec](https://www.genelec.com/smart-ip-manager) beze změn. Tento repozitář neobsahuje binární soubory Genelec, Apple ani Wine.
- Ověření začíná spuštěním aplikace. Následuje kontrola služby Bonjour, vyhledání zařízení a načtení stavu. Každý krok má vlastní výsledek.
- Do Gitu patří postupy, zdroje pomocných nástrojů a shrnutí měření. Logy, údaje o zařízeních, adresy v síti a soukromé soubory zůstávají lokální.

[Postup a kontrolní součty](docs/postup.md) · [Průběh ověření](docs/overeni.md)
