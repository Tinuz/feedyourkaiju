# De kernlus

Vroeger was het spel na 26 minuten klaar: Voltide volgroeid, alles gekocht, en voeding, credits en buit hadden geen doel meer. Nu is de eerste volgroeide Kaiju het begin.

```
AANVALLEN   jij kiest de stad             -> elementen, Alloy en dollars
   |        hoger dreigingsniveau         -> zeldzamer volgend ei
LADEN       energie van het eigen veld    -> hij groeit en wordt sterker
   |        plus een element uit de stad  -> vier keer zo snel, en bepaalt de strain
GROEIEN     ei > hatchling > Adult > Evolved > TITAN
   |
UITBREIDEN  werkplaats, daarna onderzoek  -> sterkere ladingen, sterkere Kaiju
   |
NIEUW EI    de Titan blijft, vecht mee en haalt materiaal voor het jong
   +--> terug naar AANVALLEN
```

Elke stap voedt de volgende. Niets valt weg: een nieuw ei voegt alleen iets toe. Basis, buit, dollars, onderzoek, dreigingsniveaus en Titans blijven.

Sinds 25 december 2026 laadt een Kaiju zich op in het **laadstation** en voert de speler niet meer met de hand. Waarom, met alle bedragen en keuzes, staat in [het plan](VOEREN-TRAINEN-VERDIENEN.md). Dit document beschrijft de rest van de lus.

Metingen, beelden en open punten staan in het [testverslag](TEST-REPORT.md).

![Vier strains in vijf afwerkingen](shots/looks.jpg)

## Wat de speler wanneer krijgt

De eerste ronde is bewust gelijk gebleven. Alles wat nieuw is, verschijnt pas als het iets doet.

| Moment | Nieuw |
| --- | --- |
| 100 groei | Het eerste gevecht, tegen een mech |
| Adult | De poort, de keuze van een element en de omzetter |
| Eerste aanval | Loot Intake, Workshop en rusten |
| Eerste aanval gewonnen | Dreigingsniveau 2, met een andere regel in het gevecht |
| Twee Workshop-upgrades | Laboratory met negen onderzoekslijnen |
| 3.200 groei en één gewonnen aanval | Titan Hatchery: de Kaiju wordt een Titan en er ligt een nieuw ei |
| Tweede ei | Dit ei is altijd minstens Uncommon. Meer Kaiju om mee aan te vallen, dus langer rusten per Kaiju |
| Weer thuis na een pauze | De Night Charger heeft energie klaargezet |

## Strain en zeldzaamheid

Elke Kaiju heeft een strain uit de elementen waarmee hij laadde, en een eigen DNA uit het ei. Vier strains maal zeven zeldzaamheden geeft 28 vakjes in het Titan Log. Alle regels van het DNA staan in [KAIJU_DNA.md](../Kaiju-DNA/KAIJU_DNA.md).

| Strain | Hoe | In gevecht |
| --- | --- | --- |
| Tide | vooral Volt | Bliksem laadt 40% sneller |
| Rift | vooral Slime | Klauw raakt alles vóór hem |
| Magma | vooral Lava | Slam laat brandende grond achter |
| Aurora | een echte mix: van elk element minstens een vijfde en van geen meer dan de helft | Geneest bij elk gesloopt gebouw |

De strain verandert hoe je vecht, nooit hoe sterk je bent. Elk element dat hij als jong of als Adult laadt, telt. Gewone energie telt niet. Bij Evolved ligt de strain vast. Wie nooit een element gebruikt, krijgt Tide.

| Uit het ei | Mogelijk | Doet |
| --- | --- | --- |
| Zeldzaamheid | Common tot Titan, 45% tot 0,05% bij geluk 1 | Maakt een hoge categorie en goede aanleg waarschijnlijker |
| Potentiële categorie | I tot V | Kracht van ×1 tot ×1,5 en maat, volledig bij 3.200 XP |
| Mutatie | Golden, Crystal of Cosmic, samen 6% | Alleen uiterlijk |

Het spel toont deze kansen zelf in het Titan Log. Geluk komt uit het hoogste dreigingsniveau dat je sinds het vorige ei versloeg, maal de Egg Incubator. Na negen eieren zonder Epic of beter is het tiende dat zeker. Eieren zijn niet te koop, met Robux noch met iets anders.

Dezelfde strain met dezelfde zeldzaamheid nog eens grootbrengen is niet voor niets: elke kopie geeft 4% kracht, tot tien keer. Elke nieuwe regel in het log geeft alle Kaiju 3% meer groei.

## Aanvallen zonder einde

Er zijn vijf gebieden: Harborfields, Willow Creek, Palmshore, Ironhaven en Nova Prime. Willow Creek vraagt 640 kracht: een gewone Voltide haalt dat als hij Evolved wordt. Elk volgend gebied opent als je de Guardian van het vorige één keer hebt verslagen. Zie [aanvalswerelden](../Attack-Worlds/ATTACK_WORLDS.md).

Versla de Guardian en vertrek veilig, dan opent het volgende niveau van dat gebied. Verlies kost niets: de opgeraapte buit blijft. Wie vastloopt, kiest een lager niveau.

- Per niveau: 35% meer leven en schade bij de vijand, 10% sterkere gebouwen, 20% meer dollars en Alloy en 10% meer elementen.
- In Palmshore, Ironhaven en Nova Prime is het leger vanaf het begin 1,5, 2,1 en 2,8 keer zo sterk. Buit en eiergeluk stijgen daar even hard mee (`Threat.even`). Zonder die regel was een hoog niveau in Willow Creek altijd de beste keuze geweest.
- Vanaf niveau 2 heeft elk niveau een andere regel, in vaste volgorde: Reinforced, Big Guns, Red Alert, Plated, Escort. Elke regel geeft 50% extra van één materiaal.
- Elk niveau toont een kracht. Daarbij wint een voorzichtige beginner ongeveer twee van de drie keer. Goed spelen wint ook ver daaronder.

Een gevecht tegen een passende tegenstander duurt op elk niveau ongeveer 70 seconden. Dat is gemeten met de echte servercode, zie [Raids.luau](Raids.luau).

## Onderzoek

Alles wordt betaald met dollars en Alloy uit aanvallen. Elementen kosten het nooit, want die zijn voor de Kaiju. Vijf lijnen hebben geen einde. De prijs stijgt met een macht van het niveau en niet met een vaste factor. Daardoor ligt er altijd een volgend niveau binnen bereik, ook na honderden uren.

| Lijn | Per niveau | Betaald met |
| --- | --- | --- |
| Stronger Charge | +8% groei van elke lading | dollars |
| Quick Rest (8) | +12% sneller uitgerust | dollars |
| Better Converter (2) | betere ruil in de omzetter | dollars, Alloy |
| Sharper Claws | +6% aanval | dollars, Alloy |
| Thicker Scales | +6% leven | dollars, Alloy |
| Salvage Crew | +8% dollars en Alloy bij veilig vertrek | dollars, Alloy |
| Egg Incubator | +4% geluk | dollars |
| Harvest Drone (6) | brengt planten naar de pers | dollars, Alloy |
| Night Charger (8) | +10 energie terwijl je weg bent | dollars |

## Waarom dit eerlijk blijft

- Geen straf voor wegblijven, geen reeks die breekt, geen teller die afloopt. De Night Charger vult tot een grens en wacht dan.
- Er is altijd een volgend doel. Een automatische controle loopt daarvoor alle bereikbare standen langs.
- Volgroeid blijft volgroeid: na 3.200 XP groeit geen Kaiju verder. Zijn DNA schuift die eindmaat hoogstens naar 0,82 tot 1,03 keer het grootste model, dus ART_DIRECTION en KAIJU_SCALE blijven gelden.
- Rust na een aanval is kort, loopt door terwijl je weg bent en is nooit te koop. Laden gaat intussen gewoon door.
- Dollars zijn nooit te koop met Robux.

## Nieuwe inhoud toevoegen

Tien jaar spelen vraagt ook tien jaar nieuwe inhoud. Daar is de code op gebouwd: een rij in een tabel is genoeg.

| Wat | Waar | Wat er verder nodig is |
| --- | --- | --- |
| Strain | `Lineage.Strains` | een element in `FeedingConfig.Elements` en `Resources`, een stad met dat element in `Zones.luau`, kleuren in `Looks.luau`, eventueel een eigenschap in `Rampage.server.luau` |
| Soort, mutatie of ei | zie [KAIJU_DNA.md](../Kaiju-DNA/KAIJU_DNA.md#inhoud-toevoegen) | modellen of een afwerking in `Looks.luau` |
| Lichaam voor een nieuwe soort | negen [basismodellen](../Kaiju-Base/BASE_MODELS.md) | vier groeifasen |
| Regel in een aanval | `Threat.Twists` | niets, als hij bestaande velden gebruikt |
| Gebied | `Zones.luau` en `Zones.Order` | rijen in `Threat.Rank`, `Threat.Tough` en `Threat.Power`, het leger in `Army.Zones`, en een plan in `tools/world-art` |
| Onderzoek | `Research.Tracks` | het effect zelf |

Bestaande namen nooit wijzigen: een save bewaart ze, bijvoorbeeld `Magma/Rare` in het log.

## Techniek

| Bestand | Taak |
| --- | --- |
| `shared/Lineage.luau` | strains, afwerkingen, geluk, eetlust, kopieën |
| `shared/Kaiju/`, `server/Kaiju/` | DNA van elke Kaiju, zie [KAIJU_DNA.md](../Kaiju-DNA/KAIJU_DNA.md) |
| `shared/Research.luau` | lijnen, prijzen, effecten |
| `shared/Threat.luau` | niveaus, regels, krachtgids |
| `shared/FeedingConfig.luau` | ladingen, elementen, omzetter, rust, het gevecht met de mech |
| `server/Feeding.server.luau` | planten, pers, laden, omzetten en opgroeien |
| `server/Dynasty.luau` | groei, nieuw ei, strain, vechter, rust, geluk, Night Charger |
| `client/Station.luau`, `client/Mech.luau` | licht en leiding van het station, het gevecht met de mech |
| `client/Portrait.luau` | portret van de eigen Kaiju, licht op bij elke lading |
| `client/Looks.luau` | kleuren per strain en afwerking op de bestaande modellen |
| `client/Titans.luau` | wachter in de lagune, Harvest Drone |
| `client/Panels.luau` | Laboratory en Titan Log |
| `client/Roster.luau` | wie mag vechten |

De server beslist alles. Een client vraagt een niveau, vechter, onderzoek, element of omzetting, en de server controleert plek, bezit, prijs en het niveau dat de speler zag. Dubbel tikken koopt dus nooit twee keer.

**Opslag.** Een save heeft versie 5. Oudere saves worden bij het laden omgezet, zonder verlies van Kaiju, Titans of voortgang.

## Afwijking van de art direction

Hoofdstuk 32 legt de kleuren van Voltide vast. Elk ei, elke hatchling en elke jonge Adult houdt die kleuren, afgezien van zijn mutatie. Pas als zijn elementen een andere strain opleveren, verkleurt hetzelfde model naar paars, oranje of groen. Anders ziet niemand wat jij hebt gemaakt. Vorm en animatie zijn gelijk gebleven.
