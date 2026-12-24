# Het leger en de mechs

Wat er op de Kaiju afkomt als hij een dorp, stad of metropool aanvalt: soldaten, voertuigen, vliegtuigen en als laatste een mech.

**Status:** gemodelleerd, gerigd en geanimeerd in Blender. De modellen zijn nog niet in het spel: daar zijn de vijanden nog blokken. De effecten en geluiden zitten wel in het spel, ook met die blokken. De ragdolls zijn wel getest met de physics van Roblox, met blokken op de maat van de soldaten.

![De drie gevechten](strijd.jpg)

## Wie komt waar

| Gebied | Soldaten | Voertuigen | In de lucht | Mech |
| --- | --- | --- | --- | --- |
| **Dorp**, olijfgroen | Soldaat, raketsoldaat | Terreinwagen, tank | – | **Mk1**, bokser met één reuzenvuist en een draaiend kanon |
| **Stad**, leigrijs | Dezelfde als in het dorp | Zendwagen, raketwagen | Helikopter, straaljager | **Mk2**, vesting op vier poten met twee schouderkanonnen |
| **Metropool**, ivoorwit | Elitesoldaat | Zware tank | Gunship, drone | **Mk3**, ridder met gehoornde helm, vleugels en zwaard |

De oranje auto en het gele poppetje geven de maat van een gewone auto en een mens.

![Dorp](dorp.jpg)
![Stad](stad.jpg)
![Metropool](metropool.jpg)

**Rol in het spel.** Het spel kent nu vier soorten vijanden. Dit is mijn voorstel voor wie welke rol krijgt:

| Rol in het spel | Dorp | Stad | Metropool |
| --- | --- | --- | --- |
| `Light` (licht) | Terreinwagen | Terreinwagen | Drone |
| `Heavy` (zwaar) | Tank | Raketwagen | Zware tank |
| `Relay` (schild voor de rest) | – | Zendwagen | – |
| `Guardian` (eindbaas) | Mk1 | Mk2 | Mk3 |

Soldaten, helikopter, straaljager en gunship hebben nog geen rol. Het spel heeft nu ook alleen een dorp en een stad (`Village` en `Town` in `Zones.luau`). Een metropool bestaat daar nog niet.

**Kleur.** Alle lampen van het leger zijn amber. Cyaan blijft van Voltide en rood blijft van het gevaarvlak. Alleen de zendwagen heeft paars licht, want die is een apart doelwit. Elke mech heeft één gloeiende kern op de borst. Dat is een los onderdeel, zodat het spel hem van kleur kan laten veranderen.

## Mechs

![Mechs rondom](rondom-mechs.jpg)

| | Hoog | Breed | Lang | Lopen | Rennen | Schot raakt na | Slag raakt na |
| --- | --- | --- | --- | --- | --- | --- | --- |
| Mk1 | 17,5 | 22,5 | 16,0 | 5,0 | 10,4 | 1,8 s | 0,98 s |
| Mk2 | 26,0 | 28,3 | 30,2 | 5,7 | 16,7 | 1,8 s | 0,98 s |
| Mk3 | 37,0 | 33,4 | 37,5 met zwaard | 11,4 | 22,5 | 1,8 s | 0,98 s |

Maten in studs, snelheden in studs per seconde. Bij die snelheid schuiven de voeten niet. Speelt het spel een andere snelheid, versnel of vertraag dan de animatie mee. De eindbaas loopt in het spel nu 11 studs per seconde. Daar past `Run` van Mk1 en `Walk` van Mk3 bij. Mk2 zit ertussenin: `Run` op twee derde van de snelheid.

Elke mech heeft zeven animaties: `Idle`, `Walk`, `Run`, `Shot`, `Punch`, `Stagger` (open voor een aanval) en `Defeat`. De momenten van raken zijn gelijk aan de waarschuwingstijden die nu al in `DefenseConfig.luau` staan.

Per rij één animatie, in de volgorde hierboven: [Mk1](beweging-mk1.jpg), [Mk2](beweging-mk2.jpg), [Mk3](beweging-mk3.jpg).

![Mk3 in beweging](beweging-mk3.jpg)

## Soldaten

![Soldaten rondom](rondom-soldaten.jpg)

Elke soldaat is ongeveer 2 studs hoog en heeft `Idle`, `Walk`, `Run` en `Attack`. De handen blijven tijdens elke animatie aan het wapen.

| | Lopen | Rennen | Schot raakt na |
| --- | --- | --- | --- |
| Soldaat | 1,2 | 3,6 | 0,8 s |
| Raketsoldaat | 1,2 | 3,6 | 1,45 s |
| Elitesoldaat | 1,3 | 3,9 | 1,05 s |

Dat is natuurlijk voor iemand van 2 studs, maar traag naast de rest: de lichte vijand van nu rijdt 17 studs per seconde. Soldaten kunnen een Kaiju dus niet achtervolgen. Laat ze uit een voertuig stappen of ergens klaarstaan. Laat je ze sneller lopen, dan schuiven de voeten of trappelen ze.

Per rij één animatie: [soldaat](beweging-soldaat.jpg), [raketsoldaat](beweging-raketsoldaat.jpg), [elitesoldaat](beweging-elite.jpg).

![Soldaat in beweging](beweging-soldaat.jpg)

### Ragdoll

Een soldaat speelt gewoon zijn animaties, tot de Kaiju hem raakt. Dan neemt de physics het over: hij vliegt weg, zijn ledematen slingeren en zijn wapen valt los. Daarna kan hij weer opstaan.

![Opgenomen worpen](ragdoll.jpg)

Deze worpen zijn opgenomen in Roblox en hier met de echte soldaten getekend.

```lua
Ragdoll.prepare()                                      -- één keer, op de server
local soldier = Ragdoll.build(data, workspace, plek)   -- data: rig/Soldier.json
Ragdoll.fall(soldier, data, Vector3.new(0, 40, 60))    -- duw in studs per seconde
Ragdoll.rise(soldier, data, 0.6)                       -- weer overeind
```

`Ragdoll.build` maakt nu alleen onzichtbare blokken, één per gewricht. Na het uploaden moet elke mesh nog aan het blok met dezelfde naam worden vastgemaakt. Die koppeling is nog niet geschreven.

- **Je kunt hiermee:** soldaten wegvegen met de staart, omver blazen met een stamp, van een dak laten vallen of tegen een gevel gooien.
- **Zweven:** een weggeslagen soldaat voelt 40% van de zwaartekracht. Met de volle zwaartekracht lag hij al op de grond voordat je hem zag vliegen. Dit is één getal, `Ragdoll.Weight`.
- **Geen gewonden:** er is geen bloed of letsel te zien.

## Voertuigen en vliegtuigen

![Voertuigen rondom](rondom-voertuigen.jpg)
![Vliegtuigen rondom](rondom-vliegtuigen.jpg)

| | Hoog × breed × lang | Beweegt |
| --- | --- | --- |
| Terreinwagen | 3,3 × 3,0 × 5,8 | Schiet. Wielen en toren zijn los. |
| Tank | 2,9 × 3,8 × 9,6 | Schiet met terugslag. Toren en loop zijn los. |
| Zware tank | 4,5 × 6,9 × 12,5 | Schiet met terugslag. Toren en loop zijn los. |
| Zendwagen | 9,1 × 4,2 × 10,0 | De schotel draait. Bij een aanval klapt hij naar voren en schiet de antenne omhoog. |
| Raketwagen | 5,1 × 4,2 × 10,0 | Richt de buizen omhoog en vuurt. |
| Helikopter | 4,9 × 11,2 × 13,0 | De rotors draaien. |
| Straaljager | 3,0 × 15,3 × 14,0 | Geen animatie. Het spel laat hem vliegen. |
| Gunship | 5,8 × 17,5 × 19,0 | De motoren kantelen. |
| Drone | 1,6 × 2,8 × 4,6 | Geen animatie. Het spel laat hem vliegen. |

Rijden en vliegen zelf komt uit de code van het spel.

[In volledig zwart](silhouetten.jpg) staan alle vijftien naast elkaar.

## Effecten en geluid

Deze werken in het echte spel, voor de vier soorten vijanden die er nu zijn. Alle beelden zijn stilgezette momenten uit de spelcamera.

**Een treffer op de Kaiju**

![Treffers](effecten-treffers.jpg)

| Moment | Je ziet | Je hoort |
| --- | --- | --- |
| Schot | Vuur uit de loop, een lichtspoor en rook | Kanon, salvo, raket of energiestraal |
| Inslag | Vuurbal, vonken, stukken pantser, een gloeiende deuk die op het lichaam afkoelt en vonken van zijn eigen energie | Klap, metaal en een diepe dreun |
| Reactie | Hij wankelt weg van het schot, wordt teruggeduwd en staat heel even stil. Het beeld schokt en veert. | Een kreet van pijn, bij een zware klap een brul |
| Misser | Een fontein van aarde en een schroeiplek | Een doffe klap en vallend puin |
| Minder dan 30% leven | Een rookpluim en gloeiende vonken | Gegrom |

Hetzelfde bij de kleinste en de grootste Voltide en Mantyx die kunnen vechten, en bij een zwaargewonde Kaiju:

![Maten](effecten-maten.jpg)

**De mech**

![Mech](effecten-mech.jpg)

Hij valt uit de lucht en landt met een schokgolf. Zijn raketten vertrekken vóór het schot en komen precies op tijd aan. Zijn vuist slaat van dichtbij. Verslagen gaat hij in stappen kapot: zes kleine ontploffingen, één grote en dan de brul van de Kaiju.

**De Kaiju en het slagveld**

![Kaiju en slagveld](effecten-kaiju.jpg)

Zijn stappen dreunen en een stamp gooit stof en stenen op. Gebouwen storten hoorbaar in. Vijanden met weinig leven roken. Kapotte tanks ontploffen, branden uit en zakken weg. Een schild rimpelt waar het geraakt wordt. Vanaf het tweede alarmniveau (*Local Emergency*) loeit de sirene.

**Eerlijk blijven.** De server bepaalt schade, plek en tijd, net als voorheen. De effecten verplaatsen de Kaiju niet echt en verbergen het rode gevaarvlak niet. Tijdens een waarschuwing gaan de achtergrondgeluiden zachter.

**Rustige beelden.** Heeft een speler *Reduce Motion* aan, dan zijn er geen schokken, geen terugduwen, geen stilstand en geen flits.

**Met de echte server getest:** de mech en de zendwagen in twee aanvallen, met de grootste Voltide en een kleine Mantyx. Elke keer richten gaf één salvo, dat binnen 0,08 seconde van het schot insloeg. Geen kapotte vijand kwam terug.

**Gemeten op deze computer:** 60 beelden per seconde, ook in een storm van 14 salvo's van vijf vijanden. Nooit meer dan 240 effectonderdelen en 18 geluiden tegelijk. Op een aanraakscherm maakt het spel ongeveer de helft van de deeltjes.

**Nog te doen of te weten**
- **Luister zelf.** Moment en sterkte van elk geluid zijn gemeten, maar niemand heeft ze nog gehoord. Aanpassen kan per geluid in één regel van [Sound.luau](../../src/client/Battle/Sound.luau).
- **Geen telefoon getest.** Vooral de zwaarste momenten moeten daar bekeken worden.
- **Geen einde in beeld als de Kaiju verliest.** De server stopt de aanval dan meteen. Een val met slow motion vraagt een wijziging daar.
- **De vijftien nieuwe eenheden** hebben elk al een eigen recept in [Arms.luau](../../src/client/Battle/Arms.luau). Het spel gebruikt dat pas als de modellen erin zitten.

## Wat opvalt en wat nog moet

**Soldaten zijn klein in beeld.**

![Nagebouwde spelcamera](spelcamera.jpg)

Naast een Evolved is een soldaat ongeveer 12 van de 650 beeldpunten hoog. Op een telefoon zie je hem dan nauwelijks. Mogelijke oplossingen zijn groepjes van zes tot acht, zoeklichten en lichtspoorkogels. Groter maken kan ook, maar dan klopt de maat met auto's en deuren niet meer.

**Mk3 is te groot om te draaien in een straat van 45 breed.** Hij heeft in rust 26,7 studs nodig vanaf zijn draaipunt en tijdens de zwaardslag 36,9. De straat biedt 22,5. Laat hem op een plein verschijnen. Mk1 (17,7) en Mk2 (21,6) passen wel, maar Mk2 met minder dan een stud over. Dit is in Blender gemeten, niet in het spel getest.

**Het spel houdt te weinig ruimte vrij rond de eindbaas.** Het rekent nu met 4,5 studs (`Size` in `DefenseConfig.luau`). De mechs zijn veel breder en lopen dan door gevels heen. Dat getal moet omhoog als ze in het spel komen.

**Afwijkingen van de stijlgids en de maatgids**
- De stijlgids vraagt voor de eindbaas een hoog, centraal silhouet. Alleen Mk3 heeft dat. Mk1 en Mk2 zijn breder dan hoog, zodat de drie in zwart duidelijk verschillen.
- De terreinwagen is 5,8 lang. De maatgids noemt 4 tot 5 voor een gewone auto. Dit is een gepantserd voertuig.

**De modellen zijn zwaar.** De mechs hebben 11.000 tot 18.000 driehoeken in 27 of 28 onderdelen. Een soldaat heeft er ongeveer 1.600 in 14 of 15 onderdelen. Dat is niet gemeten op een telefoon. 24 ragdolls tegelijk haalden op deze computer 60 beelden per seconde, maar dat waren blokken.

**De stijl loopt op van nu naar sciencefiction.** Het dorp krijgt gewoon legermaterieel, de metropool futuristische toestellen. De straaljager in de stad is ook al futuristisch.

**Nog niet gedaan**
- De echte modellen in Studio bekijken. Daarvoor moeten ze eerst worden geüpload.
- Het spel aanpassen, zodat het deze modellen toont in plaats van blokken.
- Testen met het licht van het spel, de schaalproeven en een telefoon.

## Bestanden en licentie

De soldaten, bijna alle voertuigen en de mechs zijn opgebouwd uit onderdelen van de Synty-kits BattleRoyale, SciFi Space en Mech, met nieuwe verdeling, kleuren, wapens, gewrichten en animaties. De helikopter is helemaal zelf gemaakt.

**Deze repository is openbaar en die kits zijn gekocht.** De modellen (`.blend` en `.glb`) staan daarom niet in Git, maar alleen op de Mac van de eigenaar in `assets/upload/army`. In Git staan de scripts, de getallen en de beelden. Met de kits erbij bouwt één opdracht alles opnieuw:

```sh
KITS=<map met de POLYGON-kits> tools/army/all.sh
```

| Wat | Waar |
| --- | --- |
| Modellen met rig en animaties | `assets/upload/army/<Naam>.blend` en `.glb` (niet in Git) |
| Gewrichten, maten, animaties en ragdoll | [rig](rig/) |
| Ragdoll-code | [Ragdoll.luau](../../tools/army/Ragdoll.luau) |
| Ragdoll-test: 40 controles, allemaal geslaagd | [tests/Ragdoll.luau](tests/Ragdoll.luau) |
| Effecten en geluid in het spel | [src/client/Battle](../../src/client/Battle/) |
| Effecten fotograferen en testen: 19 controles, allemaal geslaagd | [battle.py](../../tools/studio/battle.py) |
| Echte aanvallen meten: 4 controles, allemaal geslaagd | [raid.py](../../tools/studio/raid.py) |
| Bouwen, controleren en fotograferen | [tools/army](../../tools/army/) |
