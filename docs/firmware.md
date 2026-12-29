# Firmware Genelec 44x0 pro dvojici 4430

## Posouzení z 29. 12. 2026

**Aktualizace má větší přínos pro kus s 1.3.6.** Při plánované odstávce dává smysl sjednotit oba na 1.5.2 v nativních Windows. Přes Wine aktualizaci zatím nedoporučujeme. Firmware jsme nestahovali, nespustili jsme přenos ani potvrzení a nezměnili jsme nastavení nebo napájení zařízení.

Smart IP Manager 1.0.43 v jedné relaci dvakrát zaznamenal stejnou nabídku pro oba reproduktory. V okně měly oba řádky stav **Update available** a zóna zobrazovala **Profile 0**. Obě služby Bonjour uváděly modelovou řadu 4430.

| Řádek v době ověření | Model | Běžící firmware podle zařízení | Nabídka Manageru |
| --- | --- | --- | --- |
| Horní | 4430 | `44x0-1.4.5-202412161040` | `44x0-1.5.2-202608130829` |
| Dolní | 4430 | `44x0-1.3.6-202302200900` | `44x0-1.5.2-202608130829` |

Pořadí řádků se může po vyhledání změnit. Před případným zásahem kus identifikovat podle **Info → Software**. Polohu vlevo nebo vpravo v místnosti jsme neověřovali. Verze se týkají řídicí části Smart IP. Firmware přijímače Dante se spravuje samostatně.

[Seznam verzí Genelec Cloud](https://glmcloud.genelec.com/GenelecCloud/Firmware/v1/fwversions.php?upgrade_id=10&versions_limit=16) pro tuto skupinu zařízení při kontrole odpovídal nabídce v logu. [Produktová stránka Manageru](https://www.genelec.com/smart-ip-manager) ještě uváděla 1.4.9 ze září 2025. Pro posouzení nabízené verze jsme použili [poznámky výrobce k přesnému sestavení 1.5.2 ze 13. 8. 2026](https://glmcloud.genelec.com/GenelecCloud/Firmware/v1/releasenote.php?bundle_name=44x0-1.5.2-202608130829). Z cloudu jsme četli jen textová metadata. Katalog obsahoval [jiné sestavení 1.4.5](https://glmcloud.genelec.com/GenelecCloud/Firmware/v1/releasenote.php?bundle_name=44x0-1.4.5-202411281053) než horní kus. Přesný rozdíl mezi těmito dvěma sestaveními výrobce v dostupných poznámkách nevysvětluje. Pro určení běžící verze má přednost odpověď zařízení.

### Jak jsme ověřili běžící verze

Adresy obou řádků jsme přiřadili k zařízením podle údajů v logu, místní tabulky sousedů a rozhraní USB Ethernetu. Ověřili jsme, že na řídicím portu neběží jiné spojení. [Příručka API na str. 9](https://applicationmarket.crestron.com/content/Help/Genelec/Smart_IP_API_Documentation.pdf#page=9) varuje před souběžnou komunikací z Manageru a API. Manager zůstal otevřený s dialogem Network. Jeho proces jsme na 0,336 s pozastavili a ověřili jeho pozastavení před každým dotazem. Tento způsob oddělení komunikace výrobce výslovně nepopisuje. Pro běžnou kontrolu doporučujeme přímo kartu Info, případně API po ukončení Manageru.

Každý kus odpověděl HTTP 200 na jediný požadavek `GET /public/v1/device/info`. Z [odpovědi podle příručky API na str. 13](https://applicationmarket.crestron.com/content/Help/Genelec/Smart_IP_API_Documentation.pdf#page=13) jsme použili `fwId`, `model` a `upgradeId`. Oba kusy uvedly stejnou skupinu aktualizací 10. Po obnovení běhu Manageru zůstalo aktivní spojení s Bonjour a log hlásil oba kusy Online bez dalšího přechodu do Offline.

### Rozhodnutí pro každý kus

- **Dolní řádek, 1.3.6.** Aktualizaci doporučujeme naplánovat. Od této verze Genelec upravil [přesnost ukládání filtrů, časování úsporného režimu a spojení keep-alive](https://glmcloud.genelec.com/GenelecCloud/Firmware/v1/releasenote.php?bundle_name=44x0-1.3.13-202311101136) a [DHCP při startu](https://glmcloud.genelec.com/GenelecCloud/Firmware/v1/releasenote.php?bundle_name=44x0-1.3.19-202403071454). [Verze 1.4.0 až 1.4.2](https://glmcloud.genelec.com/GenelecCloud/Firmware/v1/releasenote.php?bundle_name=44x0-1.4.2-202408150941) přidaly multicastové řízení a správu basů pro subwoofer, opravily navazování spojení TCP/IP a přidaly obnovu při určité chybě aktualizace. Na tuto novější obnovu se při prvním přechodu z 1.3.6 nelze spoléhat.
- **Horní řádek, 1.4.5.** Sjednocení verzí je rozumné při stejné údržbě. Pokud při startu se síťovým vstupem není slyšet lupnutí a ponechání poslední hlasitosti není potřeba, je přínos menší. Pro oba kusy je relevantní změna chování profilu 0.

V dostupném postupu jsme nenašli požadavek na meziverzi. Nabídka 1.5.2 sama o sobě neověřuje průběh přímého přechodu ze staršího firmwaru. Před případnou instalací použít nabídku aktuálního Manageru pro konkrétní kus a respektovat případné pokyny výrobce.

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
