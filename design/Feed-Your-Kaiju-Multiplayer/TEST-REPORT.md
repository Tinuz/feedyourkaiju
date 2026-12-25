# Vier eilanden, één server · Testverslag P-M01 t/m P-M04

Uitwerking van [AI-CODER-MULTIPLAYER.md](AI-CODER-MULTIPLAYER.md). Getest op 22 december 2026 in Roblox Studio op een Windows-desktop: één server met vier afzonderlijke clients en eigen testopslag (`FYK_QA_…`). De place is opgeslagen als versie 19 en niet gepubliceerd. De beeldcontrole volgde op 23 december, samen met [de kernlus](../Core-Loop/TEST-REPORT.md).

## Uitslag per test

| Test | Uitslag | Kern |
| --- | --- | --- |
| Vier gelijktijdige joins | **Geslaagd** | Vier plekken, vier bezettingen, ieder bij de eigen ingang, iedere HUD met de eigen waarden |
| Gelijktijdig voeren | **Geslaagd** | Speler 3 groeit 470 → 510 XP en wordt Adult terwijl speler 1 voert. Alleen de eigenaar krijgt de beloningsmelding. |
| Verkeerde eigenaar | **Geslaagd** | 36 pogingen op een vreemde basis en oogsten over zes planten heen. Er verandert niets. |
| Gemengde sessie | **Geslaagd** | Zie [het bewijs](#bewijs-van-de-gemengde-sessie) |
| Vier aanvallen | **Geslaagd** | Eén verliest, één vertrekt, twee spelen door en komen zelf thuis. Alles één keer verrekend. |
| Hergebruik | **Geslaagd** | Vertrek tijdens laden, produceren en aanvallen. De volgende eigenaar begint schoon. |
| Opslag | **Geslaagd** | Respawn, heropenen op een andere plek, mislukt laden en afsluiten met vier spelers |
| Beeld en stabiliteit: drie vertrek-terugkeercycli | **Geslaagd, zonder beeld** | Na elke ronde precies evenveel onderdelen, Kaiju's en geluiden. Verbindingen zijn niet apart geteld. |
| Beeld: bovenaanzicht en lagune met buren | **Geslaagd op 23 december** | Vier bewoonde eilanden, op elk eiland de juiste Kaiju en wachter. Geen fouten. |
| Beeld: lege archipel, vier grote Voltides op schaal, klein scherm | **Niet uitgevoerd** | |

![Vier eilanden van boven](../Core-Loop/shots/four-islands-top.jpg)

![Vanaf de lagune, met de buren in zicht](../Core-Loop/shots/lagoon-north-west.jpg)

Op 22 december was het scherm van de computer vergrendeld en tekende Studio niets. De tekencode draaide toen mee in een vervangende opzet, zie [Tekencode zonder beeld](#tekencode-zonder-beeld). Op 23 december liepen `mixed`, `storage` en `views` opnieuw, met echt beeld.

Op 25 december liepen `mixed` (25 controles), `lineage` (40), `views` (21), `storage` (13) en `reuse` (8) opnieuw, met de vijf nieuwe werelden, de tien soorten en het nieuwe eiland. Alle vijf slaagden. Het logboek van de server had alleen in `storage` een melding: die van de save die met opzet onleesbaar is. Aan het eind van `storage` sloot de server terwijl twee spelers in een aanval zaten. Alle vier de saves klopten daarna en de buit telde één keer.

## Wat er is veranderd

- **P-M01, eigen eiland.** Vier vaste plekken rond de lagune. De server reserveert een plek vóór het laden van het profiel. Elk verblijf heeft een eigen bezettingsnummer. Een vijfde speler krijgt geen plek. Het eilandnummer wordt niet opgeslagen.
- **P-M02, eigen toestand.** Veld, machine, voorraad, XP, RC en materialen horen bij één sessie. De server leidt de basis af uit de afzender, niet uit wat de client meestuurt. Saldo en voorraad gaan alleen naar de eigenaar.
- **P-M03, buren zien.** Elke client tekent per bezet eiland één Kaiju met de echte vorm, grootte, eet- en groeireactie. Invoer, HUD, camera en beloningsgeluid volgen alleen de eigen speler.
- **P-M04, aanvallen.** Elke speler heeft een eigen ronde met eigen gebouwen, vijanden, buit en wachttijd. Berichten van een oude of andere ronde doen niets.

Sleutels en formaat van de opslag, balans, groeicurve, prijzen, bediening en Kaiju-maten zijn niet veranderd.

## Bewijs van de gemengde sessie

Eén doorlopende run met vier clients, tijden in seconden vanaf de start. A = speler 1, B = 2, C = 3, D = 4.

| Tijd | Gebeurtenis | Gemeten |
| --- | --- | --- |
| 50 | A en B vallen samen de Village aan | Twee verschillende rondes, C en D blijven thuis |
| 50 | D koopt Processor II | Scrap 30 → 27, Cell 20 → 19, processor 1 → 2 |
| 51–54 | C haalt drie porties op en voert | XP 510 → 540, RC 53 → 68, beide aanvallen lopen nog |
| 54 | A vernietigt gebouw 2 | De eerste klap laat 36 levens over, daarna valt het |
| 57 | B slaat daarna op hetzelfde gebouw | Ook bij B laat de eerste klap 36 levens over. Het stond daar dus nog heel. |
| 61 | A vecht door | Saldo van A verandert niet tijdens de aanval |
| 76 | A komt thuis | Buit Scrap 1, Cell 2. Saldo Scrap 1 → 2, Cell 0 → 2 |
| 76 | B | Vecht door |
| 76–82 | A stuurt driemaal terugkeer, aanval en beweging voor de eigen oude ronde en voor de lopende ronde van B | B vecht door, bij A verandert niets |
| 101 | B komt thuis | Buit Scrap 1. Saldo Scrap 2 → 3 |

In dezelfde run daarna vier aanvallen tegelijk:

| Speler | Einde | Saldo voor → na |
| --- | --- | --- |
| 1 | Verslagen, Kaiju op 0 levens | Scrap 2 → 3, alleen de basisbuit |
| 2 | Verlaat de game tijdens de aanval | Scrap 3 → 4, één keer opgeslagen. Het eiland is direct vrij. |
| 3 | Speelt door, komt zelf thuis | Scrap 0 → 1, Cell 0 → 1 |
| 4 | Speelt door, komt zelf thuis | Scrap 27 → 29, Cell 19 → 22 |

De opslag is na afloop opnieuw uitgelezen en klopt met deze saldi. Alle profielvergrendelingen waren vrijgegeven.

## Overige metingen

| Controle | Uitkomst |
| --- | --- |
| Vier bots tegelijk vanaf het ei, normale bediening | Alle vier winnen de eerste aanval in 88–89 s en kopen upgrades. Adult na 231 tot 301 s. Geen fouten. |
| Looproutes op alle vier gedraaide eilanden | Gelijk: veld → invoer 17 studs, invoer → uitvoer 30–31, uitvoer → voerdek 9 |
| Automatische controles | 14 van 14 geslaagd, waaronder opslag, vrije pads en afstand tussen eilanden |
| Afstand tussen kusten | Minstens 30 studs open water |
| Vertrek tijdens laden | Plek direct vrij, opslag onaangeroerd |
| Onleesbare opslag | Speler wordt weggestuurd, de opgeslagen data blijft zoals hij was |
| Vijfde client | Geweigerd, geen enkele plek verandert |
| Server sluit met vier spelers, twee op aanval | Alle vier opgeslagen, buit één keer geteld |
| Streaming bij straal 384, op deze desktop | Kusten altijd compleet. Van de basis aan de overkant ontbreken hooguit 19 van 893 objecten: planten, een rots, vloerstrepen, lampjes en enkele palen langs de rand. Een telefoon met weinig geheugen kan meer weglaten. |

### Elke Kaiju op elk scherm

Op alle vier de clients is van elke Kaiju de vorm en de hoogte gemeten en vergeleken met de sessie van de eigenaar. Alle 19 metingen kloppen, met precies één Kaiju per bewoond eiland.

| Eiland | Vorm en hoogte in studs, op elk scherm gelijk |
| --- | --- |
| 1 | Egg 6,4 |
| 2 | Hatchling 7,1. Later een andere speler: Adult 16,5 |
| 3 | Hatchling 12,7, na het voeren Adult 15,3 |
| 4 | Evolved (Riftbreaker) 40,6 |

Gemeten bij de start, nadat speler 3 Adult werd, na terugkeer van speler 4 uit een aanval, na vertrek van speler 2 en bij een speler die later binnenkwam. Tijdens de aanval van speler 4 was alleen diens Kaiju weg.

### Drie vertrek-terugkeercycli

In elke ronde vertrekt een buur, komt iemand anders op dat eiland en gaat speler 1 op aanval en terug. Gemeten op de client van speler 3, met vier volledige bases en vier maximaal gegroeide Voltides. De tekencode draaide mee.

| Moment | Kaiju's | Objecten in de faciliteiten | Geluiden | Scriptgeheugen |
| --- | --- | --- | --- | --- |
| Start | 4 | 4.149 | 44 | 3,8 MB |
| Eén weg, één op aanval | 2 | 3.395 | 35 | 3,5–3,8 MB |
| Na ronde 1 | 4 | 4.149 | 44 | 3,4 MB |
| Na ronde 2 | 4 | 4.149 | 44 | 3,9 MB |
| Na ronde 3 | 4 | 4.149 | 44 | 4,2 MB |

### Tekencode zonder beeld

Bij een vergrendeld scherm vuurt Studio geen tekenmomenten af. Voor deze tests liepen die stappen daarom op de gewone klok, met een eenvoudige volgcamera in plaats van die van Roblox. Die aanpassing zit niet in het spel.

| Controle op vier clients | Uitkomst |
| --- | --- |
| Zee, wolken, boot, drone, vogels en krater, 150 s met een rondvliegende camera | Geen fouten, geen ongeldige posities, geen extra onderdelen |
| Camera na een aanval | Bij alle vier weer op de eigen speler |
| Nieuwe speler: beeld bij het ei, meedraaien na het uitkomen, voerbeeld | Op alle vier gedraaide eilanden gelijk, 0,0 studs verschil bij het ei en het voerbeeld. Vanaf 6 s na het uitkomen volgt de camera een hatchling die willekeurig rondloopt. |
| Pijlen en doelmarkering | Wijzen op elk eiland naar het juiste eigen station |

De gids controleerde een vrije route nog langs de wereldassen. Dat klopte niet meer op een gedraaid eiland en is hersteld in `Guide.luau`.

**Nog te controleren op beeld:** de openingscamera moet 9° omlaag kijken. Zonder tekenmomenten zette de camera van Roblox dat soms terug op 15°, op elk eiland.

## Afwijkingen

- **Draaiing van de basis.** In referentie 02 staan alle poorten naar het noorden. Hier draait het hele eiland mee, zodat steiger en ingang naar de lagune wijzen. Zo is elke basis exact gelijk en kijkt iedereen naar de buren.
- **Rotsboog.** Die staat op de kant waar hij al stond, niet precies waar referentie 02 hem tekent.

## Bestanden

| Bestand | Wijziging |
| --- | --- |
| `src/server/Plots.luau` | Vier plekken, reservering, verblijf met bezettingsnummer |
| `src/server/Feeding.server.luau`, `Processor.luau` | Eén sessie per speler, controle van eigenaar en afstand, privéberichten |
| `src/server/Profile.luau` | Ontdekte materialen en saldo in de sessie, afgebroken laden, afsluiten |
| `src/server/Rampage.server.luau`, `RaidLoot.luau` | Rondes en wachttijden per speler, verrekening in de juiste sessie |
| `src/server/Facility/` | Kust en wilde begroeiing per plek, zandbank, basis op een gedraaid eiland |
| `src/client/KaijuViews.luau` | Nieuw: één Kaiju per bezet eiland |
| `src/client/Readouts.luau` | Nieuw: cijfers en kratten op de eigen machines, alleen voor de eigenaar |
| `src/client/MyPlot.luau`, `Feeding.client.luau`, `FeedingMotion.luau`, `FeedingCamera.luau`, `Guide.luau` | Eigen plek, eigen waarden, beweging per eigenaar, gids op een gedraaid eiland |
| `src/client/Island/` | Eén gedeelde wereld: oceaan, vulkaan, stad en boot bestaan één keer |
| `src/shared/Layout.luau`, `Meshes.luau`, `Shapes.json`, `Archipelago.json` | Ligging van de plekken en indeling van de archipel |
| `tools/facility-art/` | `compose_island.py`, `check_routes.py` en `install_kit.luau` voor vier kusten |
| `design/P-D04/Checks.luau`, `FACILITY.md`, `README.md`, `BACKLOG.md` | Controles en documentatie bijgewerkt |

## Studio en Roblox

| Onderdeel | Wijziging |
| --- | --- |
| `ReplicatedStorage.FacilityArt` | Drie modellen erbij uit de bestaande set: `Crate`, `SeaTile`, `Bollard` |
| Servergrootte van de place | 50 → 4, ingesteld via Open Cloud. Dit staat op Roblox, niet in het placebestand. |
| Uploads | Geen |
| Herstelpunt | Placeversie 17 is de stand van vóór deze opdracht |

## Tests opnieuw draaien

Het kortst: `python tools/studio/multi.py mixed`, zonder lopende speeltest. Dat zet de testscripts en de beginsaves uit `tests/_Saves.luau` klaar, speelt de scène met vier spelers, drukt het verslag af en ruimt alles weer op. Een scène duurt twee tot acht minuten. Met de hand gaat het zo:

De testscripts staan in [tests](tests), buiten Rojo, zodat ze nooit in het spel komen. Zet `_QA.server` en `_Scenes` tijdelijk bij de serverscripts, samen met een kopie van `design/P-D04/Checks.luau` als `_Checks`. `_QA.client` hoort bij de clientscripts, samen met `design/Core-Loop/Player.luau` als `_Player` en `Fight.luau` als `_Fight`. Zet daarna een naam in het Workspace-attribuut `ProgressTest` en start `StudioTestService:ExecuteMultiplayerTestAsync(4, "mixed")`. Andere scènes: `bots`, `reuse`, `storage`, `paths`, `cycles`, `views`, `fresh`, `lineage` (Titans en nieuwe eieren) en `mp` (blijft open om zelf rond te kijken). `_Run` is alleen nodig als het scherm vergrendeld is.

## Niet uitgevoerd

- **Rest van de beeldcontrole:** lege archipel, vier grote Voltides, klein scherm en de schaalcontrole op beeld uit `KAIJU_SCALE.md`.
- **Beeldsnelheid** met vier volledige bases.
- **Echte omstandigheden:** vier mensen, een echte telefoon of controller en een echte, trage verbinding.
