# Kaiju DNA · Testverslag

Uitwerking van [KAIJU_DNA.md](KAIJU_DNA.md). Getest op 23 december 2026 in Roblox Studio op een Windows-desktop, met eigen testopslag (`FYK_QA_…`). De place is opgeslagen en niet gepubliceerd.

## Uitslag

| Test | Uitslag | Kern |
| --- | --- | --- |
| Automatische controles genetica, met 1.000.000 Kaiju | **17 van 17 geslaagd** | 22,4 seconden, geen modellen geplaatst |
| Automatische controles basis (P-D04) | **14 van 14 geslaagd** | Voeren, facility-upgrades en opslag werken nog |
| Automatische controles kernlus | **13 van 13 geslaagd** | Elke bereikbare stand heeft een volgend doel |
| Vier spelers met saves van versie 3 | **Geslaagd** | Omzetting, eigendom en scheiding tussen spelers |
| Aanvallen met de echte servercode | **Geslaagd** | Een volgroeide categorie I haalt Breakwater 6 met een gemiddelde speler |
| 600 uur spelen in simulatie | **Geslaagd** | De eerste Titan komt even snel als voorheen |
| Playtest op beeld, desktop en gesimuleerde telefoon | **Geslaagd** | Profiel, Titan Log, reveals en testpaneel |
| Echte telefoon, controller en echte spelers | **Niet uitgevoerd** | |

De controles op de basis en de kernlus zijn aangepast waar ze naar oude genen keken. Ze testen nu zeldzaamheid en saveversie 4. Na het toevoegen van de basismodellen zijn alle drie de controles opnieuw geslaagd, het DNA daarbij met 200.000 Kaiju.

## Kansen: theorie en meting

1.000.000 Kaiju bij geluk 1. De uitgeschakelde mutaties zijn al uit de theorie gehaald.

| Zeldzaamheid | Theorie | Gemeten |
| --- | --- | --- |
| Common | 45,0000% | 44,9523% |
| Uncommon | 30,0000% | 30,0362% |
| Rare | 15,0000% | 15,0252% |
| Epic | 7,0000% | 6,9856% |
| Legendary | 2,5000% | 2,4955% |
| Mythical | 0,4500% | 0,4560% |
| Titan | 0,0500% | 0,0492% |

| Categorie, over alle zeldzaamheden | Theorie | Gemeten |
| --- | --- | --- |
| I | 31,9000% | 31,9405% |
| II | 36,1225% | 36,0598% |
| III | 23,3450% | 23,3644% |
| IV | 7,2525% | 7,2596% |
| V | 1,3800% | 1,3757% |

| Mutatie | Theorie | Gemeten |
| --- | --- | --- |
| None | 94,0930% | 94,0693% |
| Golden | 3,1364% | 3,1594% |
| Crystal | 2,6137% | 2,6132% |
| Cosmic | 0,1568% | 0,1581% |

| Herkomst | Theorie | Gemeten |
| --- | --- | --- |
| Elemental | 50% | 49,9314% |
| Abyssal | 30% | 30,0477% |
| Primordial | 20% | 20,0209% |

Soort, archetype en element zijn altijd Voltide, Reptilian en Electric. Er is nog geen andere soort.

De grootste afwijking in deze vier tabellen is 1,4 keer de normale spreiding. Binnen de losse zeldzaamheden was het hoogstens 2,4 keer. Dat past bij toeval. Zeer zeldzame combinaties zijn ook met een vaste seed getest: Titan met categorie V bij seed 8245, Cosmic bij 89 en een Common met Cosmic bij 448.

Alle uitvoer, ook bij geluk 5 en met een ondergrens: [checks-1000000.txt](results/checks-1000000.txt).

## Wat de controles bewijzen

| Onderwerp | Controle |
| --- | --- |
| Individu | 0 tweelingen in 20.000 Kaiju |
| Herhaalbaar | Dezelfde seed geeft dezelfde Kaiju. Nieuwe inhoud in één stap verschuift de andere stappen niet |
| Geen tweede loting | Uitbroeden, groeien, vertrekken en terugkomen veranderen niets |
| Dubbele verzoeken | Twee keer tikken, een crash en een falende opslag maken nooit twee Kaiju |
| Eigendom | Een andere speler kan een Kaiju niet gebruiken, en een save met een verkeerde eigenaar wordt geweigerd |
| Ontbrekende modellen | Een testsoort zonder modellen doet niet mee, de rest telt weer op tot 100% |
| Foute tabellen | Worden gevonden voordat iemand een ei krijgt |
| Oude saves | Niets kwijt en precies even sterk |
| Eerste ei | Past altijd bij de introductie |
| Grote verzameling | 500 Titans: save van 215 kB, opslaan kost 1,9 ms |

## Balans

| Kaiju | Gebied | Beginner wint | Gemiddelde speler wint |
| --- | --- | --- | --- |
| Volgroeid, van vóór de genetica | Breakwater 6 | 50% | 87% |
| Zwakste categorie I | Breakwater 6 | 12% | 81% |
| Eerste Kaiju, categorie II | Breakwater 6 | 75% | 93% |
| Categorie III | Breakwater 6 | 75% | 93% |
| Sterkste categorie V | Breakwater 12 | 62% | 100% |

Zestien gevechten per getal, dus de percentages zijn grof. De gevechten beginnen direct in het gebied. Wie Breakwater in mag, volgt uit de sterkste Kaiju die je bezit. De eerste Kaiju opent het altijd, uiterlijk bij 1.935 XP. Een zwakkere categorie I mag daarna ook mee. Alle uitvoer: [raids.txt](results/raids.txt).

De eerste Titan komt in simulatie na 55, 38 of 26 minuten voor een rustige, gemiddelde of fanatieke speler. Dat is gelijk gebleven. De helft van de gemiddelde spelers heeft een Legendary binnen 5 uur en een Titan-zeldzaamheid binnen 83 uur. Het volledige log van 28 vakjes kost meer dan 250 uur. Zie [long-game.txt](results/long-game.txt).

## Beeld

![Een Mythical met Golden mutatie als wachter](shots/guard-golden-mythical.jpg)

![Ei met Titan-zeldzaamheid](shots/egg-titan.jpg)

![Titan Log met 28 vakjes](shots/titan-log.jpg)

Verder: [geboorte van een Mythical met Crystal](shots/birth-crystal-mythical.jpg), [Cosmic Adult in een aanval](shots/attack-cosmic-adult.jpg), [profiel](shots/profile-phone.jpg) en [log](shots/titan-log-phone.jpg) op de gesimuleerde telefoon, [onmogelijke combinatie in het testpaneel](shots/test-panel-invalid.jpg).

## Tijdens het testen hersteld

- Bij het opslaan werd de seed van het volgende ei als ongeldig afgekeurd. De automatische controle vond dit voordat er een playtest was.
- Het testpaneel had een fout in de opbouw van het scherm.
- De letters op een bord bleven staan als het bord voor de camera doorzichtig werd. Toen alleen bij de meetborden hersteld, sinds de [Jimmy-test](../Jimmy-Test/JIMMY-TEST.md) bij alle borden.
- **Achteraf gevonden:** door dit systeem deed Skip in de films niets meer. Deze ronde testte dat niet. Hersteld bij de Jimmy-test.

Tijdens twee tests bleef het beeld na het inzetten seconden leeg. Dat kwam van het testgereedschap, dat de camera terugzette. Met echte toetsen en muis stond de stad binnen ongeveer een seconde in beeld.

## Niet getest

- **Echte spelers.** Of iemand de categorieën en het profiel begrijpt, is onbekend.
- **Echte telefoon en controller** voor het profiel en het Titan Log.
- **Een gepubliceerde server.** Dat het testpaneel daar verdwijnt, volgt uit de code en is niet live bekeken.
- **De bot van ei tot derde ei.** Die speelde alles met gewone bediening, maar is na het DNA niet opnieuw gedraaid. De losse stappen zijn wel getest.
- **De knop voor 1.000.000** in het paneel zelf. De knop voor 100.000 en dezelfde simulatie buiten het paneel werken wel.
- **Een tweede soort in het echte spel.** Alleen getest met een testsoort in de tabellen.

## Opnieuw draaien

Kopieer [Checks.luau](tests/Checks.luau) tijdelijk als `_DNA.luau` naar `src/server`, zet een naam in het Workspace-attribuut `ProgressTest`, start een playtest en roep op de server aan:

```luau
print(require(game.ServerScriptService.FeedYourKaijuServer._DNA)(1000000))
```

Haal daarna het bestand en het attribuut weer weg.
