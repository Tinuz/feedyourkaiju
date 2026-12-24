# Basismodellen

Negen lichamen, één per archetype, met een skelet en drie animaties: Idle, Walk en Attack. Een nieuwe soort begint bij een van deze modellen. Het zijn bouwstenen en nog geen soorten: uit gewone eieren komen alleen soorten met vier groeifasen, nu Voltide en Mantyx.

![De negen basismodellen](shots/nine.jpg)

Gemaakt in Blender volgens `ART_DIRECTION.md`: vlakke facetten, grote vormen, geen noppen, kleuren uit `ArtTokens.luau`. Elk silhouet is ook in één kleur te herkennen, zie [silhouetten](shots/silhouettes.jpg).

## Maten

H × B × L in studs. Eén factor schaalt het hele model, zoals `KAIJU_SCALE.md` vraagt.

| Archetype | Model | Eerste inzet | Volgroeid | Klasse | Driehoeken |
| --- | --- | --- | --- | --- | --- |
| Reptilian | 25,0 × 12,5 × 28,4 | ×1 | 41,2 × 20,6 × 46,9 | V | 1.570 |
| Mammalian | 17,6 × 16,8 × 17,7 | ×1 | 29,9 × 28,6 × 30,0 | III | 1.250 |
| Insectoid | 20,0 × 18,0 × 27,2 | ×0,95 | 29,0 × 26,1 × 39,4 | III | 1.244 |
| Aquatic | 13,4 × 19,0 × 36,9 | ×1 | 20,1 × 28,4 × 55,4 | I | 1.284 |
| Avian | 26,5 × 17,5 × 29,5 | ×0,9 | 30,5 × 20,1 × 34,0 | III | 2.096 |
| Crustacean | 15,2 × 20,0 × 32,9 | ×1 | 21,3 × 28,0 × 46,1 | I | 1.342 |
| Botanical | 27,0 × 18,0 × 18,1 | ×0,95 | 41,9 × 27,9 × 28,0 | V | 1.982 |
| Alien | 24,8 × 21,7 × 25,3 | ×0,95 | 33,7 × 29,5 × 34,4 | III | 1.306 |
| Biomechanical | 20,6 × 15,6 × 22,0 | ×1 | 34,0 × 25,7 × 36,3 | IV | 1.660 |

De klasse volgt de hoogte. Aquatic en Crustacean zijn laag, maar door hun lengte en breedte ogen ze zwaarder dan klasse I.

![Bij eerste inzet, met een speler ernaast](shots/line-up.jpg)

### Ruimte in beweging

Grootste breedte en hoogte tijdens de animatie, op volgroeide maat. Tip tot tip is de Avian 61 studs breed. De grens is 80.

| Archetype | Idle en lopen, B × H | Aanval, B × H | Draaistraal | Loopsnelheid bij ×1 | Klap na |
| --- | --- | --- | --- | --- | --- |
| Reptilian | 23,1 × 41,6 | 27,9 × 42,7 | 29,9 | 9,1 | 0,62 s |
| Mammalian | 32,5 × 29,8 | 36,7 × 37,4 | 19,6 | 8,3 | 0,76 s |
| Insectoid | 26,1 × 29,1 | 26,1 × 37,7 | 25,1 | 12,1 | 0,47 s |
| Aquatic | 30,8 × 20,1 | 32,2 × 20,4 | 31,2 | 8,1 | 0,56 s |
| Avian | 24,3 × 30,7 | 60,8 × 34,2 | 31,4 | 11,7 | 0,76 s |
| Crustacean | 28,1 × 21,3 | 31,4 × 31,8 | 26,9 | 8,9 | 0,76 s |
| Botanical | 30,8 × 42,2 | 46,8 × 42,8 | 27,6 | 4,7 | 0,72 s |
| Alien | 29,5 × 34,3 | 29,5 × 35,5 | 24,6 | 6,2 | 0,78 s |
| Biomechanical | 28,2 × 34,0 | 29,5 × 34,6 | 23,8 | 8,6 | 0,56 s |

De loopsnelheid is die waarbij de voeten niet schuiven. Speel Walk sneller of langzamer af als een soort een andere snelheid krijgt.

## Animaties

| Archetype | Aanval |
| --- | --- |
| Reptilian | Haalt uit, bijt en schudt |
| Mammalian | Richt zich op en slaat met beide vuisten |
| Insectoid | Zeisen kruislings omlaag |
| Aquatic | Schiet vooruit en draait met de prooi |
| Avian | Vleugelslag met een pik |
| Crustacean | Hamert met de grote schaar |
| Botanical | Zwiept met de ranken |
| Alien | Komt omhoog en steekt met beide tentakels |
| Biomechanical | Twee kanonschoten met terugslag |

Zie [Reptilian, Mammalian en Insectoid](shots/clips-1.jpg), [Aquatic, Avian en Crustacean](shots/clips-2.jpg), [Botanical, Alien en Biomechanical](shots/clips-3.jpg). Per model staat Idle bovenaan, dan Walk, dan Attack.

## Aanpassen aan een groeifase

De basis is het model bij de eerste inzet. Een jonge of oudere vorm maak je met `grow` in `tools/kaiju-base/bodies/<naam>.py`. Kop, poten, armen en staart krijgen elk een eigen factor. `extra` verandert alle hoorns, stekels en platen, elk vanaf hun eigen wortel. De voeten komen vanzelf weer op de grond en de drie animaties worden voor het nieuwe lichaam berekend.

```python
STAGES = {
    "Hatchling": dict(size=.42, extra=.4, Head=1.42, Arm=.86, Tail2=.85, Tail3=.8),
    "Evolved": dict(size=1.35, extra=1.45, Head=.94, Arm=1.12, Claw=1.2, Tail3=1.15),
}
```

Voor alle negen staan proeven klaar. Links jong, in het midden de basis, rechts Evolved. Dit zijn schetsen om op verder te werken, nog geen eindmodellen.

![Proeven voor andere groeifasen](shots/stages.jpg)

Dat past bij de schaalregel: binnen één vorm geldt één factor, en een andere lichaamsbouw is een nieuwe vorm.

**In Blender** opent `<Naam>.blend` met skelet en animaties. Wat een groeifase mag vervangen, staat apart in de collectie *Swappable*. Een volgende build overschrijft dit bestand. Sla eigen werk dus onder een andere naam op.

**Kleuren** hoeven niet in het model. Elk onderdeel heeft een rol, zoals Skin of Energy. `Looks.luau` kleurt daarmee elk basismodel in elke strain en mutatie.

![Basismodellen in bestaande strains en mutaties](shots/roblox-looks.jpg)

## In Roblox

| Wat | Waar |
| --- | --- |
| Modellen | `ServerStorage.KaijuBases`. Spelers downloaden ze pas als een soort ze gebruikt |
| Skelet, rollen en animaties | `src/server/Kaiju/Bases`, geschreven door `build.py` |
| Afspeler | `src/shared/Kaiju/Clips.luau`, met vloeiende overgang tussen animaties |
| Bekijken | Studio-playtest, toets **]**, knoppen onderin. Sluit het paneel daarna weer met **]** |

De opbouw is gelijk aan die van de Voltide-modellen: neus naar +Z, `Rig` met één klein onderdeel per gewricht en een `Motor6D` met de naam `Motor`.

## Van basismodel naar soort

Eén basis is al een soort: de Insectoid werd [Mantyx](../Kaiju-Species/MANTYX.md). Dat ontwerp in `tools/kaiju-species/mantyx.py` is het voorbeeld voor de volgende.

1. Kies een basis en ontwerp vier fasen met `grow` en eigen onderdelen.
2. Exporteer en installeer de vier modellen in `ReplicatedStorage`.
3. Voeg een rij toe aan `SpeciesRegistry`, met alleen elementen waarvoor aanvallen bestaan.
4. Zet de gemeten Adult en Evolved in `RampageConfig.Forms`. Meet `Radius` aan wat op de grond staat, en `Trunk` aan de romp als er straatmeubilair onderdoor past.
5. Maak een bewegingsmodule zoals `client/MantyxMotion.luau`. `client/Bodies.luau` legt uit wat daarin kan, en laadt de meshes vooraf.
6. Doe de schaalproeven S1 tot en met S7 uit `KAIJU_SCALE.md` in elk gebied.

## Bouwen en controleren

```sh
sh tools/kaiju-base/run.sh
```

Dat duurt ongeveer 15 seconden en bouwt alles in Blender op de achtergrond. De beelden maak je met `tools/kaiju-base/render.py`, het installatiescript is `tools/kaiju-base/install_bases.luau`.

| Controle | Uitslag |
| --- | --- |
| Maten binnen `KAIJU_SCALE.md`, eerste inzet en volgroeid | 9 van 9 |
| Voeten schuiven niet, animaties sluiten, geen gewricht slaat om | 9 van 9, plus 18 groeiproeven. Alleen bij de slag van de aap schuift een voet, met hoogstens 0,41 stud per seconde |
| `.glb` en `.blend` opnieuw ingelezen en vergeleken | 9 van 9, geen verschil |
| Gewrichten in Roblox tegenover Blender | 1.212 standen, grootste verschil 0,017 stud |
| Geïnstalleerde modellen compleet: meshes, gewrichten en rollen | 9 van 9 |
| Een basismodel alleen maakt nog geen soort: het komt niet uit een ei | geslaagd |

### In de Studio-place

De modellen zijn op 23 december 2026 geüpload als één privé-asset, `128518566700121`, en geïnstalleerd in `ServerStorage.KaijuBases`. Alle 484 meshes hebben de maat uit Blender. In een playtest liepen alle negen tegelijk, met 60 beelden per seconde op deze desktop. Idle en Attack zijn daar per model van begin tot eind doorgerekend en op het moment van de klap bekeken. Als doorlopende beweging zijn die twee met de echte modellen niet bekeken.

![De Reptilian loopt over het eiland](shots/game-island.jpg)

![Alle negen op het moment van de klap](shots/game-attack.jpg)

## Tijdens het testen hersteld

- Bij insect, krab en alien klapte een onderbeen soms een halve slag om. De controle zoekt daar nu naar.
- De terugslag van de kanonnen ontbrak in de Blender-bestanden.
- De knieën van de aap knakten tijdens het lopen. Zijn pas is korter gemaakt.
- Bij jonge vormen zweefden losse punten van kam en gewei.

## Afwijkingen en grenzen

- In beweging komen drie modellen op volle grootte buiten de rustmaat van 42 hoog en 30 breed, ook buiten hun aanval: Mammalian loopt 32,5 breed, Aquatic is 30,8 breed, Botanical 30,8 breed en 42,2 hoog. Bij aanvallen geldt dat voor Reptilian, Mammalian, Aquatic, Avian, Crustacean en Botanical. `KAIJU_SCALE.md` staat dat toe na een bewegingstest. Die is hier nog niet gedaan.
- De klappen van insect, zeebeest en krab gaan tot 0,24 stud door de grond, de voet van de alien tot 0,32.
- De krab heeft bewust één grotere schaar.
- Rennen, eten, draaien, schade en geluid zijn niet gemaakt. Gevraagd waren drie animaties.
- Niet getest: gevechten met deze lichamen, de schaalproeven S1 tot en met S7 en de snelheid op een echte telefoon.
