# Stav spojení a zobrazení zařízení

## 29. 12. 2026 – reprodukce na verzi 1.0.43

Ověřujeme tři oddělené jevy. První je dostupnost reproduktoru po Ethernetu a jeho inzerce v Bonjour. Druhý je stav v klientovi Genelec. Třetí je viditelný seznam v okně. Úspěch v jedné vrstvě neověřuje ostatní.

### Dosavadní záznamy

| Čas na Macu | Pozorování |
| --- | --- |
| 11:23:15–16 | Oba reproduktory prošly Offline → Initializing → Online. Ve stejné relaci bylo deset hlášení o neznámém zařízení v monitoru událostí. Souběžné měření sítě nebylo k dispozici. |
| 11:48:52 | V další relaci obě zařízení Online. |
| 11:49:26–27 | Před opakovanou inicializací je v logu dvakrát zastavení a opětovné spuštění vyhledávání Bonjour. Obě zařízení znovu Online během jedné sekundy. Samotné řádky Bonjour nemají časovou značku. |
| 11:51:38–43 | Nový běh přes macOS spouštěč 1.1. Dvě odlišná zařízení Online pět sekund od začátku logu. |

### Rozhraní a okno

Nativní Bonjour zveřejnil dvě služby `_smart_ip._tcp` na rozhraní 20, obě na portu 9000. Kontrola přes `wine ipconfig /all` i `wine wmic nicconfig get IPAddress,IPEnabled` v témže prefixu ukázala IPv4 adresy USB Ethernetu i Wi-Fi. Konfigurace aplikace obsahuje interval dotazů mDNS 60 s. V souboru AppConfig.txt není uložen ručně zvolený síťový adaptér.

Příručka [Smart IP Manager, str. 18–20](https://assets.ctfassets.net/4zjnzn055a4v/HudzI5IcGBkjZI1jW3EnY/28e3c8e2f9db538280770bbb5f52aee5/Smart_IP_Manager_Operating_Manual_6-2026.pdf#page=18) zmiňuje ruční volbu. [Poznámky k verzi 1.0.39](https://www.genelec.com/-/news/genelec-smart-ip-manager-software-updated-to-version-1.0.39) popisují automatické vyhledávání na všech zjištěných rozhraních.

Přímá vizuální kontrola po několika minutách běhu potvrdila, že v horní části okna zůstalo „Uninitialized…“ a strom obsahoval jen „root“. Stav „Online“ v logu tedy v tomto běhu neznamenal funkční zobrazení. Aktivace okna stav nevyřešila. Snímky zůstávají na Macu.

### Settings → Audio network v 1.0.43

Ověřeno 29. 12. 2026 po opravě zobrazení ve spouštěči 1.2. Uživatel otevřel **Settings → Audio network**. V okně **Network** jsme vizuálně ověřili tři řádky **System user**, **System password**, **Monitoring port** a tlačítko **Continue**. Pole **Network interface** v tomto dialogu vůbec není. Žádný prázdný rozevírací seznam ani nedokončený řádek jsme neviděli. Monitorovací port je nastavení příjmu událostí. Nepoužívá se k volbě adaptéru.

[Genelec k verzi 1.0.39](https://www.genelec.com/-/news/genelec-smart-ip-manager-software-updated-to-version-1.0.39) popisuje automatické procházení všech detekovaných rozhraní bez nutnosti ručního výběru. Výrobce výslovně nepopisuje odstranění pole. [Manuál 6/2026, oddíl 5.2, strana 20](https://assets.ctfassets.net/4zjnzn055a4v/HudzI5IcGBkjZI1jW3EnY/28e3c8e2f9db538280770bbb5f52aee5/Smart_IP_Manager_Operating_Manual_6-2026.pdf#page=20) popisuje i výběr Network interface a v tomto detailu neodpovídá pozorované verzi 1.0.43.

Po otevření dialogu byl aktivní USB Ethernet i Wi-Fi. Nativní Bonjour znovu našel stejné dva reproduktory na en20. Příkaz route -n get vrátil pro obě adresy správy také en20. Manager měl živé spojení s Bonjour a poslední stav obou zařízení byl Online. Konfigurace AppConfig.txt byla po bajtech shodná s kopií pořízenou před opravou vykreslování. Screenshot a konfigurační soubor zůstávají mimo Git.

**Vyhodnocení.** Pozorované rozložení odpovídá automatickému vyhledávání a neukazuje na závadu Wine. Ruční přepínač v tomto dialogu pro nalezení reproduktorů potřeba není. Neproběhlo srovnání stejné verze pod nativními Windows. Nebylo třeba měnit aplikaci, nastavení přihlášení, port, směrování ani reproduktory.

### Opakovatelná diagnostika

1. Na Macu zjistit dvě aktuální adresy správy ze služeb `dns-sd -B _smart_ip._tcp local.`, `dns-sd -L` a `dns-sd -G v4`. Ověřit shodné síťové rozhraní. Nepoužívat adresu Dante.
2. Spustit Manager. V adresáři repozitáře spustit příkaz níže s ověřeným rozhraním a dvěma adresami v lokálních proměnných. Výstup uložit mimo repozitář.
3. Porovnat události `browse-stop`, `browse-start`, `state` a oznámení nativního Bonjour s odpověďmi na ICMP. Časy zapisuje měřicí skript při čtení, přesnost závisí na plánování a ukládání do logu. Čísla zařízení v logu a písmena v testu ICMP jsou nezávislé řady.

```bash
umask 077
python3 -B scripts/watch.py "$NIC" "$IP_A" "$IP_B" --seconds 360 > "$TMPDIR/smartip-monitor.jsonl"
```

Skript používá pouze určené dvě adresy v přímo připojené síti. Každou sekundu odesílá ICMP s příslušnou zdrojovou adresou, sleduje oznámení Bonjour na zvoleném rozhraní a čte přírůstky logu. Test ověřuje dostupnost v okamžicích měření. Kratší přerušení mezi vzorky ani chyby samotné služby HTTP nelze tímto testem vyloučit.

Souhrn lze získat příkazem `python3 -B scripts/report.py "$TMPDIR/smartip-monitor.jsonl"`. Skript kontroluje i ukončení obou měřicích procesů a odděluje první Offline nové relace od Offline po předchozím stavu Online.

## Kontrola po opravě zobrazení

[Změna vykreslování](zobrazeni.md) zajistila viditelný seznam při zkušebním běhu i při opakovaném spuštění přímo z nainstalovaného balíčku v uživatelských Aplikacích. U obou zařízení bylo na začátku vidět Online. Později se ve stejném sloupci zobrazilo Update available. Ruční volba rozhraní pro tento výsledek nebyla nutná. Zpřístupnění pro automatický výběr položek menu nebylo v použitém procesu dostupné, proto ruční rozbalovací nabídku nehodnotíme jako ověřenou.

### Kontrolní restart a přechod do Offline

Při záměrné výměně testovací instance za spouštěč 1.2 jsme nezávislé měření nepřerušovali. Požadavek na běžné zavření přes taskkill bez /F nezavřel okno, proto jsme po kontrole, že nebyl otevřen projekt ani dialog, ukončili testovací proces signálem TERM. Pro běžnou práci preferovat File → Exit.

- Ve 12:07:50,96 začal nový log a vyhledávání Bonjour v Manageru.
- Mezi 12:07:51,16 a 12:07:53,68 bylo 17 hlášení neznámého reproduktoru v monitoru událostí. V tomto pokusu všechna nastala před dokončením vyhledání obou reproduktorů.
- Ve 12:07:53,99 jsme pro obě zařízení pozorovali první Offline a Initializing. Ve 12:07:54,09 jsme z logu přečetli oba stavy Online. Rozdíl přibližně 100 ms odpovídá jednomu vzorkovacímu intervalu čtečky logu, nejde o přesnou délku přechodu.
- Nativní Bonjour během toho neodebral službu a oba reproduktory odpovídaly na ICMP. Ve 12:07:39,59 byly dvě vyšší odezvy okolo 79 ms v době mezi aplikacemi. Tato špička nepřipadala na čas inicializace.

Tím jsme potvrdili, že při obnově seznamu po startu se v logu může objevit Offline, přestože zařízení je dostupné. Úvodní přechod při startu a skutečný přechod z předchozího Online v téže relaci se sledují zvlášť. U historické události z 11:49 jsou dva restarty vyhledávání silnou indicií. Pro záznam z 11:23 chybí časově sladěný síťový záznam. Zpětně nelze prokázat vytažení kabelu, restart zařízení ani konkrétní uživatelský úkon.

## Dostupnost obou zařízení

Časy jsou místní časy spuštění jednotlivých měření. Část měření probíhala současně. Časy trvání ani počty paketů proto nesčítáme jako jediný nepřetržitý běh. Označení A a B nahrazuje síťové identifikátory.

| Začátek | Doba | A, B – odpovědi | A, B – průměr RTT (ms) | A, B – maximum (ms) | Pozorování |
| --- | --- | --- | --- | --- | --- |
| 11:51:23 | 6 min | 360/360, 360/360 | 0,530 / 0,630 | 18,814 / 44,682 | 0 % ztrát, žádné odebrání služby Bonjour. V okně přetrvávalo Uninitialized. |
| 11:54:51 | 4 min | 240/240, 240/240 | 0,435 / 0,404 | 0,703 / 0,762 | Přechod do testovacího běhu bez Direct2D, žádná mezera v odpovědích. |
| 12:04:14 | 5 min | 298, 298 | 0,732 / 0,700 | 78,971 / 79,035 | Záměrný restart na verzi 1.2. V obou řadách čísla 0 až 297 bez mezery, žádné odebrání služby. |
| 12:08:26 | 3 min | 179, 179 | 0,496 / 0,477 | 0,934 / 0,973 | Spouštěč 1.2 bez restartu. Obě zařízení stále Online, žádné odebrání služby Bonjour. |
| 12:09:49 | 90 s | 90/90, 90/90 | 0,535 / 0,464 | 1,062 / 0,950 | Samostatná kontrola dokončení obou měřicích procesů. Bez ztrát a bez Offline. |

U pětiminutového a tříminutového měření první verze skriptu skončila podle hodin před doběhnutím obou příkazů ping. V naměřeném rozsahu nejsou mezery v pořadových číslech. Bez souhrnu odeslaných paketů nepřisuzujeme neodebraným posledním vzorkům ani ztrátu, ani úspěch. Upravený watch.py vyčká s omezenou rezervou na dokončení. Výsledek 90/90 na každé straně byl ověřen s touto verzí.

## Ruční obnova ve stejné relaci

Uživatel v otevřeném Manageru verze 1.0.43 spustil **File → Query/refresh devices** a potvrdil, že po této akci vidí oba reproduktory. Jde o relaci spouštěče 1.2 zahájenou ve 12:07:50. V celém souboru je jeden start aplikace. Bezprostředně po obnovení byla zaznamenána následující posloupnost.

| Pozorování | Reproduktor A | Reproduktor B |
| --- | --- | --- |
| Stav před obnovou | Online | Online |
| Speaker not found in event monitor během obnovy | 7 hlášení | 7 hlášení |
| 12:11:53 | Offline → Initializing → Online | Offline → Initializing → Online |
| Stav po obnově | Online | Online |

Ověřeno podle identifikátorů obou zařízení a adres v lokálním logu. Čtrnáct hlášení patřilo výhradně této dvojici. Všechny změny stavu při ruční obnově mají stejnou sekundovou značku. Ve stejné relaci se neobjevila chyba Could not connect ani nový start procesu. Při tomto kliknutí nebylo v logu zastavení a nové spuštění prohlížeče Bonjour, zatímco v relaci z 11:49 tyto řádky byly. Není tedy nutné, aby se při každé obnově restartoval i samotný Bonjour.

**Omezení.** Nezávislé měření skončilo ve 12:11:26, přibližně 27 sekund před zaznamenanou ruční obnovou. Při této konkrétní akci není k dispozici souběžný ping ani nativní odběr Bonjour. Při předchozím řízeném restartu souběžné měření běželo. V tříminutovém úseku bez ručního zásahu nedošlo k žádnému přechodu z Online do Offline.

**Závěr.** Ruční obnova ve stejné relaci reprodukovala krátké Offline u obou zařízení. Posloupnost odpovídá tomu, že klient znovu sestavuje seznam a inicializuje jeho položky. To je pravděpodobným vysvětlením i pro 11:23:15, kdy se objevila stejná hlášení monitoru událostí a oba reproduktory se společně vrátily do Online. Přesná příčina události z 11:23 není doložena. Samotné krátké Offline při obnově není důkazem přerušení síťové linky či zvuku. Toto měření neověřuje dlouhodobý provoz, kvalitu zvuku, stabilitu streamů Dante ani PTP.
