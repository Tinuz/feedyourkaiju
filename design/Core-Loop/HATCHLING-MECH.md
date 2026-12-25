# Opdracht: de trainingsmech voor de Hatchling

**Maak één kleine, vriendelijke boksrobot waar een jonge Kaiju tegen oefent, met skelet en zes animaties.**

> **Status op 25 december 2026: er staat een eerste versie in het spel.** Hij is eigen werk en volgt het ontwerp hieronder, maar is eenvoudiger dan de opdracht. Deze opdracht blijft geldig voor een mooiere versie. Alleen de Hatchling vecht nog tegen een mech. De mechs voor Adult en Evolved zijn vervallen, zie [het plan](VOEREN-TRAINEN-VERDIENEN.md#het-eerste-gevecht-de-mech).

| | Deze opdracht | Versie in het spel |
| --- | --- | --- |
| **Opkomst** | Uit een luik in de vloer | Valt uit de lucht en landt met een klap. Dat kan zonder gat in de Habitat |
| **Duur** | 30 seconden | Negen keer drukken, ongeveer 13 seconden |
| **Beweging** | Skelet en zes animaties | Zes losse delen die een script beweegt |
| **Losse platen** | Zes die aan zijn lijf zitten | Er vliegen gele plaatjes weg bij een klap, maar zijn lijf zelf blijft heel |
| **Meshes en driehoeken** | Hoogstens 24 en 6.000 | 6 en 2.136 |
| **Bestanden** | Eigen map `design/Trainingsmech` | [build_station.py](../../tools/facility-art/build_station.py) maakt hem |

**Vast** betekent: niet afwijken zonder overleg. **Voorstel** betekent: weet je iets beters, doe dat en schrijf op waarom.

## Wat gebeurt er in het spel?

De speler broedt een Kaiju uit en voert hem. Daarna gaat er een luik open en komt deze mech omhoog. Ze boksen 30 seconden op hun plek. De speler drukt op één knop en leert zo **slaan**. Bij rake klappen vliegen er platen van de mech af. Aan het eind valt hij uit en zakt hij terug voor reparatie.

De speler kan niet verliezen. De mech is gebouwd door zijn eigen basis: een sparringpartner, geen vijand.

![Zo ziet een training er ongeveer uit](schetsen/2-train.jpg)

> De schets laat alleen formaat, kleur en rol zien. De mech is daar nog hoekig en stijf. **Bij verschil geldt de tekst.**

## Het ontwerp

| | Eis | |
| --- | --- | --- |
| **Uitstraling** | Dapper en een beetje onhandig. Een kind moet hem aardig vinden en toch willen slaan | Vast |
| **Vorm** | Klein en rond: dikke romp, korte benen, kleine kop met vizier en antenne | Vast |
| **Handen** | Twee grote bokshandschoenen. Geen wapens | Vast |
| **Kern** | Eén ronde, gloeiende kern op de borst, in een donkere rand. Dat is het doelwit | Vast |
| **Gloed** | Alleen de kern gloeit. Het vizier blijft dof, anders is er geen duidelijk doelwit | Vast |
| **Stijl** | Cinematic Stylized Low-Poly: bewuste vlakken en afgeschuinde randen, geen noppen | Vast |
| **Silhouet** | Helemaal zwart ingevuld nog herkenbaar als bokser | Vast |

Lees eerst [ART_DIRECTION.md](../ART_DIRECTION.md) en [KAIJU_SCALE.md](../KAIJU_SCALE.md).

**Kleuren (voorstel).** Gebruik de namen uit [ArtTokens.luau](../../src/shared/ArtTokens.luau):

| Deel | Kleur |
| --- | --- |
| Romp en losse platen | Build `#FFB72E` |
| Gewrichten, voeten en de rand om de kern | Hull `#20364C` |
| Kop en armen | Ceramic `#F4EAD4` |
| Handschoenen | Ocean `#105896` |
| Kern | Charge `#28E4F2` |

Let op drie dingen:

- **Maak de handschoenen niet oranje.** Rond en oranje betekent in dit spel voer.
- **Blauw is ook de kleur van Voltide.** Kijk in de spelcamera of kern en handschoenen niet wegvallen tegen zijn lijf of de zee. Lukt dat niet, stel dan een andere kleur voor. Rood kan niet: dat is voor gevaar.
- **Hij mag niet op een legermech lijken.** Die zijn groen, grijs of ivoor, met een gele kern en echte wapens. Bekijk [de drie legermechs](../Leger/rondom-mechs.jpg).

## Maten

| | Studs | |
| --- | --- | --- |
| Hoogte, zonder antenne | 9 | Voorstel |
| Diepte van borst tot rug in rust, met handschoenen | hoogstens 5,5 | Vast, zie hieronder |
| Doorsnede als hij ingeklapt uit het luik komt | hoogstens 8 | Voorstel |

- **De Hatchling groeit tijdens het spel.** Bij de eerste training is hij ongeveer 8,4 studs hoog, op zijn grootst 12,9. De klap van de mech moet er bij beide goed uitzien. Maak de Kaiju nooit kleiner om het te laten passen.
- **Dit model wordt eerst ook vergroot gebruikt.** Tot de andere mechs er zijn, traint de Adult tegen een versie van 18 studs en de Evolved tegen een van 29. Bij de Evolved blijft er in de Habitat 18 studs over. Teruggerekend naar 9 studs hoog is dat 5,6. Vandaar de grens aan de diepte.
- **Bekijk hem daarom ook op 29 studs.** Hij mag dan niet leeg of kaal worden.
- Alleen Voltide is gemeten. Andere soorten kunnen langer of breder zijn.

## Skelet

**Vast:** hij kijkt naar +Z, y is omhoog, de voeten staan op y = 0 en 1 eenheid is 1 stud. In Blender zelf is dat neus naar −Y en Z omhoog. In rust staan alle gewrichten recht, zonder eigen draaiing.

**Vast:** gebruik de namen van de legermechs, dan kunnen animaties en scripts gedeeld worden. L is de kant van −X.

```
Base
└ Hips
  ├ LegL  → ShinL → FootL
  ├ LegR  → ShinR → FootR
  └ Chest
    ├ Head
    ├ Core
    ├ ArmL → ForeL
    └ ArmR → ForeR
```

De handschoenen zitten vast aan `ForeL` en `ForeR`. `Barrels` van de legermechs vervalt.

## Losse platen

- **Zes platen die eraf kunnen vliegen** (voorstel): twee op de borst, twee op de schouders, twee op de bovenbenen.
- Elke plaat is een eigen mesh en heet `Plate1` tot en met `Plate6`. Noteer bij elke plaat het gewricht waar hij aan vastzit.
- **Eronder moet hij ook af zijn.** Laat daar donkere techniek zien, geen gat.
- De platen dekken de kern nooit af.
- Het spel laat ze wegvliegen. Dat hoef je niet te animeren.

## Animaties

Er is geen loopanimatie nodig: ze vechten op hun plek. Alle tijden zijn een voorstel.

| Naam | Duur | Herhaalt | Wat je ziet |
| --- | --- | --- | --- |
| `Rise` | 1,5 s | nee | Van ingeklapt naar bokshouding. Tikt aan het eind zijn handschoenen tegen elkaar |
| `Idle` | 2 s | ja | Wiebelt, handschoenen omhoog, kern vrij in beeld |
| `Punch` | 2 s | nee | Haalt ver uit, slaat, herstelt. Raakt na 1,0 s |
| `Hit` | 0,4 s | nee | Kort achterover na een rake klap. Moet snel na elkaar kunnen |
| `Defeat` | 1,5 s | nee | Zakt door zijn knieën, hoofd omlaag. Grappig, niet zielig |
| `Sink` | 1,2 s | nee | Van die houding naar ingeklapt |

- **Uithalen, raken en herstellen zijn drie duidelijk verschillende houdingen** (vast). Een kind moet de klap zien aankomen.
- **De houdingen sluiten op elkaar aan** (vast): `Rise`, `Punch` en `Hit` eindigen in het begin van `Idle`. `Sink` begint waar `Defeat` stopt.
- **De voeten glijden niet** (vast), behalve tijdens `Rise` en `Sink`.
- Het spel beweegt hem door het luik omhoog en omlaag. In de animatie blijft `Base` op zijn plek (voorstel).

## Techniek

| | Grens | |
| --- | --- | --- |
| Meshes, met platen en kern | hoogstens 24 | Voorstel |
| Driehoeken | hoogstens 6.000 | Voorstel |
| Kleur | Eén klein kleurplaatje voor alles, behalve de kern | Voorstel |
| Kern | Losse mesh `Core`, zonder kleurplaatje, want het spel verandert zijn kleur | Vast |
| Herkomst | Alles zelf gemodelleerd. **Niets uit POLYGON of een andere gekochte kit** | Vast |

- De legermechs hebben 11.000 tot 18.000 driehoeken in 27 of 28 meshes. Deze is kleiner en moet op een telefoon draaien. De grenzen hierboven zijn nog niet op een telefoon gemeten.
- **Waarom geen kits?** Deze repository is openbaar en de kits mogen we niet verspreiden. Met alleen eigen werk mogen de modelbestanden wel in Git.

**Handige basis:** [kaijukit.py](../../tools/kaiju-base/kaijukit.py) maakt vormen, skelet en houdingen in Blender, en exporteert ze. In [moves.py](../../tools/army/moves.py) zie je hoe de animaties van de legermechs zijn opgebouwd. De scripts in `tools/army` draaien niet zonder de gekochte kits, dus gebruik ze alleen als voorbeeld. Met de hand modelleren in Blender mag ook. Lees in beide gevallen [KENNIS.md](../../KENNIS.md).

## Wat lever je op?

Zet alles in een nieuwe map `design/Trainingsmech`:

1. **Het Blender-bestand** met skelet en de zes animaties onder de namen hierboven.
2. **Een `.glb`** van hetzelfde model.
3. **Afbeeldingen:** rondom, zwart silhouet, zonder platen, en van elke animatie een paar momenten. Zie [dit voorbeeld van Voltide](../Voltide/herontwerp/bewegingen-hatchling.jpg).
4. **Schaalbeelden** naast de Hatchling van 8,4 en van 12,9 studs, en de versie van 29 studs naast de grootste Evolved. Voltide staat in [dit bestand](../Voltide/Voltide-Kaiju.blend).
5. **Een korte notitie** met de aantallen meshes en driehoeken, de plaats van de platen en wat je anders hebt gedaan.

## Wanneer is het goed?

- [ ] In zwart silhouet herken je meteen een bokser.
- [ ] Naast een legermech twijfelt niemand wie de vriend is.
- [ ] In de spelcamera zie je de kern en beide handschoenen, ook op het formaat van een telefoon.
- [ ] De klap raakt de Hatchling zichtbaar, op zijn kleinst en op zijn grootst.
- [ ] Zonder platen ziet hij er nog steeds af uit.
- [ ] Op 29 studs hoog past hij binnen 18 studs diepte.
- [ ] De animaties sluiten aan en de voeten glijden niet.
- [ ] Meshes en driehoeken blijven binnen de grens, of er staat bij waarom niet.
- [ ] Er zit niets uit een gekochte kit in.

Daarna volgt de belangrijkste test: **laat een paar kinderen het duel spelen.** Pas als zij nog een keer willen, maken we de volgende twee.

## Hoort hier niet bij

- Het luik in de vloer en de ring eromheen.
- De aanval van Voltide als Hatchling. Die is er nog niet.
- Het duel zelf: knop, treffers, krachtbalk en dollars.
- Geluid, vonken en rook.
- Uploaden naar Roblox en in het spel zetten. Doe dat niet zonder toestemming van de eigenaar.
