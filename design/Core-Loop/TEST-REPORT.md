# De kernlus · Testverslag

Uitwerking van [CORE_LOOP.md](CORE_LOOP.md). Getest op 22 en 23 december 2026 in Roblox Studio op een Windows-desktop, met eigen testopslag (`FYK_QA_…`). De place is niet gepubliceerd.

> **Dit verslag is van vóór Kaiju DNA.** De tijden van de eerste ronde, de scènes met vier spelers en de beelden horen bij de versie met vijf genen. Daarna zijn de controles, de gevechten, de simulatie en de scène `lineage` opnieuw gedraaid. Die cijfers staan in het [testverslag van Kaiju DNA](../Kaiju-DNA/TEST-REPORT.md). De bot die van ei tot derde ei speelt, is daarna niet opnieuw gedraaid.

**Wat dit bewijst en wat niet.** Bots en simulaties tonen dat de lus klopt, nergens vastloopt en niet opraakt. Ze tonen niet dat mensen hem leuk vinden of terugkomen. Dat kan alleen een test met echte spelers.

## Uitslag

| Test | Uitslag | Kern |
| --- | --- | --- |
| Automatische controles kernlus | **14 van 14 geslaagd** | 3.552 bereikbare standen hebben altijd een volgend doel |
| Automatische controles basis (P-D04) | **14 van 14 geslaagd** | Niets kapot door de uitbreiding |
| Bot van ei tot derde ei, normale bediening | **Geslaagd** | Eerste Titan na 19:50, geen fouten, alle aanvallen gewonnen |
| Aanvallen in simulatie met de echte servercode | **Geslaagd** | Eerste niveau altijd te winnen, hogere niveaus vragen kracht of vaardigheid |
| 600 uur spelen in simulatie | **Geslaagd** | Niets raakt op, het volgende doel blijft bereikbaar |
| Vier spelers tegelijk, met Titans | **Geslaagd** | 33 controles in de nieuwe scène `lineage`, plus drie bestaande scènes opnieuw |
| Oude save, opnieuw meedoen, pauze van 3 uur | **Geslaagd** | Niets verloren, 30 maaltijden uit de Night Kitchen |
| Gesimuleerde Galaxy A06, liggend | **Geslaagd** | Alle knoppen minstens 48 px |
| Echte telefoon, echte controller, echte spelers | **Niet uitgevoerd** | |

## Eerste rondes

De bot loopt en gebruikt dezelfde knoppen als een speler. Hij kent het spel al. Echte spelers doen er dus langer over.

| Moment | Tijd |
| --- | --- |
| Ei uitgebroed | 0:08 |
| Eerste keer gevoerd | 0:23 |
| Eerste upgrade | 2:06 |
| Adult | 3:52 |
| Eerste aanval | 4:01 |
| Eerste winst en buit | 5:10 |
| Upgrade met gevechtsbuit | 5:47 |
| Research Laboratory open | circa 7:10 |
| Eerste onderzoek | 9:21 |
| Evolved | 15:37 |
| **Eerste Titan** | **19:50** |
| Tweede ei uitgebroed | 19:52 |

De tweede ronde duurde 12:47 en leverde een Crystal Tide op. Vroeger hield het spel op na 25:45.

## Na 600 uur

Gesimuleerd met de spelregels zelf, zie [Simulate.luau](Simulate.luau). Speeltempo en gevonden buit zijn aannames.

| Speeltijd, gemiddelde speler | Kaiju grootgebracht | Hoogste niveau Nova Prime | Nieuw onderzoeksniveau elke |
| --- | --- | --- | --- |
| 1 uur | 1 | | |
| 10 uur | 20 | 5 | 0,3 uur |
| 20 uur | 40 | 6 | |
| 39 uur | 80 | 10 | |
| 100 uur | | | 2 uur |
| 154 uur | 320 | 15 | |
| 600 uur | circa 1.230 | 20 | 8 uur |

Opnieuw gedraaid op 25 december 2026 met vijf gebieden. Niveau 1 van Nova Prime is ongeveer even zwaar als niveau 6 van Willow Creek, niveau 20 als niveau 60.

- **Eerste Guardian per gebied, gemiddelde speler:** Willow Creek na 48 minuten, Palmshore na 58, Ironhaven na 69 en Nova Prime na 79.
- **Eerste Titan:** 26 minuten voor een fanatieke speler, 38 voor een gemiddelde, 55 voor wie rustig speelt.
- **Eén ronde:** 16 tot 29 minuten met één tot drie aanvallen. Na honderden uren blijft dat rond 25 minuten.
- **Zeldzaam:** de helft heeft een Legendary binnen 4,5 uur, een Mythical binnen 16 uur en een Titan-zeldzaamheid binnen 90 uur. Golden komt voor de helft binnen 11 uur. Minder dan de helft heeft na 250 uur een Cosmic.
- **Volledig Titan Log:** 20 van de 28 vakjes na 26 uur, 24 na 106 uur, alles pas na meer dan 250 uur.
- **Credits:** na 600 uur is ongeveer 1% over. Van de buit blijft 18 tot 70% liggen, van Alloy het minst. Dat is ruimte voor een nieuw doel voor materialen.

Na het volle log blijven onderzoek, hogere niveaus en kopieën over. Dat zijn vooral grotere getallen. Vóór dat punt moet er dus nieuwe inhoud zijn: soorten, regels of gebieden.

## Aanvallen

Gespeeld met de echte servercode op een versnelde klok, zie [Raids.luau](Raids.luau). Winstkans van een beginner en een gemiddelde speler:

| Kaiju | Niveau | Beginner | Gemiddeld |
| --- | --- | --- | --- |
| Net Adult (480 XP) | Village 1 | 100% | 100% |
| Net Adult | Village 3 | 12% | 75% |
| Net Adult | Village 5 | 0% | 0% |
| Net Evolved | Village 7 | 75% | 100% |
| Net Evolved | Town 5 | 44% | 88% |
| Volgroeid | Town 6 | 50% | 100% |
| Volgroeid | Town 8 | 19% | 75% |

Een gevecht duurt op elk niveau 60 tot 80 seconden.

## Vier spelers

Alle scènes draaiden met beeld en zonder scriptfouten.

| Scène | Uitslag | Gecontroleerd |
| --- | --- | --- |
| `lineage` (nieuw) | 33 geslaagd | Iedereen ziet bij elk eiland de juiste wachter en Kaiju. Andermans Titans blijven privé. Een buur kan geen ei vrijgeven en geen Titan lenen. Een gesloten niveau wordt geweigerd. Een Titan vecht terwijl het ei thuisblijft. Dubbel tikken geeft één Titan en één ei. Basis, credits, buit en onderzoek blijven. |
| `mixed` | 23 geslaagd | Gemengde sessie en omzetting van oude saves |
| `storage` | 11 geslaagd | Opslaan, mislukt laden, afsluiten |
| `views` | geslaagd | Vorm en hoogte van elke Kaiju op elk scherm gelijk |

![Vier eilanden van boven](shots/four-islands-top.jpg)

![Vanaf de lagune, met de wachters van de buren](shots/lagoon-north-west.jpg)

## Ruimte rond de wachter

Berekend uit het volgroeide model in al zijn houdingen, op alle vier de kusten. Vogels en boot met `tools/facility-art/check_routes.py`, strand en palm met een losse meting van de staart:

| Afstand tot | Studs |
| --- | --- |
| Meeuwen, midden van de vlucht | 17 |
| Palm achter zijn staart | 8,9 |
| Strand, op de waterlijn | 0,4 |
| Boot | meer dan 12 |
| Vissen bij de steiger | minstens 10 |

## Beeld

De wachter is op 23 december op beeld bekeken: vanaf de steiger, vanaf de lagune, van boven bij alle vier de kusten, met overvliegende meeuwen en tijdens het wisselen van wachter.

![De wachter gezien door een speler bij de steiger](shots/guard-player-view.jpg)

![De wachter vanaf de lagune](shots/guard-lagoon.jpg)

[Meeuwen boven de wachter](shots/guard-gulls.jpg), nog met de oude naam zonder bord.

De twee beelden met vier eilanden hierboven zijn ouder. Daarop staat de wachter nog 24 studs dichter bij de kust.

![Alle twintig Titans: Tide, Rift, Magma en Aurora, van Wild tot Cosmic](shots/looks.jpg)

![Titan Log](shots/titan-log.jpg)

![Gebied, niveau en vechter kiezen](shots/attack-zones.jpg)

![Cosmic Aurora in Breakwater](shots/raid-cosmic-aurora.jpg)

![Titan Log op een gesimuleerde Galaxy A06](shots/phone-titan-log.jpg)

Verder: [Golden Magma in Harborfields](shots/raid-golden-magma.jpg), [tweede beeld vanaf de lagune](shots/lagoon-south-east.jpg), [aanvalskeuze op de telefoon](shots/phone-attack-zones.jpg) en [onderzoek op de telefoon](shots/phone-research.jpg).

## Tijdens het testen hersteld

- Magma leek blauw en Cosmic Aurora wit in het licht van het spel. De kleuren zijn opnieuw afgesteld op beeld.
- Knoppen van 31 tot 40 px op een kleine telefoon zijn nu minstens 48 px.
- Een later ei toonde geen gen en gaf de verkeerde aanwijzing. Nu staat er bijvoorbeeld "Golden egg" met "ready to hatch".
- De naam van de wachter viel over zijn model en hangt nu hoger. Paars op blauwe lucht haalde maar 1,3 op 1 contrast. De naam staat nu op hetzelfde donkere bord als de andere borden en haalt minstens 6 op 1.
- De wachter leek te zweven: hij stond tot zijn enkels in het water, zonder schuim. Hij waadt nu tot zijn dijen, met twee dunne kringen om elk been.
- De staart van de wachter lag op het strand en door een palm, en de meeuwen vlogen door hem heen. Hij staat nu verder in het water en de meeuwen vliegen over zijn kop. De routecontrole neemt hem voortaan mee.
- De meettrechter telde een vroege winst als bewijs dat een speler ook al Evolved was. Roblox rekent eerdere stappen vanzelf mee. De trechters bevatten nu alleen stappen die niemand kan overslaan.
- Hogere niveaus waren eerst te makkelijk en late rondes werden te kort. Beide curves zijn aangepast en opnieuw gemeten.

## Niet uitgevoerd

- **Echte mensen.** Zie de eerste alinea.
- **Beeldsnelheid** met wachters en vier volle bases.
- **Echte telefoon en controller.**
- **Niet op beeld gezien:** het genezen van Aurora en de kaart van een nieuw ei. De regels en teksten zijn wel gecontroleerd.
- **Vier eilanden op een klein scherm** en de schaalcontrole op beeld uit `KAIJU_SCALE.md` met vier spelers.

## Opnieuw draaien

Kopieer het script tijdelijk met een `_` ervoor naar `src`, zet een naam in het Workspace-attribuut `ProgressTest` en haal daarna beide weer weg. Zo komt je eigen save er nooit aan te pas.

| Script | Waar |
| --- | --- |
| [Checks.luau](Checks.luau) | Server van een playtest |
| [Player.luau](Player.luau) met [Fight.luau](Fight.luau) | Client van een playtest op een verse testnaam |
| [Raids.luau](Raids.luau) met [Fight.luau](Fight.luau) | Edit, in `FeedYourKaijuServer` |
| [Simulate.luau](Simulate.luau) | Opdrachtregel in Edit |
| Scène `lineage` | Zoals de andere scènes, zie [vier eilanden](../Feed-Your-Kaiju-Multiplayer/TEST-REPORT.md#tests-opnieuw-draaien) |
