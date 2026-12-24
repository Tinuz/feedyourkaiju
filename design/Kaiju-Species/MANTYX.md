# Mantyx · de eerste extra soort (FYK-17)

Mantyx is een stormbidsprinkhaan van het archetype Insectoid: zes poten, twee zeisen en bliksem uit de staart. Het is de tweede soort die uit een ei kan komen. Het eerste ei van een nieuwe speler blijft Voltide.

![De vier groeifasen op ware grootte](shots/fasen.jpg)

![Evolved van vier kanten](shots/evolved-rondom.jpg)

| | |
| --- | --- |
| Kans | 37,5% van de gewone eieren, tegenover 62,5% Voltide (gewicht 60 en 100) |
| Archetype | Insectoid |
| Herkomst | Primordial 45, Elemental 35, Bioengineered 20 |
| Element | alleen Electric, want daarvoor bestaan aanvallen |
| Kracht | per groeistap gelijk aan Voltide, dus de stad opent op hetzelfde moment |
| Eigen spel | breder en lager. Loopt over auto's, lantaarns en hekken heen, maar past minder snel tussen huizen door |

## Maten

Hoogte × breedte × lengte in studs, in rust. De genetische lengte (0,82 tot 1,03) telt mee.

| Fase | Schaal 1 | Kleinst | Grootst | Botsstraal |
| --- | --- | --- | --- | --- |
| Ei | 6,4 × 4,8 × 4,8 | | | |
| Hatchling | 8,2 × 7,9 × 10,5 | 6,5 × 6,3 × 8,4 | 13,5 × 13,0 × 17,3 | |
| Adult | 20,0 × 18,0 × 27,2 | 15,4 × 13,9 × 20,9 | 24,5 × 22,1 × 33,4 | 8,6 |
| Evolved | 28,9 × 24,1 × 37,4 | 23,7 × 19,8 × 30,7 | 34,3 × 28,6 × 44,4 | 11 |

De kleinste Evolved is een ondergrens. In het spel begint de kleinste op ongeveer 28 studs, omdat de aanleg pas later meetelt.

Tijdens lopen op volle grootte: `W_pass` 28,6, `H_pass` 34,4, `R_turn` 24,6, bewegingsdiameter 26,1. In een aanval reikt hij tot 42,0 hoog.

**Botsstraal.** Bij Voltide volgt die straal de romp, waardoor armen en staart door muren steken. Bij Mantyx volgt hij de poten, omdat die op de grond staan. Klein straatmeubilair houdt alleen de romp tegen (`Trunk` in `RampageConfig`).

## Schaalproeven

Uitgevoerd op 23 december 2026 in Studio op een desktop, met HUD, lens 62°, beeld 1920 × 892. De proefbaan staat in [tests](tests/). De kleinste vorm is Adult op 480 XP, de grootste Evolved op 3.200 XP met de hoogste lengte-aanleg (schaal 1,184, hoogte 34,2).

Hoe diep iets in een muur steekt, is gemeten op de hoeken van de doos om elk onderdeel. Dat valt iets te hoog uit.

| Proef | Uitslag | Gemeten |
| --- | --- | --- |
| S1 · Klein | geslaagd | Kleinste Adult speelde een hele ronde Harborfields. Kop, verkeer en buit zijn los leesbaar |
| S2 · Hoog, poort | geslaagd | Poort van 40 × 50, grootste en kleinste vorm: niets raakt de wand, vooruit en achteruit |
| S2 · Hoog, brug | niet getest | Er staat nog in geen enkel gebied een brug |
| S3 · Lang | afgekeurd op een straat van 45 | Achteruitlopen gaat vrij. Bij omkeren midden op straat steekt de staartpunt 1,4 in de gevel. Een lichaam van 56 tot 60 lang is niet getest, want dat bestaat nog niet als soort |
| S4 · Breed | afgekeurd op een straat van 45 | Schouders vrij. In de hoek van 90° raakt een voorpoot de binnenhoek 0,6. Keert hij om vlak bij die hoek, dan komt een achterpoot 4,0 in de gevel |
| S5 · Groeistappen | geslaagd | Alle maten binnen de band op 480, 1.699, 1.700, 3.199, 3.200 en 3.500 XP. Op 479 is hij nog een Hatchling. 3.200 en 3.500 zijn gelijk |
| S6 · Te krap | geslaagd | Opening van 18: de grootste Mantyx komt er niet door, ook niet schuin duwend. Een voorpoot steekt dan 3,7 in de rand. De kleinste Adult is 13,9 breed en past er echt door |
| S7 · Terugkeer | geslaagd | Na een ronde in dorp en stad kloppen soort, fase en maat. De camera is 0,2 s na een ronde in het dorp weer de gewone spelerscamera, met dezelfde lens en afstand als ervoor |

![Kleinste Adult in Harborfields](shots/s1-dorp-klein.jpg)

![Grootste Evolved in Breakwater](shots/stad-groot.jpg)

![Draai van 90 graden in een straat van 45](shots/s4-draai-90.jpg)

![Omkeren in een straat van 45, van boven](shots/s3-draai-boven.jpg)

![De opening van 18 is te krap](shots/s6-opening-18.jpg)

## Afwijkingen van de richtlijnen

- **Draaien op een straat van 45 (S3 en S4).** De staart heeft 49 studs vrije ruimte nodig, met marge 53. Leg in nieuwe gebieden een draaiplek aan of maak de straat 54 breed.
- **Poten bij een muur (S4 en S6).** Loopt hij recht tegen een gevel, dan steken voorpoot of zeis er enkele studs in. De botsing is één cirkel en het lijf is langer dan breed.
- **Voltide voldoet niet aan S3, S4 en S6.** In dezelfde straat steekt zijn staart bijna 10 studs door de gevel. De opening van 18 loopt hij gewoon door, met de staart 3,9 in de wand. Dat was al zo en is hier niet veranderd.
- **Eindmaat.** De gids noemt 24 × 24 × 32 als voorbeeld voor een insectachtig dier. Mantyx is groter, zodat hij naast Voltide niet klein oogt. Hij blijft binnen de band.
- **Niet getest:** telefoon, controller, trage verbinding, meer spelers tegelijk, de straat na instorting en de modellen laden met een lege cache. De HUD op mobiel is dus ook niet bekeken.
- **Zwaarder om te tekenen.** 66 tot 69 meshes per lichaam, tegen 37 tot 40 bij Voltide. Meet dit op een goedkope telefoon.

## In het spel

![Uitkomen](shots/reveal-geboorte.jpg)

![Adult worden](shots/reveal-adult.jpg)

![Evolved als Tide, Magma, Rift en Aurora](shots/reveal-evolved.jpg)

![Voeren op volle grootte](shots/voeren-groot.jpg)

![Zeis, stampring en bliksem](shots/aanvallen.jpg)

![Als Titan-wachter en in het keuzescherm](shots/titan.jpg)

| Controle | Uitslag |
| --- | --- |
| Maten, voeten, animatielussen en gewrichten in Blender | alles geslaagd |
| Bestaande controles: DNA, kernlus, basis, eerste minuten | alles geslaagd |
| Vechtwaarden van Voltide voor en na de splitsing, 22 meetpunten | gelijk |
| Hele ronde met bot, Harborfields op 480 XP | bewaker verslagen, 17 gebouwen, veilig terug in 75 s |
| Hele ronde met bot, Breakwater op 3.200 XP | bewaker verslagen, 35 gebouwen, veilig terug in 65 s |
| Simulatie, 24 gevechten per rij, zes situaties | op vijf rijen 23 of 24 gewonnen, tegen 24 bij Voltide. Op de zwaarste rij allebei 7 |
| Lijf door muren of decor thuis, 14 s per maat | niets gevonden, met een proefmeting die wel raak was |
| Meshes bij de eerste keer in beeld | compleet vanaf het eerste beeld, maar Studio had ze al eens geladen |

Tijdens het testen bleek dat de Evolved-film van elke gewone of Uncommon Kaiju meteen afbrak, ook bij Voltide. Die fout bestond al en is hersteld in `Reveal/init.luau`. Ook hersteld: met de derde verwerker verscheen de melding over nieuw voedsel niet (`Feeding.client.luau`). Beide fouten zitten nog in de gepubliceerde versie 27.

## Bouwen

```sh
/Applications/Blender.app/Contents/MacOS/Blender --background --factory-startup --python tools/kaiju-species/build.py -- Mantyx
```

| Onderdeel | Plek |
| --- | --- |
| Ontwerp, bouw, beelden, installatie | `tools/kaiju-species/` |
| Model, manifest en maten | [Mantyx/](Mantyx/) |
| Animaties en eigen aanvallen | `src/shared/Kaiju/Motion/Mantyx/` en `src/client/MantyxMotion.luau` |
| Modellen in de place | `ReplicatedStorage.MantyxForms`, uit privé-asset `130351460846998` |

De modellen staan in versie 29 van de place. Die is bewaard en nog niet gepubliceerd. Ontbreekt `MantyxForms`, dan komt Mantyx niet uit een ei en meldt de server dat.
