# Firmware Genelec 44x0 pro dvojici 4430

## Výsledek aktualizace přes Wine dne 29. 12. 2026

**Oba Genelecy 4430 mají potvrzený firmware `44x0-1.5.2-202608130829`, sestavení `be2ab9`.** Použili jsme Smart IP Manager 1.0.43 na macOS 15.7.9 s Wine 11.0 a spouštěčem 1.2. Přenos i potvrzení provedl Manager. Přes veřejné API jsme pouze četli stav.

| Pořadí | Původní verze | Začátek přenosu | Přenos dokončen, Offline | Online a výzva Confirm | Do návratu Online od konce přenosu |
| --- | --- | --- | --- | --- | --- |
| První kus | 1.3.6 | 13:04:48 | 13:04:51 | 13:05:29 | 38 s |
| Druhý kus | 1.4.5 | 13:11:57 | 13:12:00 | 13:12:42 | 42 s |

Časy vycházejí z lokálního logu Manageru s přesností na sekundy. Doba změny stavu v aplikaci neurčuje přesnou délku výpadku zvuku. Každý přenos proběhl jednou. Druhý kus jsme aktualizovali po samostatném pokynu a ověření výsledku prvního. Během každé aktualizace zůstal druhý reproduktor v logu Online.

### Postup a ověření

1. Na kartě **Info** jsme před přenosem zkontrolovali model, verzi, identitu zařízení a plné napájení PoE. Pomocný nástroj ve Wine ovládal pouze okno Manageru. Před stiskem **Update** a **Confirm** vždy ověřil aktuální výběr proti právě zkontrolovanému obrazu karty a identitě v síti.
2. Po automatickém restartu každého kusu jsme ověřili identitu, verzi 1.5.2 a stav Active. Pak jsme v Manageru stiskli **Confirm** a ověřili zmizení výzvy. V novém běhu po první aktualizaci byla nabídka už jen pro druhý kus.
3. Po druhém potvrzení jsme zavřeli Manager. Oba reproduktory odpověděly HTTP 200 na čtení `device/info`, `device/pwr` i `events` přes veřejné API. Oba uvedly shodné fwId a build, stav ACTIVE a plné napájení. Odpovědi neobsahovaly pole `confirmFwUpdate`. Samotná absence tohoto pole by k ověření nestačila.
4. V nové relaci byly oba kusy ve 13:13:46 Online. Ve 13:13:54 log pro každý zvlášť uváděl **Firmware is up to date.** V okně nebyla žádná další výzva k aktualizaci ani potvrzení.

### Přechodné chyby a hranice testu

Při návratu prvního kusu Manager třikrát nezískal odpověď na čtení informací o zařízení. Poslední pokus ve 13:05:28 zaznamenal jako Error. O sekundu později zaznamenal Online a jedno varování při čtení událostí. Po potvrzení zůstal v okně stav Error, přestože zařízení odpovídalo na dotazy včetně provozních údajů. Po novém spuštění samotného Manageru hlášení zmizelo. Příčina chyby čtení událostí zůstává neprokázaná. Firmware jsme kvůli hlášení znovu nenahrávali.

Při přenosu na druhý kus přišlo pět upozornění na využití CPU 97 až 99 %. Při závěrečné kontrole přes API hlásily oba kusy 65 %. V nové relaci se chyby spojení ani tato varování neopakovaly.

Další restart reproduktorů po potvrzení jsme nevyvolali. Netestovali jsme zvuk, Dante streamy ani provoz po odpojení PoE. Firmware přijímačů Dante jsme neměnili. Snímky, logy, identifikátory a jednorázové nástroje k ovládání okna zůstaly mimo Git.

## Výchozí stav a posouzení před aktualizací

Následující posouzení zachycuje stav před oběma přenosy. Při zkoušce nativní cesty jsme stáhli balíček pouze na Mac. Přímý zápis přes API neproběhl.

Smart IP Manager 1.0.43 v jedné relaci dvakrát zaznamenal stejnou nabídku pro oba reproduktory. V okně měly oba řádky stav **Update available** a zóna zobrazovala **Profile 0**. Obě služby Bonjour uváděly modelovou řadu 4430.

| Řádek v době ověření | Model | Běžící firmware podle zařízení | Nabídka Manageru |
| --- | --- | --- | --- |
| Horní | 4430 | `44x0-1.4.5-202412161040` | `44x0-1.5.2-202608130829` |
| Dolní | 4430 | `44x0-1.3.6-202302200900` | `44x0-1.5.2-202608130829` |

Pořadí řádků se může po vyhledání změnit. Před případným zásahem kus identifikovat podle **Info → Software**. Polohu vlevo nebo vpravo v místnosti jsme neověřovali. Verze se týkají řídicí části Smart IP. Firmware přijímače Dante se spravuje samostatně.

[Seznam verzí Genelec Cloud](https://glmcloud.genelec.com/GenelecCloud/Firmware/v1/fwversions.php?upgrade_id=10&versions_limit=16) pro tuto skupinu zařízení při kontrole odpovídal nabídce v logu. [Produktová stránka Manageru](https://www.genelec.com/smart-ip-manager) ještě uváděla 1.4.9 ze září 2025. Pro posouzení nabízené verze jsme použili [poznámky výrobce k přesnému sestavení 1.5.2 ze 13. 8. 2026](https://glmcloud.genelec.com/GenelecCloud/Firmware/v1/releasenote.php?bundle_name=44x0-1.5.2-202608130829). Při prvním porovnání jsme četli jen textová metadata. Katalog obsahoval [jiné sestavení 1.4.5](https://glmcloud.genelec.com/GenelecCloud/Firmware/v1/releasenote.php?bundle_name=44x0-1.4.5-202411281053) než horní kus. Přesný rozdíl mezi těmito dvěma sestaveními výrobce v dostupných poznámkách nevysvětluje. Pro určení běžící verze má přednost odpověď zařízení.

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

## Přímá aktualizace z macOS přes API

**Zápis neproběhl.** Z macOS lze zjistit běžící verzi, načíst nabídku Genelec Cloud a stáhnout odpovídající balíček. Pro instalaci a následné potvrzení jsme nenašli ověřený postup bez Smart IP Manageru. Při této kontrole nebyl na zařízení odeslán žádný zkušební zápis.

### Kontrola balíčku na Macu

Nativní klient macOS stáhl přes HTTPS z Genelec Cloud soubor označený serverem jako `44x0-1.5.2-202608130829.bun`. Odpověď HTTP 200 obsahovala 406 396 bajtů, přesně podle Content-Length. Obě přečtené položky v hlavičce souhlasily s nabídkou i se skupinou zařízení.

| Údaj | Ověřená hodnota |
| --- | --- |
| fwId | `44x0-1.5.2-202608130829` |
| upgradeId | `10` u balíčku i obou reproduktorů |
| build | `be2ab9` |
| Lokálně vypočtený SHA-256 | `f876de50edec5393fc09e3e5297448fa5eb83680c858912dde7c0d0ac9d3566a` |

Otisk identifikuje staženou kopii. Neproběhlo nezávislé ověření podpisu výrobcem. Balíček zůstává mimo repozitář.

### Rozsah veřejného rozhraní

- [Genelec Smart IP API](https://www.genelec.com/smart-ip-api) je určené k ovládání a dohledu. [Veřejně dostupná příručka v1 rev. 0.8.4, strana 4](https://applicationmarket.crestron.com/content/Help/Genelec/Smart_IP_API_Documentation.pdf#page=4) uvádí platnost od firmwaru 1.3.25. Starší kus s 1.3.6 je mimo tento rozsah, i když na čtení verze odpověděl.
- [Strana 13](https://applicationmarket.crestron.com/content/Help/Genelec/Smart_IP_API_Documentation.pdf#page=13) popisuje `confirmFwUpdate` jako údaj v odpovědi na čtení stavu. Ve specifikaci chybí postup přenosu balíčku i příkaz pro jeho trvalé potvrzení. Ve [veřejném modulu pro Crestron](https://github.com/Specialelektronik/Genelec) jsme našli čtení informací o firmwaru. Ověřenou implementaci celého přenosu jsme nedohledali.
- V instalovaném Manageru 1.0.43 jsou textové odkazy na přenos firmwaru. Samy neověřují formát přenosu, podmínky úspěchu a způsob potvrzení pro obě výchozí verze. [Postup výrobce](https://support.genelec.com/hc/en-us/articles/9465351235346-How-do-I-update-the-firmware-on-the-4400-series-using-Smart-IP-Manager) vyžaduje kontrolu po automatickém restartu a potvrzení v Manageru. Bez potvrzení se při dalším restartu obnoví předchozí verze.

Pro přímou instalaci by bylo potřeba získat od Genelecu specifikaci přenosu a potvrzení pro 4430, ověřit možnost přechodu z obou verzí na 1.5.2 a zjistit postup při přerušení zápisu. Aktualizace přijímače Dante tento postup nenahradí.

## Proč dát přednost nativním Windows

Genelec pro Smart IP Manager [uvádí Windows 10 a 11](https://support.genelec.com/hc/en-us/articles/360013237019-How-can-I-control-the-system). Pro aktualizaci přes Wine jsme nedohledali ověření výrobcem. Na tomto Macu funguje vyhledání, čtení stavu a kontrola dostupnosti nové verze. [Měření spojení](stabilita.md) nepokrývalo přenos firmwaru, opětovné nalezení restartovaného reproduktoru ani potvrzení. [Lokální úprava vykreslování](zobrazeni.md) řeší překreslení okna.

[Postup Genelecu pro řadu 4400](https://support.genelec.com/hc/en-us/articles/9465351235346-How-do-I-update-the-firmware-on-the-4400-series-using-Smart-IP-Manager) popisuje automatický restart po přenosu a krátkou nedostupnost zařízení. Oranžová ikona po návratu znamená, že nová verze čeká na potvrzení. Bez potvrzení se při dalším restartu vrátí předchozí firmware. Tato pojistka se týká již spuštěné nové verze. Výrobce zde nezaručuje obnovu při přerušení zápisu nebo ztrátě napájení.

## Lze ve Wine nahrát firmware a odložit restart?

**Původní požadavek bez restartu jsme ve 13:00 odložili. K přenosům došlo až po povolení restartu.** Podle [manuálu Genelec, oddíl 5.5.3.4, kroky 2 až 4](https://assets.ctfassets.net/4zjnzn055a4v/HudzI5IcGBkjZI1jW3EnY/28e3c8e2f9db538280770bbb5f52aee5/Smart_IP_Manager_Operating_Manual_6-2026.pdf#page=35) po dokončení přenosu následuje automatický restart reproduktoru. Pro Smart IP Manager 1.0.43 jsme nedohledali volbu pro odložení tohoto restartu.

Tlačítko **Confirm** se používá až po návratu zařízení do sítě. Jeho vynecháním se první restart neodloží. Při kontrole ve 13:00 Manager evidoval dva reproduktory Online a dvě nabídky 1.5.2. Log aktuální relace neobsahoval zahájení přenosu. Soubor připravený na Macu zůstal mimo reproduktory.

## Doporučení pro případný pozdější zásah

1. Naplánovat odstávku zvuku. V aktuálním Manageru na nativních Windows zaznamenat původní verze a nastavení obou kusů, včetně profilu, úrovně, vstupů a směrování zvuku. Zkontrolovat, že nabídka verze je stále stejná.
2. Zajistit spolehlivý Ethernet, nepřerušované napájení PoE a napájení počítače bez uspání. Před restartem ztlumit zdroj zvuku a zkontrolovat poslední nastavenou hlasitost.
3. Řešit vždy jeden reproduktor. Během přenosu neukončovat aplikaci, neobnovovat seznam a neodpojovat kabel. Po návratu ověřit verzi, stav, profil, úroveň a funkci zvuku při nízké hlasitosti. Teprve po úspěšné kontrole potvrdit novou verzi a poté řešit druhý kus.
4. Při chybě druhý kus ponechat beze změny. Při nejasném stavu zápisu nevynucovat restart. Zaznamenat stav a řešit ho s podporou Genelec.

[Manuál Smart IP Manager 6/2026, oddíly 5.5.3.4 a 5.5.3.5](https://assets.ctfassets.net/4zjnzn055a4v/HudzI5IcGBkjZI1jW3EnY/28e3c8e2f9db538280770bbb5f52aee5/Smart_IP_Manager_Operating_Manual_6-2026.pdf#page=35) popisuje potvrzení, údaje na kartě Info a samostatnou správu firmwaru přijímače Dante.
