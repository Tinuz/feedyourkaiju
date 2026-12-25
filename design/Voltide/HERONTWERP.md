# Voltide · herontwerp als kwaliteitsreferentie

Dit herontwerp is het antwoord op de art direction review (totaal 4,5/10, streefcijfer 8/10). Alleen Voltide is aangepast. De acht andere archetypen zijn daarna op dezelfde manier herontworpen, zie [hun beoordelingsblad](../Kaiju-Redesign/HERONTWERP.md).

**Status:** het herontwerp zit in de place. De versie met losse benen en de [nieuwe loop](#lopen) is op 25 december 2026 als privémodel geüpload en in Studio getest. Op een telefoon is hij nog niet gemeten. De 3D artist heeft het herontwerp nog niet beoordeeld.

Open [Voltide-Kaiju.blend](Voltide-Kaiju.blend) en druk op de spatiebalk: brullen, klauwen, stampen en storm staan met markeringen op de tijdlijn.

## Drie wezens in plaats van drie maten

![Oud naast nieuw](herontwerp/oud-naast-nieuw.jpg)

Per rij: Hatchling, Adult, Evolved. Per hoek staat links de oude en rechts de nieuwe Voltide.

| | Hatchling | Adult | Evolved |
| --- | --- | --- | --- |
| Rol | Die wil ik verzorgen | Die wil ik besturen | Dat is mijn Kaiju |
| Bouw | Grote kop, ronde buik, korte poten | Diepe borst, lange nek, kleine kop | Schouders boven de kop, onderarmen dikker dan bovenarmen |
| Houding | Rechtop en nieuwsgierig | Voorover, klauwen klaar | Gehurkt, handen vlak boven de grond |
| Pantser | Geen, alleen zachte buikplooien | Volledig, één tot twee lagen | Drie lagen op de schouders, twee op heup en onderarm |
| Energie | Stippen en knoppen | Drie ribsneden, één kristalrij | Open kern in de borst, drie kristalrijen |
| Hoorns | Stompjes die al knikken | Twee bliksemhoorns uit de schedel | Vertakte kroon |
| Staart | Kort, met een lichtpluim | Lang, met één kristal | Zwaar, met een drietand |

Uniek kenmerk van de soort: een kam van kristal van de neus tot de staart, en hoorns met de knik van een bliksem.

Meer beelden: [Hatchling](herontwerp/rondom-hatchling.jpg), [Adult](herontwerp/rondom-adult.jpg), [Evolved](herontwerp/rondom-evolved.jpg), [gezichten](herontwerp/gezichten.jpg), [silhouetten](herontwerp/silhouetten.jpg), [camera van de aanval, nagebouwd in Blender](herontwerp/spelcamera.jpg), [schaal in de stad](herontwerp/stad.jpg), [kleurvarianten](herontwerp/kleurvarianten.jpg).
Bewegingen: [Hatchling](herontwerp/bewegingen-hatchling.jpg), [Adult](herontwerp/bewegingen-adult.jpg), [Evolved](herontwerp/bewegingen-evolved.jpg).

## Lopen

Sinds 25 december 2026 heeft elke fase losse bovenbenen, onderbenen en voeten, en een eigen loop. Daarvoor zaten de benen vast aan het lijf en schoof hij over de grond. Zijn uiterlijk is gelijk gebleven.

| | Hatchling | Adult | Evolved |
| --- | --- | --- | --- |
| Manier van lopen | Waggelt op twee poten | Jaagt op twee poten, kop stil | Sluipt op vier poten, vuisten op de grond |
| Eén volle pas, in studs | 3,0 | 14,3 | 20,8 |
| Meshes, was en is | 41 → 50 | 57 → 73 | 61 → 80 |
| Houdingen | [vel](herontwerp/lopen-hatchling.jpg) | [vel](herontwerp/lopen-adult.jpg) | [vel](herontwerp/lopen-evolved.jpg) |
| Filmpje | [film](herontwerp/lopen-hatchling.mp4) | [film](herontwerp/lopen-adult.mp4) | [film](herontwerp/lopen-evolved.mp4) |

[De test](tests/Walk.luau) rekent met de echte spelcode, in 25 richtingen. Een voet die staat, verschuift hooguit 0,24 studs per seconde bij een snelheid van 29. Het aantal driehoeken is bijna gelijk. De extra meshes zijn nog niet op een telefoon gemeten.

![Lopen in het spel](herontwerp/lopen-spel.jpg)

In het draaiende spel, gemeten met `tools/studio/play/feet.luau`:

| Waar | Een voet die staat, verschuift in 90% van de metingen hooguit |
| --- | --- |
| Hatchling thuis | 0,21 studs per seconde |
| Adult thuis | 0,45 |
| Evolved thuis, op zijn grootst | 0,06 |
| Adult in Nova Prime, rechtuit en tijdens aanvallen | 0,23 |
| Adult in Nova Prime, opzij kijkend | 0,95 |
| Evolved in Nova Prime, op zijn grootst, alle richtingen en tijdens aanvallen | 0,19 |

Tijdens het draaien op de plek is niet gemeten. De schaalproef in Palmshore en Ironhaven geeft met de nieuwe loop vrijwel dezelfde uitkomst als zonder: de grootste Evolved steekt daar in smalle straten tot 6,9 en 10,3 studs in gebouwen die nog staan.

## Beoordeling

De kolom "Eigen schatting" is van de maker (Claude) en telt niet als oordeel. De zwakste plek is volgens de maker de Adult recht van voren. De oude cijfers golden voor de hele collectie. De laatste kolom is voor de 3D artist.

| Onderdeel | Oud | Wat er is veranderd | Eigen schatting | 3D artist |
| --- | --- | --- | --- | --- |
| Herkenbaarheid archetype | 8 | Reptielensnuit, S-nek, zware staart, rugkam | 9 | |
| Consistentie stijl | 7 | Zelfde facetten, pantserranden en kristalvorm in alle fasen | 8,5 | |
| Onderscheidend vermogen | 6 | Kristalkam over de snuit, geknikte hoorns, open kern | 8 | |
| Anatomie | 4 | Borst-, schouder-, dij- en onderarmspieren, knokkels, enkels, ribben | 8 | |
| Kleurgebruik | 4 | Het voorgestelde palet, met licht en donker per vlak. Energie alleen in kern, sneden en kristaladers | 8 | |
| Detailniveau | 4 | Platen volgen het lichaam, klauwen zitten in de vingers, sneden volgen de ribben | 8 | |
| Evolutie tussen fasen | 3 | Drie eigen skeletverhoudingen, houdingen en silhouetten | 9 | |
| Massa en kracht | 3 | Kleinere kop, bredere schouders, zwaarder zwaartepunt | 8 | |
| Dreiging | 3 | Diepe ogen onder een pantserwenkbrauw, ongelijke tanden, lage kop | 8 | |
| Wow-factor | 3 | Evolved met kristalrug, kroon en kern | 8,5 | |

Vragen aan de 3D artist:

1. Is de Adult al dreigend genoeg, of moet hij verder weg van de Hatchling?
2. Het oog is amber, want het kleurregister van het spel vraagt een warm oog. Is dat goed, of liever cyaan?
3. Mag de staart van Evolved korter zijn dan die van de oude, zodat hij beter in de straten past?

## Maten en gewicht

| Fase | Hoogte | Breedte | Lengte | Losse meshes (oud) | Driehoeken |
| --- | --- | --- | --- | --- | --- |
| Hatchling | 7,79 | 5,56 | 7,49 | 50 (37) | 3.534 |
| Adult | 20,96 | 15,47 | 33,55 | 73 (37) | 9.208 |
| Evolved | 35,90 | 24,88 | 45,27 | 80 (40) | 11.712 |

Maten in studs bij schaal 1. De grootst mogelijke Evolved wordt in de rusthouding van het spel 41,8 hoog, 29,8 breed en 52,7 lang. Dat past net binnen de grenzen van 42, 30 en 60.

Gecontroleerd in Blender: het bestand opent opnieuw, de rig volgt elke spelhouding, het exportbestand klopt met de onderdelenlijst, en armen en klauwen zijn links en rechts gelijk.

## Afwijkingen

- **Staart:** de review vraagt een langere staart. De Adult heeft die: 2 studs langer achter het draaipunt. Bij Evolved is de staart dikker, maar 4 studs korter dan bij de oude. Een langere staart steekt bij het draaien verder door gevels.
- **Ruimte bij aanvallen:** de grootste Evolved wordt bij de storm 46,5 breed en bij het uithalen voor de stamp 46,4 hoog. De grenzen gelden voor de rusthouding, maar straten en camera moeten dit aankunnen.
- **Ruimte bij lopen:** de grootste Evolved is lopend 31,4 breed, 41,3 hoog en 54,8 lang. In rust is hij 29,8 breed. Per kant is dat 15,7. De krapste route, de Shopping street in Palmshore, heeft 16,1 vrij. De hoofdroutes vanaf 50 breed halen de regel van 1,5 × de breedte (47,1). De schaalproef staat onder [Lopen](#lopen).
- **Draaien:** het verste punt van de grootste Evolved ligt in rust 28,5 studs van het draaipunt. Een straat van 45 breed heeft aan elke kant 22,5. Proef S3 en S4 worden daar dus waarschijnlijk weer afgekeurd. Dit is een berekening, geen test.
- **Kleuren:** het palet van de review is groener en donkerder dan dat in ArtTokens. Het spel kleurt elk lichaam opnieuw in `src/client/Looks.luau`, met een blauw palet dat Mantyx deelt. Zonder aanpassing daar ziet Voltide er in het spel uit als de linker kolom van de [kleurvarianten](herontwerp/kleurvarianten.jpg).
- **Aanvallen:** de stamp van de Adult, en de klauw, stamp en storm van Evolved, hebben eigen hoeken nodig. Met de oude hoeken zakken de klauwen door de grond. De nieuwe hoeken staan in `Voltide-Kaiju.json`.
- **Prestaties:** Adult en Evolved hebben ongeveer twee keer zoveel losse meshes als de oude Voltide. Dat is niet gemeten op een telefoon.
- **Ei:** ongewijzigd, omdat de uitkomstfilm de schalen bij naam uit elkaar haalt.

## Nog te doen na goedkeuring

1. Installeren in Studio, met een reservekopie van de huidige `VoltideForms`.
2. Bekijken in de basis en de steden, met de echte belichting en camera.
3. Schaalproeven S1 tot en met S7 uit KAIJU_SCALE.md opnieuw doen, ook met de aanvallen.
4. Reveals, voeren en prestaties op een goedkope telefoon testen.

De modellen worden gemaakt door `tools/kaiju-species/voltide.py`. `voltide_build.py` bewaart de bestanden, `render_all.sh Voltide design/Voltide/herontwerp` maakt de beelden.
