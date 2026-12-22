# P-D03.1 · Voltide en Breakwater

## Spelerskaart

Broed het ei uit op turquoise. Verzamel planten en gebruik groen voor invoer, geel voor afhalen en turquoise om te voeren. Gebruik E voor één en F voor een stapel. Open vanaf Adult de gebieden met V. Beweeg met WASD, richt met de rechtermuisknop en val aan met 1, 2 of 3. Loop over de buit. Sta na een aanval stil en druk V om te vertrekken. Bekijk de aankopen op blauw.

## Implementatie

Het veld levert alle ingrediënten. De pers controleert de soort en vereiste trap bij inladen en bij produceren. Alleen verwerkt voer gaat naar de werp- en beetanimatie. De grondstoffen uit gevechten betalen de aparte veld- en machineverbeteringen en verschijnen in het materiaaloverzicht. [Economie, afhankelijkheden en alle waarden](PROGRESSION-ECONOMY.md).

Harborfields behoudt de oorspronkelijke 30 sloopdoelen. De eerste verdediging begint bij 9 punten, de Guardian heeft 460 HP en komt bij 160 punten met versterkingen. Breakwater combineert een winkelstraat, parkeerterrein, appartementen, energievoorzieningen, labs en de centrale Spire. De twee cyaan Grid-installaties blokkeren schade aan de gekoppelde gebouwen. De paarse Relay vermindert binnen 32 studs de schade op andere typen verdedigers met 65%. De eigen vijf responsniveaus gebruiken drempels 0 / 14 / 56 / 114 / 195 en maximaal 1 / 3 / 4 / 4 / 5 vijanden. Extractie duurt 3,8 s tegen 3,2 s in het dorp. Beide gebieden hebben één begrensde reservegolf.

## Opslag en integriteit

De [profielmodule](../../src/server/Profile.luau) gebruikt schema 3 met een exclusieve sessiesleutel en een huurperiode van 150 s via UpdateAsync. Het gewone Studio-profiel gebruikt FYK_Studio_v3, de geïsoleerde proef FYK_QA_031_A en live FYK_Profiles. Sleutels gebruiken User_ gevolgd door het Roblox-gebruikersnummer. Geen live gegevens gelezen of gewijzigd. Bij een mislukte laadactie of een bezet profiel krijgt de speler geen vervangend leeg profiel. Eén pogingreeks omvat maximaal vier aanroepen met wachttijden van 1, 2 en 4 s. Opslag gebeurt periodiek na 45 s, eerder na belangrijke veranderingen met minstens 7 s tussen die saves, en bij vertrek of afsluiten. De eigendomssleutel wordt bij elke schrijfactie gecontroleerd.

Het opgeslagen profiel bevat soort, fase, XP, afgeleid level en zones, beide componenten en uitbreidingen, credits, rugzak, invoer, uitvoer, gedragen voer, gevechtsmaterialen, ontdekte buit, Guardian-overwinning en het laatste rondebewijs. Een onderbroken machinecyclus herstart met hetzelfde ingrediënt en een worp vóór de beet keert terug in de tas. Bij een normale disconnect of afsluiting rekent de server een open aanval af als verlies met opgepakte basisbuit. Niet geraakte of niet verzamelde voorwerpen en de omgeving vervallen. Een nieuwe sessie herstelt uitsluitend het laatste opgeslagen profiel. Een harde crash of langdurige storing kan wijzigingen sinds de laatste geslaagde save kosten. Er is geen herstel van een actieve aanval. Bij sessieverlies of nadering van de vervaltijd stopt de sessie.

P-D02.2 had uitsluitend sessiestatus. Er was geen oud duurzaam Evolved-profiel beschikbaar. De versieproef gebruikt daarom een geconstrueerd profiel uit het eerdere formaat. Dense en Crystal worden Scrap en Module. Cell en Core blijven gelijk. Oude DenseMeal, Energized, Mutagen en Titan in tas of voorraad leveren elk één oorspronkelijk materiaal terug. Ook een lopende opdracht of oud gevechtsingrediënt in de wachtrij keert als materiaal terug. Reeds verdiende XP blijft staan. Charged uit vroegere veldproductie blijft eetbaar. Het nieuwe schema bevat geen gevechtsrecepten.

## Functionele controles

- [Profielcontrole](checks.luau) met gesimuleerde opslag op de Studio-server. Drie herhalingen van de migratie bij 3250 XP gaven hetzelfde resultaat. Onvolledig schema 3 en onbekende toekomstige versie werden geweigerd. Gecontroleerd zijn een gelijktijdige sessie, verouderde schrijver, één geïnjecteerde fout met geslaagde retry, herladen van beet en invoer, receptgrenzen, CAT-drempel en verdere HP-groei bij gelijke grootte.
- [Gevechtscontrole](CombatChecks.luau) testte op een kopie de onkwetsbaarheid van een lab vóór sloop van de generator, kwetsbaarheid erna, Relay-bescherming, verlies met basisbuit, dubbele afrekening, weigering van alle vier gevechtsmaterialen en overslaan van ongeschikte planten.
- In de speeltest wees de server Town af bij 480 en 1856 XP. Aankoopverzoeken met hetzelfde oude trapnummer kochten geen extra trap. Een Mutated-plant bleef bij pers I in de rugzak. Na pers II werd Enhanced geproduceerd.

## Automatische route vanaf een leeg profiel

De [veldroute](Farm.luau) startte op een ei met 0 XP. De Studio-client liep met Humanoid naar planten en pads en gebruikte de normale serververzoeken. De [aanvalsroute](Route.luau) kent doelposities, kiest een dichtbijgelegen doel, ontwijkt zijwaarts en haalt buit op. Een lab achter een actief schild wordt overgeslagen. In Breakwater is de knop in de gebiedskeuze gebruikt in plaats van de eerste Deploy-aanroep. De overige acties gebruikten de spelregels zonder XP, materialen, levels of upgrades toe te kennen. Testbestanden staan buiten de Rojo-boom.

| Meting | Tijd in s | Resultaat |
| --- | ---: | --- |
| Eerste beet | 12,68 | Basic |
| Adult | 150,80 | 480 XP, Lv 6, 203 HP |
| Dorp | 104,25 | 30 doelen, 11 vijanden, extractie |
| Veld II na terugkeer | 1,52 | Eén Alloy betaald |
| Pers II na terugkeer | 7,22 | Drie Alloy en één Cell betaald |
| Eerste Enhanced-beet in tweede veldroute | 27,02 | 616 XP totaal |
| Evolved in tweede veldroute | 126,01 | Eerste beet over de grens op 1716 XP, Lv 14 |
| Town open in tweede veldroute | 202,04 | 2424 XP, Lv 17 |
| Einde tweede veldroute | 205,19 | 2512 XP, 720 kracht, 387 HP |

De [aankooptijden](upgrade.json) zijn gebaseerd op het begin van de verzoeken met een marge voor beweging en replicatie. Tussen de eerste aankopen zat 5,70 s. Gemeten segmenten samen geven circa 4:17 tot de eerste verbetering, 6:28 tot Evolved en 7:44 tot CAT II. Dit zijn opgetelde speelstukken zonder Studio-herstarts of pauzes tussen scripts. Het eerste dorp werd volledig gesloopt. Eerder terugkeren met één Alloy volstaat voor veld II.

[Start](organic.png) · [Dorp](village.png) · [Dorpresultaat](endVillage.png) · [Pers II](advanced.png) · [Evolved](evolved.png) · [Gebiedskeuze](zones.png) · [Breakwater](town.png) · [Relay](relay.png) · [Schild](pressure.png)

### Gevechten en prestaties

| Zone | Duur | Sloop / kills | Aanvallen 1 / 2 / 3 | Schade / vermeden | Eerste vijand | Guardian aanwezig | Alloy / Cell / Module / Core na bonus |
| --- | ---: | --- | --- | --- | ---: | ---: | --- |
| [Harborfields](village.json) | 104,25 s | 30 / 11 | 23 / 28 / 19 | 25 / 14 | 2,45 s | 9,08 s | 10 / 7 / 0 / 1 |
| [Breakwater](town.json) | 98,55 s | 38 / 14 | 36 / 24 / 17 | 0 / 17 | 0,77 s | 4,35 s | 30 / 11 / 8 / 1 |

Gemiddeld 101,40 s, beide geëxtraheerd, geen nederlagen in deze twee metingen. De reservegolf is toegevoegd na de dorpsmeting omdat het laatste deel weinig druk gaf. Die golf is wel actief in de Town-meting. De exacte ontwijkroute, hogere kracht en verschillende omgevingen maken dit ongeschikt als rechtstreekse moeilijkheidsvergelijking. De reactie op tijdige zijstappen is zo voorspelbaar dat de bot in Breakwater geen HP verloor.

| Play-meting | Frames / s | Frames >33,34 ms | Instanties | Bewegende onderdelen | Ontvangen of verzonden Kbps | MB |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| Village client | 60,0 | 2 | 65075 | 158 | 12,07 in | 3850 |
| [Village server](villageServer.json) | 60,0 | 1 | 67315 | 52 | 11,94 uit | 3850 |
| Town client | 60,0 | 3 | 65977 | 206 | 11,28 in | 3777 |
| [Town server](townServer.json) | 60,0 | 1 | 67350 | 30 | 11,33 uit | 3776 |

De client telt RenderStepped, de [serverproef](perf.luau) Heartbeat tot de eerste steekproef na terugkeer. De laatste vier kolommen zijn pieken uit Stats elke dertig frames in Studio inclusief overige systemen. Ze isoleren geen afzonderlijke processen, netwerkberichten of geheugentoewijzingen. Maximaal 31 en 45 tijdelijke brokken en telkens drie actieve vijanden.

### Productie en herinvestering

| Route | Totale s | Verzamelen / invoeren / voeren in s | XP per min | Gevoerd |
| --- | ---: | --- | ---: | --- |
| [I](organic.json) | 150,95 | 48,04 / 22,09 / 33,34 | 191 | 48 Basic |
| [II](advanced.json) | 205,19 | 68,38 / 33,58 / 76,11 | 594 | 42 Basic en 62 Enhanced |
| [III](thermal.json) | 29,28 | 9,47 / 5,07 / 11,02 | 1004 | 2 Basic, 7 Enhanced en 6 Thermal |

De machine draaide tegelijk met lopen en voeren. De eerste productietijd was 2,83 s van inlevering tot output. Bij II en III was de mediaan tussen opeenvolgende porties 2,03 en 1,65 s. Er kwamen in die meetstukken 97 en 9 producten bij. Opgeslagen porties uit de vorige trap tellen mee bij het voeren. Dit zijn dus geen zuivere receptvergelijkingen. Zie de [start](Farm.luau), [ontwikkeling](Develop.luau) en [thermische proef](Thermal.luau).

Na [Breakwater](townResults.png) volgden eerst [pers III en daarna veld III](tier3.json), circa 1,51 en 2,55 seconden na terugkeer, dus 1,04 s tussen beide. Na de vorige aankoop waren er ongeveer 305 s aan actieve segmenten verstreken. De proef keerde de [eerdere koopvolgorde](Upgrade.luau) om via de [blauwe koopplek](Tier3.luau). Na afloop resteerden 31 Alloy, 12 Cells, 7 Modules en één Core. Het eerste [thermische voer](thermal.png) werd na 25,40 s gegeten.

### Duurzaamheid in Studio

Vier geverifieerde heropeningen met echte testopslag na Play-stop op 480, 2512 en tweemaal 3002 XP. De eerste herstelde twee producten en negen planten inclusief de herstartende opdracht. Bij de tweede kon de eerder vrijgespeelde Town via de gebiedskeuze worden gestart. Bij de derde waren [beide trappen III, level 19 en vijf producten](restored.png) behouden. Tijdens een [onderbroken aanval](interrupt.json) steeg Alloy van 31 naar 32. Na herladen bleef dat 32. Een Studio-hulpopdracht die over het moment van terugkeer liep, zette één keer de camera weer op Scriptable. Voor het vervolg is deze teruggezet op Custom. Er is geen test met een gepubliceerde productieserver gedaan.

In een [vervolgmeting](beyond.json) met de thermische route en stopgrens 3480 XP groeide Voltide in 25,94 s van level 19 naar [level 21 met 3496 XP](beyond.png). De hoogte stopte op 40,6 studs. De kracht bereikte 760 en de maximale HP 404. De DataStore bevatte na afloop level 21 en negen porties. Het tijdelijke Studio-attribuut ProgressTest is na de proef verwijderd. De gewone Studio-place laadt de afzonderlijke Studio-voorraad.

## Menselijke speeltest

Voor P-D03.1 zijn geen menselijke uitslagen beschikbaar. De eerdere menselijke terugkoppeling bij de opdracht betrof P-D02.2. Geef alleen de spelerskaart. Laat de speler zelf doelen ontdekken en stoppen wanneer die wil. Noteer tijd en aanleiding van dat moment.

| Observatie | Tijd en gedrag |
| --- | --- |
| Zoekt specifieke materialen | |
| Kiest bewust een upgrade | |
| Legt verband tussen vechten en voeren | |
| Keert vrijwillig terug naar Harborfields | |
| Merkt groei van kracht | |
| Voert door na Evolved | |
| Reageert op de opening van Breakwater | |
| Verandert tactiek in Town | |
| Speelt uit zichzelf verder | |
| Natuurlijk stopmoment en reden | |

Vraag per uitspraak een score van 1 (helemaal oneens) tot 5 (helemaal eens).

| Uitspraak | Score | Toelichting |
| --- | --- | --- |
| 1. Ik begrijp het verschil tussen planten en gevechtsbuit | | |
| 2. Ik weet waarom ik aanval | | |
| 3. Ik weet waarom ik planten verzamel | | |
| 4. De upgrades lonen | | |
| 5. Ik wil betere planten ontdekken | | |
| 6. Beter voer maken geeft voldoening | | |
| 7. Voltide ontwikkelen voelt zinvol | | |
| 8. Ik merk verschil in gevechtskracht | | |
| 9. Ik wil na Evolved doorgroeien | | |
| 10. Ik weet hoe ik Town open | | |
| 11. Town openen voelt als een prestatie | | |
| 12. Town verschilt duidelijk van Harborfields | | |
| 13. Town biedt een interessante uitdaging | | |
| 14. Ik wil geavanceerde materialen | | |
| 15. Ik begrijp waar die voor dienen | | |
| 16. Ik heb geregeld een duidelijk doel | | |
| 17. De voortgang voelt afwisselend genoeg | | |
| 18. Na Town wil ik doorgaan | | |
| 19. Ik ben benieuwd naar grotere steden | | |
| 20. Ik zou terugkomen om Voltide verder te ontwikkelen | | |

## Wijzigingen en grenzen

- Nieuwe code in `src/shared/Progression.luau`, `src/shared/Zones.luau` en `src/server/Profile.luau`.
- Gewijzigd onder `src/shared` zijn FeedingConfig, Biomass, RampageConfig en DefenseConfig.
- Gewijzigd onder `src/server` zijn Feeding.server, Processor, Facility, Field, Rampage.server, Destruction, Defense en RaidLoot.
- Gewijzigd onder `src/client` zijn Feeding.client, Rampage.client, RampageHUD, DefenseView, Village en Breakage.
- README.md en BACKLOG.md zijn bijgewerkt. In deze map staan PROGRESSION-ECONOMY.md, dit verslag, de Luau-proeven, JSON-metingen en Studio-schermbeelden.

De wereld gebruikt de bestaande met Resurface gemaakte Studs-variant en klonen van het veldblok. Resurface was niet als bedienbaar pluginvenster zichtbaar. Geen nieuwe meshes of wijzigingen aan de geïmporteerde vormen. De twee gevechtsgebieden worden lokaal opgebouwd. Eén actieve eigenaar per server. Eenmalige routes op de Studio-desktop zeggen weinig over mobiele bediening, slechte verbindingen, geheugengroei, massale gelijktijdige saves of menselijke moeilijkheid. F105, extra gebieden, onderzoek, monetisatie en multiplayer blijven buiten deze versie.

Voor P-D03.2 eerst de doelkeuze bij generatoren en Relays observeren. Test of mensen modules verzamelen via de mobiele verdediging en daardoor de labs overslaan. Vergelijk bij dezelfde XP beide gebieden, houd de uitgaven na de laatste pers bij en test verlies en afsluiten tijdens een aanval op een aparte gepubliceerde testomgeving. Beoordeel daarna de noodzaak van nieuwe toepassingen voor materiaaloverschotten.
