# Voltide · herontwerp als kwaliteitsreferentie

Dit herontwerp is het antwoord op de art direction review (totaal 4,5/10, streefcijfer 8/10). Alleen Voltide is aangepast. De acht andere archetypen zijn daarna op dezelfde manier herontworpen, zie [hun beoordelingsblad](../Kaiju-Redesign/HERONTWERP.md).

**Status:** klaar om te beoordelen in Blender. Nog niet in het spel. De 3D artist heeft deze versie nog niet beoordeeld.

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
| Hatchling | 7,79 | 5,56 | 7,49 | 41 (37) | 3.534 |
| Adult | 20,96 | 15,47 | 33,55 | 57 (37) | 9.208 |
| Evolved | 35,90 | 24,88 | 45,27 | 61 (40) | 11.712 |

Maten in studs bij schaal 1. De grootst mogelijke Evolved wordt in de rusthouding van het spel 41,8 hoog, 29,8 breed en 52,7 lang. Dat past net binnen de grenzen van 42, 30 en 60.

Gecontroleerd in Blender: het bestand opent opnieuw, de rig volgt elke spelhouding, het exportbestand klopt met de onderdelenlijst, en armen en klauwen zijn links en rechts gelijk.

## Afwijkingen

- **Staart:** de review vraagt een langere staart. De Adult heeft die: 2 studs langer achter het draaipunt. Bij Evolved is de staart dikker, maar 4 studs korter dan bij de oude. Een langere staart steekt bij het draaien verder door gevels.
- **Ruimte bij aanvallen:** de grootste Evolved wordt bij de storm 46,5 breed en bij het uithalen voor de stamp 46,4 hoog. De grenzen gelden voor de rusthouding, maar straten en camera moeten dit aankunnen.
- **Draaien:** het verste punt van de grootste Evolved ligt in rust 28,5 studs van het draaipunt. Een straat van 45 breed heeft aan elke kant 22,5. Proef S3 en S4 worden daar dus waarschijnlijk weer afgekeurd. Dit is een berekening, geen test.
- **Kleuren:** het palet van de review is groener en donkerder dan dat in ArtTokens. Het spel kleurt elk lichaam opnieuw in `src/client/Looks.luau`, met een blauw palet dat Mantyx deelt. Zonder aanpassing daar ziet Voltide er in het spel uit als de linker kolom van de [kleurvarianten](herontwerp/kleurvarianten.jpg).
- **Aanvallen:** de stamp van de Adult, en de klauw, stamp en storm van Evolved, hebben eigen hoeken nodig. Met de oude hoeken zakken de klauwen door de grond. De nieuwe hoeken staan in `Voltide-Kaiju.json`.
- **Prestaties:** Adult en Evolved hebben ongeveer anderhalf keer zoveel losse meshes als nu. Dat is niet gemeten op een telefoon.
- **Ei:** ongewijzigd, omdat de uitkomstfilm de schalen bij naam uit elkaar haalt.

## Nog te doen na goedkeuring

1. Installeren in Studio, met een reservekopie van de huidige `VoltideForms`.
2. Bekijken in de basis en de steden, met de echte belichting en camera.
3. Schaalproeven S1 tot en met S7 uit KAIJU_SCALE.md opnieuw doen, ook met de aanvallen.
4. Reveals, voeren en prestaties op een goedkope telefoon testen.

De modellen worden gemaakt door `tools/kaiju-species/voltide.py`. `voltide_build.py` bewaart de bestanden, `render_all.sh Voltide design/Voltide/herontwerp` maakt de beelden.
