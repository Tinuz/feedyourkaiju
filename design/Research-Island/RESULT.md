# Research Island in beweging · Resultaat

Uitwerking van [RESEARCH_ISLAND.md](RESEARCH_ISLAND.md) met [Research-Island-Concept.png](Research-Island-Concept.png) als maatstaf voor compositie en licht. Getest op 22 december 2026 in Roblox Studio op een Windows-desktop. De place is opgeslagen als versie 17 en niet gepubliceerd.

> **Bijgewerkt op 25 december 2026.** Het eiland heeft nu het goedgekeurde uiterlijk, zie hieronder. Beelden en prestaties verderop in dit verslag zijn van de versie daarvoor. Indeling, ankers en beweging zijn gelijk gebleven.

## Het goedgekeurde uiterlijk

![Zes standpunten. Boven het goedgekeurde beeld, eronder het spel met een basis die nog leeg is](shots/look-pairs.jpg)

Met een volledig uitgebouwde basis ziet het er in het spel zo uit:

![De volle basis in het spel](shots/look-grown.jpg)

De aankleding komt van de tweede ontwikkelaar (proefversie PV01) en is goedgekeurd door de eigenaar: rotsen met basaltzuilen, een grotere vulkaan met lava, dichte planten, palmen, watervallen, helder water en warm namiddaglicht. In PV01 maakte een script die vormen bij elke start. Dat mag in de game niet, dus staan dezelfde 83 vormen nu als gewone meshes in één upload.

| Onderdeel | Uitwerking |
| --- | --- |
| Modellen | `ReplicatedStorage.IslandArt`, uit asset `79678919446180` |
| Wat waar staat | `src/shared/IslandShapes.json`, geplaatst door `src/client/Island/Dress.luau` op alle vier de eilanden |
| Licht | `tools/island-art/light.luau`: 15.18 uur, helderheid 2,58, breedtegraad 49 |
| Onderzoekers | Twee Synty-figuren uit de kit, een met scanner en een met tablet, met de bewegingen die er al waren |
| Zwakke toestellen | Minder losse planten: 610 onderdelen in plaats van 1.318 |
| Alleen beeld | Alles staat op de client en botst nergens mee. Routes en knoppen zijn gelijk gebleven |

Vergeleken met het goedgekeurde beeld: 20 van de 23 camerastandpunten, zonder zichtbaar verschil van belang. Beeldsnelheid met een volle basis: 60 beelden per seconde, traagste beeld 19 milliseconden, op de pc en in de telefoonsimulatie.

![De onderzoekers](shots/look-people.jpg)

Opnieuw maken: `build.py` in Blender, uploaden, het nummer in `install.py` zetten en `install.py` draaien met de place open.

## Kort

| Punt uit de opdracht | Uitkomst |
| --- | --- |
| Overzicht, spawn, processor en rechterkade met HUD | Gedaan, met ei, Adult en maximaal gegroeide Voltide |
| 20 seconden stilstaande spelcamera | Geslaagd, [opname](shots/habitat-20s.mp4) van 22,4 seconden |
| 360 graden op de steiger, ook op de kleinste schermmaat | Geslaagd |
| Oogsten, produceren, voeren, aanvallen, terugkeren | Geslaagd met een bot vanaf een lege opslag |
| Drie keer vertrekken en terugkeren | Geslaagd, geen dubbele geluiden of oplopend geheugen |
| Volle en lege machine | Geslaagd |
| Krater vrij van HUD en aanvalsknop | Geslaagd op desktop, tablet en telefoon. De knop is daarvoor smaller op telefoons. |
| 30 fps op een mobiel testtoestel | **Niet uitgevoerd**, er was geen echt toestel |

XP, kosten, drops, ontgrendelingen, Kaiju-afmetingen en camera-afstand zijn niet veranderd.

## Beelden

| Standpunt | Voor | Na |
| --- | --- | --- |
| Vanaf zee | [voor](shots/before-sea.jpg) | [ei](shots/after-sea-egg.jpg) · [Adult](shots/after-sea-adult.jpg) · [maximaal](shots/after-sea.jpg) |
| Ingang en spawn | [voor](shots/before-entrance.jpg) | [ei](shots/after-spawn-egg.jpg) · [Adult](shots/after-spawn-adult.jpg) · [maximaal](shots/after-entrance.jpg) |
| Processor | [voor](shots/before-processor.jpg) | [na](shots/after-processor.jpg) |
| Rechterkade | [voor](shots/before-quay.jpg) | [na](shots/after-quay.jpg) · [uitkijkpunt met gewone spelcamera](shots/after-quay-lookout.jpg) |
| Telefoon (Galaxy A06, gesimuleerd) | | [zee](shots/phone-sea.jpg) · [uitkijkpunt](shots/phone-quay-lookout.jpg) · [steiger rondom](shots/phone-jetty-360.jpg) |
| Tablet, 4:3 (iPad, gesimuleerd) | | [zee](shots/tablet-sea.jpg) |

De beelden met de maximaal gegroeide Voltide hebben exact dezelfde camera als de beelden ervoor. De zeecamera staat op (4, 58, 196), kijkt naar (4, 11.8, −4) en heeft 62° beeldhoek.

| Plaats in het zeebeeld | Doel | Desktop | Tablet 4:3 |
| --- | --- | --- | --- |
| Krater | rond 35% | 34% | 29% |
| Hangar | rond 50% | 49% | 49% |
| Stad | rond 82% | 80% | 91% |
| Breedte van de skyline met kust | 10–16% | 15% | 19% |

Een nieuwe speler heeft de lange steiger nog niet. Die komt met de basis mee, daarom staat hij niet in het zeebeeld met het ei.

## Ankers

Alles is geplaatst vanaf vaste punten in het plot: +X oost, +Z zuid, oorsprong midden in het verblijf. Ze staan in `Layout.Anchors`.

| Anker | Plek |
| --- | --- |
| Hangar | (76, 0, −1) |
| Strand | (15.4, −4.5, 64.2) |
| Steiger | (7, −1.2, 66.5) |
| Waterval | (70, 0.4, −68), 10° gedraaid |
| Rotsboog | (128, −6, −18), 58° gedraaid |
| Observatorium | (44, 4, −54) |
| Laadpunt van de drone | (38, 6.9, −48) |
| Uitkijkpunt op de kade | oog (93, 7.5, 32), blik (120, 9, −6.5) |

Water ligt op drie hoogtes: lagune −4,45, zee −5,1 en oceaan −5,8.

## Wat er beweegt

Eén lokale beheerder (`src/client/Island/init.luau`) stuurt alles met één klok en één windrichting. De tijden staan bovenin als `Pace`.

| Ritme | Uitwerking |
| --- | --- |
| Continu | Golven op het strand en tegen de boog, deinende boot, waterval over twee terrassen, trage lava, rookpluim |
| 3–8 s | Windvlaag door de palmkronen, stammen blijven staan. De antenne draait en houdt stil. |
| 10–25 s | Twee onderzoekers aan het werk, een drone inspecteert en keert terug naar het laadpunt |
| 25–55 s | Onderzoeksboot van achter de vuurtoren langs het rif, meeuwen langs de kust |
| 90–180 s | Krater gloeit op, rook en vogels, daarna een zachte dreun. Niet tijdens uitbroeden, voeren, evolutie of vertrek. |

| Reactie op de speler | Gemeten |
| --- | --- |
| De onderzoeker kijkt op als het ei echt uitkomt | Gezien bij een echte uitbroeding |
| Band en pers volgen de echte productie | 89 porties, 89 bandbewegingen, 0,00 s beweging zonder productie |
| Voltide kijkt naar water of drone als hij vrij is | 17 keer, 1 keer direct afgebroken door voeren, 0,00 s tijdens een voeractie |
| Een drone wijst bij vertrek naar de stad | Vertrekt ongeveer 1 s na aankomst bij de poort. Vervalt als de aanval direct begint. |

## Controles

| Controle | Uitkomst |
| --- | --- |
| Automatische controles van P-D04 | 12 van 12 geslaagd |
| Nieuwe speler (bot, geen cadeaus) | Uitgebroed na 0,8 s, eerste aankoop na 97 s, Adult na 227 s, eerste aanval in 88 s gewonnen, Processor II na 360 s. Nergens vastgelopen. De bot kent het spel al, dus dit zijn geen onboardingtijden van een mens. |
| Eindcontrole op de opgeschoonde code | Nieuwe opslag, ei met E uitgebroed, geen fouten of waarschuwingen |
| Drie aanvallen achter elkaar | Na elke terugkeer één eiland, dezelfde vijf spelende geluiden, geheugen 2.442 → 2.451, 2.438 en 2.443 MB |
| Tijdens een aanval | Eiland uit beeld, alle eilandgeluiden stil, belichting van het gebied ongewijzigd |
| Twee keer respawnen | Eén eiland, dezelfde geluiden, camera weer op de speler |
| Streaming vanaf de echte spawn | Alle 1.011 onderdelen van de volledige basis aanwezig bij de eerste meting, 24 s na de start |
| Lege machine | Band en stoom staan stil |
| Volle machine (25 porties) | Band staat stil, 8 s gemeten |
| Routes tegen alle modellen | Boot minstens 16,7 studs vrij, meeuwen 5,7. De drone komt alleen dicht bij zijn eigen laadpunt. |
| 360° met vier buureilanden | Geen decorranden, geen tweede eiland, vulkaan in beeld. De camera stond boven de steiger op (7, 9, 76). |
| Volledige basis te voet | Alle zeven bedieningsplekken, tien oogstplekken, laadplek en uitkijkpunt lopend bereikt |
| Uitkijkpunt met gewone spelcamera | Speler op (99.6, 22.6), camera 8° gedraaid: stad en spits staan in de boog. Recht van achteren staat het hoofd van de speler ervoor. |
| Palm tussen camera en speler | De stam wordt 75% doorzichtig, ook nu palmen uit twee delen bestaan |
| Maximaal gegroeide Voltide en de onderzoeker | Minstens 11,4 studs vrij, 45 s gemeten. Verder is er binnen het verblijf geen decor bijgekomen. |
| Grafisch niveau 1, 3, 6 en automatisch | Krater, lava, waterval, kust, verre eilanden en stad blijven staan |

### Prestaties

Volledige basis, desktop, venster 2175 × 1124, automatische kwaliteit. Studio begrenst op 60 fps, dus de frametijd laat geen verschil zien. Het aantal driehoeken en tekenopdrachten doet dat wel.

| Standpunt | Frametijd gemiddeld / p95, voor | Na | Tekenopdrachten voor → na | Driehoeken voor → na |
| --- | --- | --- | --- | --- |
| Zee | 16,7 / 18,0 ms | 16,7 / 18,2 ms | 137 → 198 | 154.874 → 185.050 |
| Ingang | 16,7 / 18,2 ms | 16,7 / 18,3 ms | 131 → 147 | 97.284 → 108.162 |
| Processor | 16,7 / 18,2 ms | 16,7 / 18,2 ms | 71 → 80 | 39.592 → 46.723 |
| Kade | 16,7 / 18,2 ms | 16,7 / 18,3 ms | 52 → 72 | 28.743 → 34.063 |
| Verblijf | 16,7 / 18,2 ms | 16,7 / 18,3 ms | 121 → 135 | 66.473 → 74.971 |

- **Schaduwen:** in het zeebeeld 173.545 → 275.901 driehoeken. Dat is de grootste stijging. In de andere beelden is het 11 tot 17% meer.
- **Rekentijd van het eiland:** gemiddeld 0,46 ms per frame, p95 0,61 ms, piek 0,96 ms, 15 s gemeten bij het verblijf. Dit is een andere opzet dan de tabel: gesimuleerde Galaxy A06 (705 × 338, grafisch niveau 1), maar gerekend door de desktop. Een echte telefoon heeft meer tijd nodig. In de MicroProfiler staat dit als `Island`.
- **Geheugen:** 2.443 MB voor, 2.350 en 2.437 MB na, inclusief Studio zelf. Dat verschil valt binnen de spreiding. De scripts van de client gebruiken 19 MB, geluid bijna 10 MB.
- **Zwakke toestellen:** onder ongeveer 28 fps laat het eiland eerst vissen, kleine golven, nieuwe vogels en verre bladbeweging vallen. Getest door het spel af te remmen tot 19 fps: vissen 9 → 0, golfjes 14 → 4. Krater, kust en stad bleven staan. Lava, waterval en schuim bleven bewegen.

## Bestanden

| Bestand | Wijziging |
| --- | --- |
| `src/client/Island/` | Nieuw: beheerder, wereld, natuur, figuren, geluid, paden en routes |
| `src/client/Attention.luau` | Nieuw: waar Voltide naar mag kijken als niemand hem voert |
| `src/client/FeedingMotion.luau`, `FacilityFX.luau`, `Feeding.client.luau` | Blik van Voltide, band en stoom aan de echte productie, start van het eiland |
| `src/client/RampageHUD.luau` | Smallere aanvalsknop op telefoons |
| `src/client/Sky.luau` | Vervallen, opgegaan in `Island/World.luau` |
| `src/shared/Layout.luau`, `ArtTokens.luau` | Ankers, waterhoogtes, uitkijkpunt, afstand tussen eilanden, twee lavakleuren |
| `src/shared/Meshes.luau`, `Shapes.json`, `Archipelago.json` | Maten van modellen en indeling van de archipel. `Shapes.json` stond eerst bij de server. |
| `src/server/Plots.luau`, `Facility/Build.luau`, `Kit.luau`, `Modules.luau`, `Scenery.json` | Eiland met laadplek, palmen in twee delen, rif en waterranden |
| `tools/facility-art/` | `build_archipelago.py` en `check_routes.py` zijn nieuw. `build_lowpoly.py`, `compose_island.py` en `install_kit.luau` zijn aangepast. |

## Gebruikte Studio-modellen en geluid

| Asset | ID | Inhoud |
| --- | --- | --- |
| Facility Archipelago, versie 2 | `80323955340006` | 50 modellen, 13.406 driehoeken: vulkaan, eilanden, stad, water, rif, palmen, boot, drone, vogels, vissen, onderzoekers |
| Facility Low Poly, versie 3 | `74245763916715` | 73 modellen van de basis |

De place bevat ze als `ServerStorage.FacilityArchipelago`, `ServerStorage.FacilityLowPoly` en `ReplicatedStorage.FacilityArt`.

| Geluid (Creator Store, Pro Sound Effects) | ID |
| --- | --- |
| Branding bij de steiger | `9119676800` |
| Water tegen de boog | `9117131996` |
| Waterval | `9120550276` |
| Meeuwen | `9112870701` |
| Motor van de onderzoeksboot | `9112750448` |
| Dreun van de krater | `9114223352` |

**Ontbreekt:** er is geen passend geluid voor de drone gevonden. Hij vliegt stil.

## Afwijkingen

| Opdracht | Nu | Reden |
| --- | --- | --- |
| Terugval op `ResearchPlot` en `Facility.build()` | Bestaan niet meer | P-D04 heeft ze vervangen. `Scenery.json`, `Modules.luau` en de modelsets leveren nu de basis. |
| Verre elementen op hun echte afstand | Dichterbij en in verhouding kleiner getekend | Op lage kwaliteit tekent Roblox niets voorbij ongeveer 500 studs. In beeld is er geen verschil. |
| Vaste pauzes tussen momenten | Kunnen iets langer duren | De krater wacht tot drone en meeuwen klaar zijn, zodat er één opvallend moment tegelijk is. |
| Afstand tussen eilanden | 704 × 640 studs | Zo staat er geen vulkaan van een ander in de baai. |
| Bediening behouden | Aanvalsknop op telefoons 138 in plaats van 215 punten breed, met dezelfde hoogte en plek | De brede knop dekte de helft van de krater af. De knop is nog 44 punten hoog. |
| Ronddraaien op de steiger | Met een losse camera gedaan | Een onzichtbare grens bij de ingang houdt spelers van de steiger. Die was er al en de opdracht vraagt de watergrenzen te behouden. |

## Open punten

- **Stad op de telefoon:** in het zeebeeld valt de stad daar achter het vak met materialen. De opdracht vraagt alleen de krater vrij. Vanaf het uitkijkpunt op de kade is de stad ook op de telefoon te zien.
- **Naamlabels op de telefoon:** `MACHINE ADD-ONS` en `FEED` zijn op het kleine scherm groot en vallen vanaf de steiger deels achter palmen. Dit was al zo en is niet aangepast.
- **Processorbord:** vanaf de vergelijkingscamera hangt een cyaan ring van pers III voor het bord. Ook dit was al zo, zie het beeld ervoor.
- **Torenvorm van de metropool:** Nova Prime bestaat nu, met een gespleten toren. De verre stad bij het eiland heeft nog de oude spits.
- **Palm in het kadebeeld:** in de vergelijking van de rechterkade staat een palm midden in beeld. Hij stond er al, maar was in het beeld ervoor doorzichtig omdat de speler erachter stond. Het uitkijkpunt heeft vrij zicht.
- **Testopslag:** de testspelers staan nog in de Studio-DataStore, los van echte voortgang.

## Niet uitgevoerd

- Echte telefoon, met de streefwaarde van 30 fps. De Galaxy A06 is alleen gesimuleerd en rekent op de desktop, dus daar zegt de snelheid niets.
- Echte controller.
- Twee of meer echte spelers tegelijk. De buureilanden waren kopieën in één testsessie.
- Schaalproeven op het eiland voor elke nieuwe soort apart. In de aanvalswerelden zijn ze wel gedaan.
- Reduced Motion. De code dempt de wind en de krater, maar de instelling is niet omgezet tijdens een test.
- Speeltest met iemand die het spel niet kent.
