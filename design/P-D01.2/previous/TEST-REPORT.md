> Historische meting vóór de correctie. Zie het [actuele rapport](../TEST-REPORT.md).

# P-D01.2 · Van wachten naar verzamelen

## Spelen in de opgeslagen Studio-place

Open Feed Your Kaiju en kies **Play**. Beweeg naar turquoise en druk E. Haal de eerste portie op bij geel. Voer op turquoise met E of geef de hele stapel met F. Bij de eerste beet komen vier porties op het groene veld rechts beschikbaar. Loop eroverheen om ze mee te nemen. De machine blijft intussen produceren.

Op blauw koopt E een snellere pers, F extra opslag en R de industriële machine. Elke actie heeft een schermknop. Je kunt beide kleine verbeteringen ook na de grote upgrade kopen. Een sessie heeft één eigenaar. Respawnen is mogelijk, bij vertrek vervalt de voortgang.

## Wat de meting betekent

Eén geautomatiseerde speler in Studio Play, vanaf een nieuw ei. De stopwatch startte bij de eerste loopopdracht na het laden. De [testroute](StudioRoute.luau) staat buiten de Rojo-mappen. Ze loopt via Humanoid.MoveTo, gebruikt de gewone serververzoeken en krijgt geen extra XP, voer, productiesnelheid of credits. Ze kent de locaties van alle porties, kiest het dichtstbijzijnde velditem en levert ook losse porties direct in. De volgorde van aankopen is snelheid, opslag, tier 2. De klok is de verstreken speeltijd van de client. De resultaten gelden voor één route met willekeurige vondsten.

| Gebeurtenis | Gemeten | Ontwerprichting |
| --- | ---: | ---: |
| Uitbroeden bevestigd door de route | 0,8 s | 0–15 s |
| Eerste Raw opgehaald | 6,8 s | — |
| Eerste beet en veld beschikbaar | 8,4 s | 15–30 s |
| Eerste veldvondst, Overcharged | 9,5 s | veld 30–60 s, speciaal 45–75 s |
| Giant | 11,3 s | — |
| Eerste groeimelding bij 100 XP | 16,9 s | — |
| Snellere pers | 44,2 s | 60–120 s |
| Extra opslag | 73,5 s | — |
| Adult | 97,0 s | 120–210 s |
| [Industriële machine](industrial.png) | 198,5 s | 180–300 s |
| [Evolved](evolved.png) | 296,4 s | — |

De [meetlog](run.json) eindigt bij 1710 XP na 297,2 s. Binnen vijf minuten waren er **11 verschillende momenten** als we het ei, de drie voedselontdekkingen, de eerste hap, 100 XP, drie upgrades en twee vormwissels meetellen. De eerste drie taken vielen dicht op elkaar. De schaarse momenten later in de ronde verdienen aandacht.

| Activiteit | Seconden | Afbakening |
| --- | ---: | --- |
| Veld | 47,4 | Lopen naar beschikbare porties en oppakken |
| Machine | 57,3 | Lopen naar geel en ophalen |
| Voeren | 97,0 | Vanaf het verzoek tot de laatste beet en vrijgave |
| Wachten | 31,7 | Geen portie om in te leveren, wachten op de volgende controle |
| Overig | 63,8 | Onder meer uitbroeden, teruglopen en kopen |

Het wachten besloeg 10,7% van de route. Na tier 2 kwam er geen wachttijd meer bij. Het veld leverde 740 XP (43,3%), de band 970 XP (56,7%). De machine bleef dus waardevol. Er waren 242 veranderingen van gedrag, ongeveer 49 per minuut. Hierbij tellen ook de door de speler uitgelokte reacties mee. Zo waren er 69 overgangen naar voedselverwachting, 57 naar eten en 56 naar tevredenheid. Zelfstandig rondlopen kwam 15 keer voor, brullen en rusten elk 6 keer. Het grote aantal korte voerreeksen is een risico voor herhaling.

Een ontdekking telt zodra de client de eerste servermelding voor die soort ontvangt. De melding kan later in de wachtrij verschijnen. Een mijlpaal telt hier één keer, ook als na een hap zowel een bericht als een zichtbaar effect verschijnt.

## Implementatie en dekking

| Backlog | Werkende wijziging | Controle |
| --- | --- | --- |
| F59 | Twee stapels naast de heupen, korte beweging naar de avatar, worp vanaf de hand naar de bewegende kop. Een volgende hap start na 0,74 s. | Tijdens de deeltest vier veldporties opgepakt en achter elkaar gevoerd. In de beelden blijft de hatchling zichtbaar. |
| F66 | Vier vakken met variabele vindplaats. Per vak 23 s hergroei. De eerste ronde garandeert Giant en Overcharged. Daarna per vak 32% Giant, 9% Overcharged, anders Raw. | De productie liep tijdens de veldronde door. De server telt XP per herkomst bij consumptie. |
| F67 | De server kiest rust, rondkijken, lopen en brullen met wachttijden en variatie. | De toestandslog bevat alle vier. |
| F68 | Spelernabijheid, voedselverwachting, eten en tevredenheid sturen de aandacht. Een geaccepteerde worp heeft voorrang. | Alle vier gezien in de toestandslog. De test met geforceerde drukte in een losse gedragsmodule koos bij alle drie de leeftijden Eating met het voerpunt als doel. |
| F69 | Jong beweegt snel en nieuwsgierig. Adult loopt doelgerichter. De eindvorm maakt zwaardere passen, draait minder ver en brult vaker. | Modelwissels en verschillende bewegingsprofielen technisch gecontroleerd. De herkenbaarheid van de persoonlijkheid vraagt een menselijke beoordeling. |
| F70 | Raw 10 XP / 5 RC, Giant 20 / 10 met dubbele laag en band, Overcharged 30 / 15 met lichtgevende uitsteeksels. | Veldlabels, volgende portie, beetbeloning en speciale arm- en nekbeweging. |
| F71 | Per sessie één niet-blokkerende kennismaking per soort. | Drie verschillende ontdekkingen in de log. |
| F72 | Eerste beet opent het veld. De 100 XP-melding toont lengte. De speler ziet de volgende fase en beschikbare upgrades. | Meting van de afzonderlijke momenten bovenaan. |
| F73 | Voor 100 RC versnelt de pers van 5 naar 4 s of van 3 naar 2 s. Voor 75 RC groeit de bak met 10 plaatsen en hogere zijwanden. De processor kost 300 RC. | Zie de aankoopmomenten en regressiecontroles. |
| F74 | Hatched, Matured en Evolved blijven serverevents met speler, perceel en XP. Fasewissels veranderen model, houding, bewegingsprofiel en volgende groeidoel. | Faseovergangen in Play. Geen stad of gevecht vrijgegeven. |

[Beeld van het veld](gather.png) · [Adult met beide kleine upgrades](adult.png) · [Configuratie](../../../src/shared/FeedingConfig.luau)

## Balans en risico's

De eerste actieve deeltest leverde al 100 XP op na de eerste machinehap en één veldronde. Daarom is Adult verschoven van 400 naar 480 XP. Evolved blijft op 1700 XP en de maximale hoogte blijft circa 40,6 studs bij 3200 XP. De eerste veldproef had 28 s hergroei. In de meetronde is dat 23 s om lege rondes te verkorten. De machine behoudt haar oude basisritme. De veldopbrengst hangt af van geluk en routekeuze.

De snelste route ontdekt twee speciale soorten kort na elkaar. Dat kan de waarde van de tweede vondst minder duidelijk maken. Doorlopend kleine porties afleveren kan ook weer routine worden. Extra opslag loont vooral wanneer iemand enkele rondes wegblijft bij de band. Na de laatste aankoop ontbreekt opnieuw een besteding voor credits. De meting bewijst geen speelplezier of retentie.

## Regressie en grenzen

- Op afstand ophalen leverde geen voer op. Een aankoop met 40 RC voor opslag van 75 RC mislukte. Na drie herhaalde aankopen bleef het saldo 380 RC. Bij de industriële machine bleven een interval van 2 s en 30 plaatsen actief.
- Tien snelle losse ophaalverzoeken leverden samen één portie op. De volgende batch vulde aan tot tien. Tien snelle voerverzoeken verbruikten één portie. De stand ging van 1710 naar 1720 XP en van 380 naar 385 RC. Na een geforceerde respawn telden de serverstapel en de fysieke stapel beide negen porties. Beide kleine upgrades, tier 2, XP en RC bleven behouden.
- Na de meetronde is de achterwand 18 studs verplaatst om de staart ruimte te geven. De loopruimte, draaihoek en het cameramiddelpunt houden rekening met grotere vormen. Dezelfde vier geïmporteerde modellen zijn aanwezig. Het veld gebruikt de via Resurface toegepaste Studs-variant. De opslagwanden gebruiken een kopie van dezelfde tegel.
- Na deze aanpassingen is het begin van de lus opnieuw gespeeld tot 100 XP, waarvan 90 uit het veld. De volledige tijdmeting is van vóór de ruimtelijke correcties. De [controle op maximale lengte](size-preview.png) gebruikte daarna alleen lokaal op de testclient de eindvorm met 3200 XP. Dit is geen gemeten speeltijd. De serverprogressie bleef ongewijzigd.
- Luau-controles verifieerden de drempels 479/480 en 1699/1700, stijgende hoogte tot 3200 XP en het plafond tot 4000 XP in stappen van tien. De controle van de laterale positie vond eerst een kleine overschrijding bij maximale groei. Na correctie vielen alle middelpunten binnen de berekende grenzen. De acht configuraties van tier, snelheid en opslag gaven de verwachte intervallen en capaciteiten. De Rojo-build slaagde.
- De benen van iedere vorm zijn per materiaal in gedeelde meshes gegroepeerd. De pas gebruikt verplaatsing, kanteling, gewichtsverdeling en arm- en staartbeweging. Onafhankelijke voetplaatsing ontbreekt. De mondpositie volgt de getransformeerde kop met een geschaalde offset. Botsingsvrijheid van alle bewegende uitsteeksels is niet voor iedere houding aangetoond.
- De server bewaakt voorraad, nabijheid, eigendom, prijzen en beloningen en deelt de bewegingsdoelen. De precieze animatie wordt lokaal berekend. Apparaten met aanraking, hoge latency, meerdere spelers, sessies langer dan tien minuten en het volledig vullen van de nieuwe bak van 30 zijn niet afzonderlijk getest.

## Menselijke hertest

Laat een nieuwe speler zonder uitleg starten. Noteer wanneer die het veld zelf vindt, hoeveel losse rondjes die loopt en welke upgrade die kiest. Vraag na de eerste bijzondere vondst hoeveel die waard is. Vraag na Adult wat er aan Voltide veranderde. Geef na twee en na tien minuten uitdrukkelijk ruimte om te stoppen en noteer de reden. Leg geen minimale speeltijd op.

| Beleving | Eerste menselijke test | Doel hertest |
| --- | ---: | ---: |
| Verzamelen en gooien, elk apart | 2/5 | 4/5 |
| Reactie en eten, elk apart | 3/5 | 4/5 |
| Groei | 4/5 | ≥4/5 |
| Gehechtheid | 2/5 | 4/5 |
| Motivatie om te upgraden | 5/5 | 5/5 |
| Ontdekking | Niet beoordeeld | 4/5 |
| Wachttijd en doorspelen, elk apart | 1/5 | 4/5 |

Er zijn nog geen nieuwe menselijke scores.
