# Feed Your Kaiju

**P-D03.1 · Voltide en Breakwater** is speelbaar in de bestaande Studio-place. Broed het ei uit op turquoise. Loop over planten, lever ze in op groen, haal voeding op bij geel en voer op turquoise. E doet één stuk en F een stapel.

Vanaf Adult (480 XP) opent **V** de gebiedskeuze. Gebruik WASD, rechtermuisknop en 1/2/3. Loop naar buit, blijf na herstel stilstaan en druk V voor extractie. Schade of lopen onderbreekt je vertrek. Bij verlies blijft de verzamelde basisbuit behouden. Op blauw koopt **Q** de volgende veldtrap en **R** de volgende pers. E en F verbeteren snelheid en opslag. Gebruik gevechtsmaterialen uitsluitend op blauw.

Bij CAT II (715 kracht) opent Breakwater. Sloop de cyaan generatoren om de beschermde gebouwen aan te vallen. De paarse Relay beschermt vijanden in de buurt. Verwerk Thermal met pers III. Na de maximale grootte blijven levels en gevechtskracht toenemen.

[Progressie en economie](design/P-D03.1/PROGRESSION-ECONOMY.md) · [Testverslag](design/P-D03.1/TEST-REPORT.md) · [Vorige versie](design/P-D02.2/TEST-REPORT.md)

De server gebruikt aparte DataStores voor Studio en live. Studio heeft API-toegang nodig. Een mislukte laadactie blokkeert de sessie om eerder opgeslagen voortgang te beschermen. De Rojo-build bevat geen wereldmodellen of profielen.

De [backlog](BACKLOG.md) volgt de spelcyclus van Kaiju Research Island naar Coastal City en terug.

## Lokaal ontwikkelen

Gebruik Rojo 7.8.0 voor de CLI en de Studio-plugin. Start de server vanuit deze projectmap.

```sh
rojo serve
```

Open de place **Feed Your Kaiju** (ID `87330118156307`) en klik in de Rojo-plugin op **Connect** met adres `localhost` en poort `34872`. Rojo accepteert voor dit project alleen deze place.

| Map | Locatie in Studio |
| --- | --- |
| `src/server` | `ServerScriptService.FeedYourKaijuServer` |
| `src/client` | `ReplicatedStorage.FeedYourKaijuClient` |
| `src/shared` | `ReplicatedStorage.FeedYourKaijuShared` |

Wijzig de scripts in deze projectmap. Bewerk de wereld en de assets in Roblox Studio. Controleer met **Play** of Output zowel `[Feed Your Kaiju] Server gestart` als `[Feed Your Kaiju] Client gestart` toont.

Een lokale build van de Rojo-structuur maak je met `rojo build -o /tmp/feed-your-kaiju.rbxl`. Die bevat de hierboven beschreven mappen en scripts. De wereld en assets komen uit de Studio-place.
