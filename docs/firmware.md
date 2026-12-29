# Firmware Genelec 44x0 pro dvojici 4430

## Posouzení z 29. 12. 2026

**Aktualizaci přes Wine zatím nedoporučujeme.** U obou reproduktorů jsme ověřili nabídku aktualizace. Firmware jsme nestahovali, nespustili jsme přenos ani potvrzení a nezměnili jsme nastavení nebo napájení zařízení.

Smart IP Manager 1.0.43 v jedné relaci dvakrát zaznamenal stejnou nabídku pro oba reproduktory. V okně měly oba řádky stav **Update available** a zóna zobrazovala **Profile 0**. Obě služby Bonjour uváděly modelovou řadu 4430.

| Údaj | Výsledek |
| --- | --- |
| Cílová verze pro oba kusy | `44x0-1.5.2-202608130829` ze 13. 8. 2026 |
| Instalovaná verze | V logu nabídky ani v oznámení Bonjour není uvedena. Ověřit samostatně pro každý kus na kartě **Info → Software**. |
| Firmware přijímače Dante | Genelec pro něj popisuje samostatný postup v Dante Controlleru. |

[Seznam verzí Genelec Cloud](https://glmcloud.genelec.com/GenelecCloud/Firmware/v1/fwversions.php?upgrade_id=10&versions_limit=1) pro tuto skupinu zařízení při kontrole odpovídal logu. [Produktová stránka Manageru](https://www.genelec.com/smart-ip-manager) ještě uváděla 1.4.9 ze září 2025. Pro posouzení nabízené verze jsme použili [poznámky výrobce k přesnému sestavení 1.5.2](https://glmcloud.genelec.com/GenelecCloud/Firmware/v1/releasenote.php?bundle_name=44x0-1.5.2-202608130829). Oba dotazy do cloudu načetly jen textová metadata. Seznam nejnovějších verzí se časem mění.

## Co může aktualizace změnit

| Verze | Změny důležité pro řadu 44x0 podle Genelecu |
| --- | --- |
| 1.5.2 | Po restartu se obnoví naposledy používaná hlasitost také u profilu 0. Před restartem je proto důležité zkontrolovat úroveň poslechu. |
| 1.5.0 | Přibyla podpora nového typu externí paměti QSPI flash a její automatické rozpoznání při startu. Přínos závisí na osazeném hardwaru. |
| 1.4.9 | Upravený start může podle výrobce odstranit problém z 1.4.8, kdy se v některých instalacích mohl po spuštění ozvat hlasitý bílý šum. |
| 1.4.8 | Oprava občasného lupnutí při startu s aktivním síťovým vstupem AoIP. |
| 1.4.7 | Oprava připojení ke skupině multicast při statické IP adrese. |
| 1.4.6 | Časový limit spojení keep-alive se zkrátil na minutu. |
| 1.4.2 a 1.4.1 | Starší úpravy obnovy při určité chybě aktualizace a spolehlivosti navazování spojení TCP/IP. |

Starší položky mají význam podle výchozí verze konkrétního kusu. Výrobce u 1.5.2 neuvádí bezpečnostní opravu ani změnu vyhledávání zařízení. [Krátké Offline při ruční obnově seznamu](stabilita.md#ruční-obnova-ve-stejné-relaci) jsme pozorovali v Manageru. Nelze slíbit, že aktualizace toto chování změní.

## Proč dát přednost nativním Windows

Genelec pro Smart IP Manager [uvádí Windows 10 a 11](https://support.genelec.com/hc/en-us/articles/360013237019-How-can-I-control-the-system). Pro aktualizaci přes Wine jsme nedohledali ověření výrobcem. Na tomto Macu funguje vyhledání, čtení stavu a kontrola dostupnosti nové verze. [Měření spojení](stabilita.md) nepokrývalo přenos firmwaru, opětovné nalezení restartovaného reproduktoru ani potvrzení. [Lokální úprava vykreslování](zobrazeni.md) řeší překreslení okna.

[Postup Genelecu pro řadu 4400](https://support.genelec.com/hc/en-us/articles/9465351235346-How-do-I-update-the-firmware-on-the-4400-series-using-Smart-IP-Manager) popisuje automatický restart po přenosu a krátkou nedostupnost zařízení. Oranžová ikona po návratu znamená, že nová verze čeká na potvrzení. Bez potvrzení se při dalším restartu vrátí předchozí firmware. Tato pojistka se týká již spuštěné nové verze. Výrobce zde nezaručuje obnovu při přerušení zápisu nebo ztrátě napájení.

## Doporučení pro případný pozdější zásah

1. Naplánovat odstávku zvuku. V aktuálním Manageru na nativních Windows zaznamenat původní verze a nastavení obou kusů, včetně profilu, úrovně, vstupů a směrování zvuku. Zkontrolovat, že nabídka verze je stále stejná.
2. Zajistit spolehlivý Ethernet, nepřerušované napájení PoE a napájení počítače bez uspání. Před restartem ztlumit zdroj zvuku a zkontrolovat poslední nastavenou hlasitost.
3. Řešit vždy jeden reproduktor. Během přenosu neukončovat aplikaci, neobnovovat seznam a neodpojovat kabel. Po návratu ověřit verzi, stav, profil, úroveň a funkci zvuku při nízké hlasitosti. Teprve po úspěšné kontrole potvrdit novou verzi a poté řešit druhý kus.
4. Při chybě druhý kus ponechat beze změny. Při nejasném stavu zápisu nevynucovat restart. Zaznamenat stav a řešit ho s podporou Genelec.

[Manuál Smart IP Manager 6/2026, oddíly 5.5.3.4 a 5.5.3.5](https://assets.ctfassets.net/4zjnzn055a4v/HudzI5IcGBkjZI1jW3EnY/28e3c8e2f9db538280770bbb5f52aee5/Smart_IP_Manager_Operating_Manual_6-2026.pdf#page=35) popisuje potvrzení, údaje na kartě Info a samostatnou správu firmwaru přijímače Dante.
