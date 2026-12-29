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

### Opakovatelná diagnostika

1. Na Macu zjistit dvě aktuální adresy správy ze služeb `dns-sd -B _smart_ip._tcp local.`, `dns-sd -L` a `dns-sd -G v4`. Ověřit shodné síťové rozhraní. Nepoužívat adresu Dante.
2. Spustit Manager. V adresáři repozitáře spustit příkaz níže s ověřeným rozhraním a dvěma adresami v lokálních proměnných. Výstup uložit mimo repozitář.
3. Porovnat události `browse-stop`, `browse-start`, `state` a oznámení nativního Bonjour s odpověďmi na ICMP. Časy zapisuje měřicí skript při čtení, přesnost závisí na plánování a ukládání do logu. Čísla zařízení v logu a písmena v testu ICMP jsou nezávislé řady.

```bash
umask 077
python3 -B scripts/watch.py "$NIC" "$IP_A" "$IP_B" --seconds 360 > "$TMPDIR/smartip-monitor.jsonl"
```

Skript používá pouze určené dvě adresy v přímo připojené síti. Každou sekundu odesílá ICMP s příslušnou zdrojovou adresou, sleduje oznámení Bonjour na zvoleném rozhraní a čte přírůstky logu. Test ověřuje dostupnost v okamžicích měření. Kratší přerušení mezi vzorky ani chyby samotné služby HTTP nelze tímto testem vyloučit.
