# P-D04 · Testverslag

Getest op 22 december 2026 in Roblox Studio op een Windows-desktop. Alles is gemeten in Studio, met de low-poly versie. Waar een controle alleen met de eerdere stenen versie is gedaan, staat dat erbij. Er is niets gepubliceerd.

## Kort

| Vraag | Uitkomst |
| --- | --- |
| Speelbaar van ei tot volledige basis | Ja, met een bot vanaf een lege opslag en zonder cadeaus, in 25:45 |
| Voortgang na opnieuw deelnemen | Gelijk, zonder herhaling van bouwmomenten |
| Automatische controles | 12 van 12 geslaagd |
| Scriptfouten tijdens de volledige speelbeurt | Geen |
| Schaaltest van Voltide | Geslaagd bij alle zeven gemeten groottes |
| Stille test met iemand die het spel niet kent | **Niet gedaan** |
| Echte telefoon, echte controller, twee clients | **Niet gedaan** |

## Speeltest vanaf een lege opslag

`Player.luau` speelt met de normale besturing: lopen, dezelfde verzoeken als de HUD, en in een aanval bewegen, aanvallen, ontwijken en vertrekken. De bot krijgt geen XP, credits of buit. Hij weet al wat hij moet doen, dus deze tijden zijn een ondergrens en **geen onboardingtijden van een mens**.

De server telt vanaf `PlayerReady`. De bot begon ongeveer 20 seconden later, dus trek die eraf voor de zuivere speeltijd.

| Eerste keer | Tijd | Sinds vorige |
| --- | --- | --- |
| Ei aangeraakt en uitgebroed | 20,4 s | 20,4 s |
| Plant geoogst | 26,0 s | 5,6 s |
| Processor gevuld | 30,1 s | 4,1 s |
| Voeding gemaakt | 33,0 s | 2,9 s |
| Kaiju gevoerd | 34,8 s | 1,8 s |
| Basis verbeterd (Bulk Storage) | 1:58 | 1:23 |
| Adult | 4:06 | 2:09 |
| Eerste aanval gestart | 4:15 | 0:08 |
| Eerste buit | 5:44 | 1:29 |
| Eerste upgrade met buit (processor II) | 6:22 | 0:38 |
| Evolved | 18:23 | 12:01 |

De basis groeide in deze beurt zo (klok van de bot):

| Tijd | Nieuw |
| --- | --- |
| 1:09 | Habitat II |
| 1:38 | Bulk Storage gekocht |
| 2:04 | Deck II |
| 3:47 | Grotere basis en habitat III |
| tot 5:49 | Gate, Loot Intake, Workshop en Hatchery II |
| 6:03 | Processor II gekocht, met Workshop II |
| 6:36 | Turbo Press gekocht |
| 7:07 | Veld II gekocht |
| 9:47 | Veld III gekocht, met Workshop III |
| 18:07 | Evolved-basis, habitat IV en Loot Intake II |
| 23:05 | Gate II |
| 25:08 | Laboratory |
| 25:45 | Processor III en Laboratory II, de basis is compleet |

Tijd per bezigheid: gevecht 50%, lopen 26%, wachten op voeding 13%, voeren 8%, oogsten 3%. De bot liep 5.462 studs, zat één keer kort vast en deed tien aanvallen, waaronder de eerste in Breakwater.

**Aangepast na deze beurt.** Tussen veld III en Evolved veranderde de basis ruim acht minuten niet. Loot Intake II komt daarom nu bij 1.400 XP in plaats van bij Evolved, en is in dat stuk het volgende doel op het scherm. Dit is los getest met een opgeslagen Adult: de kraan verscheen bij precies 1.400 XP, met de melding erbij. De volledige beurt is daarna niet opnieuw gespeeld.

![Loot Intake II met kraan, vanuit het automatische voerbeeld](shots/intake-crane.jpg)

De doelen uit de opdracht:

| Doel | Bot | Oordeel |
| --- | --- | --- |
| Eerste voeding binnen een minuut | 14,4 s na het uitbroeden | Gehaald door de bot |
| Volgende verbetering duidelijk binnen 90 s | Kaart met het doel na de eerste hap | Zichtbaar, begrip niet getest |
| Eerste verbetering na twee tot vijf minuten | 1:58, waarvan ongeveer 1:38 speeltijd | Iets sneller dan het doel; een mens doet er langer over |

Er zijn ook twee korte sessies met de hand in Studio geweest, zonder opzet of begeleiding. Van uitbroeden tot voeren duurde het daar 31 en 71 seconden. Dat is te weinig voor een conclusie.

## Gevonden en opgelost in de low-poly versie

| Probleem | Oplossing |
| --- | --- |
| Na het uitkomen rende de hatchling achter de rug van de speler weg en bleef het beeld op een lege broedplek staan | Hij blijft langer in het nest en het beeld draait met hem mee als de speler stilstaat |
| Op een telefoon stond de melding voor de kop van de hatchling | De melding staat vóór Adult hoger in beeld |
| De achterkant van het bord FEEDING DECK was leeg | Tekst op beide kanten, dunnere balk erachter |
| De zee rond de aanvalsgebieden was egaal felcyaan | Zee en lagune in de kleuren van het eiland |
| De basis bleef ruim acht minuten gelijk vóór Evolved | Loot Intake II bij 1.400 XP |
| Een paal van het Feeding Deck stond dicht voor de camera en verborg de speler helemaal. Ook muren, palmen en borden werden niet doorzichtig. | Alles wat de speler kan bedekken wordt nu op maat herkend en doorzichtig. Vanuit dezelfde camerastand nagemeten bij het Feeding Deck, de rest niet per onderdeel. |

## Regressie

`Checks.luau` op een verse server met de definitieve code, 12 van 12:

- Opslagformaat: omzetting van oude versies, optionele meetpunten, onbekende versie geweigerd
- Opslag: opnieuw proberen, sessieslot, veilig bij uitval tijdens een hap of kookbeurt
- Biologische en technische grondstoffen blijven gescheiden
- Het volgende doel is altijd iets waar de speler nu aan kan werken, ook rond 1.400 XP
- Een veld dat voorloopt op de processor vult de handen nooit met onbruikbare planten
- Moduletrappen gaan nooit terug
- Een nieuwe speler ziet geen gevecht, Workshop of onderzoek
- Alle pads blijven vrij, bij elke trap van elke module
- Geen vast onderdeel in de Kaiju op zijn voerplek
- Voerroute blijft compact
- Plots overlappen niet
- Gevecht: schilden, één afrekening per ronde, Relay-pantser, geen buit in de processor

Daarnaast in Play gecontroleerd:

| Onderdeel | Uitkomst |
| --- | --- |
| Opnieuw deelnemen | Bij 3.290 XP dezelfde basis, direct compleet. Bij 990 en 2.706 XP ook elke plotwaarde gelijk, gemeten met de stenen versie en dezelfde opslagcode |
| Dubbele aankoop | Twee verzoeken direct na elkaar gaven één trap en één afschrijving (stenen versie, zelfde aankoopcode) |
| Bereikbaarheid | Alle pads bereikbaar in alle zes fasen. Fase 3 tot en met 6 opnieuw gemeten met de definitieve code |
| Looproutes | Veld naar invoer 17 studs, invoer naar uitvoer 31, uitvoer naar voerdek 9, spawn naar voerdek 73, Gate naar Workshop 71 |
| In het water vallen | Terug bij de ingang met volle gezondheid |
| Uitwijkplekken bij het bouwen | Alle zes vrij en met vaste grond, gemeten op de startbasis |
| Aanval | Schade, buit, HUD, waarschuwing bij de Relay, uitslag en verlies met behoud van basisbuit werken |
| Eigendom | De server gebruikt alleen de sessie en het plot van wie het verzoek stuurt. Dat is in de code nagekeken, **niet met een tweede client** |

## Schaaltest

Volgens [KAIJU_SCALE.md](../KAIJU_SCALE.md), met de echte modellen.

| XP | Vorm | Hoogte × breedte × lengte in studs |
| --- | --- | --- |
| 480 | Adult | 15,1 × 10,8 × 21,1 |
| 1.699 | Adult | 25,6 × 18,3 × 35,7 |
| 1.700 | Evolved | 29,1 × 20,4 × 34,8 |
| 3.200 en 3.500 | Evolved | 40,6 × 28,5 × 48,5 |

- De groottes bij 479, 480, 1.699, 1.700, 3.199, 3.200 en 3.500 XP kloppen met de handleiding (S5).
- De grootste Voltide bleef in 45 seconden binnen 60 × 40 studs en kwam bij het brullen tot 47 studs hoog. In 30 seconden meten raakte hij geen enkel onderdeel van de basis.
- Terugkeer na een aanval werkt op volle grootte (S7).
- S1 tot en met S4 vragen andere soorten, die er nog niet zijn. S6 is niet apart getest.

## Prestaties

Gemeten met `Measure.luau`: vier vaste camerastanden, vier seconden per stand. Studio begrenst op 60 beelden per seconde.

| Situatie | Beeldtijd gem. / p95 | Tekenopdrachten | Driehoeken |
| --- | --- | --- | --- |
| Desktop, eigen basis en vier andere fasen | 16,7 / 17,9 ms | 61 tot 75 | 64.000 tot 127.000 |
| Gesimuleerde Galaxy A06, vijf volledige bases | 16,7 / 18,2 ms | 91 tot 151 | 101.000 tot 155.000 |
| Desktop, tijdens tien aanvallen | 16,5 (mediaan) / 18,1 ms | niet gemeten | niet gemeten |

- Deze metingen zijn van vóór de laatste wijziging aan het doorzichtig maken. Daarna is alleen een basis met een hatchling 15 seconden nagemeten op de desktop: gemiddeld 16,7 en p95 18,1 ms.
- De uitschieters in de aanvallen lagen op 36 tot 52 ms.
- De modules tellen 301 onderdelen op de startbasis, 545 op de gevechtsbasis en 763 op de volledige basis. Eiland en zee komen daar nog bij.
- Modellen gebruiken 5,1 MB geheugen en texturen 55,3 MB. Het totaal van 2,4 GB is inclusief Studio zelf.
- **Geen lek gevonden** in tien aanvallen met terugkeer. Het aantal objecten bleef per fase gelijk (1.372 tot 1.378 vóór Evolved, 1.538 tot 1.545 erna) en het geheugen bleef tussen 2.483 en 2.507 MB.
- De simulatie beperkt geheugen, streaming en beeldkwaliteit. De rekenkracht blijft die van de desktop. **De beeldtijd zegt dus niets over een echte telefoon.**
- Het meetplan uit hoofdstuk 27 van de art direction (drie keer 60 seconden per apparaat) is niet uitgevoerd.

## Telefoon en controller

Op de gesimuleerde Galaxy A06 (705 × 338, liggend) past de HUD zonder overlap bij de start, na het uitkomen en op de volledige basis.

| Start | Net uitgekomen | Het beeld volgt de hatchling |
| --- | --- | --- |
| ![Start](shots/phone-start.jpg) | ![Uitgekomen](shots/phone-hatched.jpg) | ![Volgen](shots/phone-follow.jpg) |

De controlleracties zijn alleen met de stenen versie getest, door ze vanuit een script te starten. Er was geen controller aangesloten.

## Beelden

Alle vier de fasen vanuit dezelfde camera ten opzichte van het plot. De beelden komen van de testbank, die elke fase met de echte modules opbouwt. HUD en andere plots zijn verborgen.

| Fase | Beeld |
| --- | --- |
| 1. Startbasis | ![Startbasis](shots/1-outpost.jpg) |
| 2. Na de eerste upgrades | ![Eerste upgrades](shots/2-first-upgrades.jpg) |
| 3. Klaar voor gevecht | ![Gevechtsbasis](shots/3-operations.jpg) |
| 4. Volledig | ![Volledige basis](shots/4-complete.jpg) |

Van bovenaf naast het referentiebeeld van de opdracht:

![Vergelijking met de referentie](shots/topdown-vs-reference.jpg)

Alle tien modules, de ingang en de vier uitbreidingskavels liggen op dezelfde plek als in de referentie. De stijl is anders, omdat de noppen en bouwstenen zijn vervallen.

Naast de beelden uit de art direction:

| Vergelijking | Beeld |
| --- | --- |
| Eerste beeld, voor (noppen) | ![Voor](shots/first-view-before.jpg) |
| Eerste beeld, na | ![Na](shots/first-view.jpg) |
| Eerste beeld naast `spawn.png` | ![Naast het concept](shots/first-view-vs-spawn.jpg) |
| Volledige basis naast de wereldplaat | ![Naast de wereldplaat](shots/complete-vs-world.jpg) |
| Voeren als Evolved | ![Voeren](shots/feeding-evolved.jpg) |
| Aanvalsgebied | ![Aanval](shots/attack-village.jpg) |

Zichtbare verschillen met de art direction:

- Er vliegen geen vogels en er zijn geen lichtbundels.
- Het ei is smaller dan in het concept, omdat de bestaande Voltide-modellen leidend zijn.
- De aanvalsgebieden hebben nog hun oude gebouwen. Alleen de noppen zijn weg en de zee is aangepast.

De overige afwijkingen, met reden, staan in [FACILITY.md](FACILITY.md#afwijkingen-van-de-art-direction-en-de-schaalhandleiding).

## Bekende beperkingen

- Bijna alle tijden komen van een bot. Hoe snel een nieuwe speler het begrijpt is onbekend.
- Na Evolved duurt het nog ongeveer vijf minuten tot Gate II.
- Het Laboratory is alleen een omgeving. Er is nog niets te onderzoeken.
- Direct na een grote uitbreiding kan de looproute een halve seconde verouderd zijn.
- Uitbreidingskavels aan de buitenrand zijn gemarkeerd, maar hebben nog geen module.
- Meetpunten gaan via AnalyticsService. Of ze goed in het dashboard komen, blijkt pas na publicatie.

## Resterend werk

1. Stille test met iemand die het spel niet kent, met de vijfsecondentest uit de art direction.
2. Test met minstens twee echte clients: elkaars basis zien, tegelijk upgraden en tegelijk aanvallen.
3. Test op een echte goedkope telefoon en met een echte controller, met het meetplan uit hoofdstuk 27.
4. Harborfields in de nieuwe stijl, daarna Breakwater.
5. Volledige onthullingen op de bestaande haakjes en cameraposities.
6. Onderzoek en vaardigheden voor het Laboratory.

## Testen herhalen

| Script | Waar | Doel |
| --- | --- | --- |
| `Checks.luau` | Server in Play, na een verse start | Automatische controles |
| `Player.luau` | Client in Play | Bot die vanaf een lege opslag speelt. Vervangen door [Core-Loop/Player.luau](../Core-Loop/Player.luau), die ook de vijf werelden kent |
| `Stages.server.luau` | Kopie als `src/server/_QA.server.luau`, met Workspace-attribuut `PreviewStages` | Fasen naast elkaar en bereikbaarheid |
| `Measure.luau` | Client in Play | Beeldtijd, tekenopdrachten en geheugen |

De eerste, tweede en vierde zijn losse scripts. Plak ze in de opdrachtregel, of zet er `return function()` en `end` omheen en laad ze als module. Zet het Workspace-attribuut `ProgressTest` op een nieuwe naam voor een lege opslag. Verwijder na afloop de attributen en de kopieën.
