# Aanvalswerelden

Vijf werelden volgens hoofdstuk 15 tot en met 19 van `ART_DIRECTION.md`, van dorp tot metropool. Ze staan in een eigen place, los van de game: `worlds/KaijuWorlds.rbxl`. De game gebruikt ze nog niet.

![De vijf werelden als Blender-voorbeeld](preview/five-worlds.jpg)

| Wereld | Zone-ID | Wat je herkent | Beeld uit Studio |
| --- | --- | --- | --- |
| Harborfields Village | `Village` | Rode schuur, windmolen, korenvelden, vissershaven | [start](studio/village-key.jpg) · [met Kaiju](studio/village-kaiju.jpg) |
| Willow Creek Town | `Town` | Veranda's, rivier, klokkentoren, rode watertoren | [start](studio/town-key.jpg) · [met Kaiju](studio/town-kaiju-bridge.jpg) · [avond](studio/town-dusk.jpg) |
| Palmshore City | `Palmshore` | Boulevard, art-decohotels, strand, reuzenrad op de pier | [start](studio/palmshore-key.jpg) · [boulevard](studio/palmshore-kaiju-boulevard.jpg) · [strand](studio/palmshore-kaiju-beach.jpg) · [winkelstraat](studio/palmshore-kaiju-shops.jpg) |
| Ironhaven City | `Ironhaven` | Baksteen, gele trein op het viaduct, kranen, rode hangbrug | [start](studio/ironhaven-key.jpg) · [onder het viaduct](studio/ironhaven-kaiju-viaduct.jpg) |
| Nova Prime Metropolis | `NovaPrime` | Gespleten toren met amberkleurige kern, twee treinbanen | [start](studio/novaprime-key.jpg) · [westpoort](studio/novaprime-kaiju-west.jpg) · [zonder licht en reclame](studio/novaprime-no-glow.jpg) · [laagste kwaliteit](studio/novaprime-low-quality.jpg) |

## Bekijken

Open `worlds/KaijuWorlds.rbxl` in Studio en druk op Play. Onderin kies je een wereld. Op een telefoon staan de knoppen bovenaan.

| Knop | Doet |
| --- | --- |
| WALK | Zelf rondlopen |
| VIEW | Volgend vast camerastandpunt |
| KAIJU | Een lichaam van een bekende maat loopt de route, met de camera van de game. Nog eens drukken geeft de volgende maat, van 15 tot 42 hoog |
| ROUTE | Volgende aanvalsroute van deze wereld |
| GLOW | Licht en reclame uit, om de vorm van de wereld te beoordelen |
| ATTACK | Zelf aanvallen met Voltide, zie [Aanval en paniek](#aanval-en-paniek) |

Tijdens een aanval blijven alleen STOP, ADULT/EVOLVED en de drie aanvallen in beeld.

Verbind deze place niet met de Rojo-server van de game. `worlds.project.json` heeft een eigen poort: 34873.

## Aanval en paniek

| | |
| --- | --- |
| ![Vluchtende mensen in Harborfields](studio/attack-village.jpg) | ![Opening in Willow Creek](studio/attack-town-opening.jpg) |
| ![Ingestorte huizen in Willow Creek](studio/attack-town-houses.jpg) | ![Slippende bus in Palmshore](studio/attack-palmshore-opening.jpg) |
| ![Een blok zakt in elkaar in Ironhaven](studio/attack-ironhaven-collapse.jpg) | ![Opening in Nova Prime](studio/attack-novaprime-opening.jpg) |

**Besturing.** Lopen, camera, snelheid en de aanvallen Claw Rift, Quake Slam en Stormbreuk zijn die van de game. De eerste aanval van Adult en van Evolved opent in elke wereld met een shot van 4,6 seconden tussen de mensen op straat. SKIP, een tik of een klik slaat hem over. Daarna begint een aanval meteen.

| Onderdeel | Wat er gebeurt |
| --- | --- |
| Mensen | Kijken op, wijzen, verstijven, rennen met zwaaiende armen, struikelen, duiken opzij en stromen uit gebouwen. 116 tot 148 per wereld |
| Geraakt worden | Voltide, een auto of een instortend gebouw maakt van een mens een ragdoll die vliegt, botst en stuitert. Daarna staat die op en rent verder. Hoogstens 14 tegelijk zijn een echte ragdoll in de natuurkunde; bij meer slachtoffers tuimelt de rest met een eenvoudiger beweging. Geen bloed, geen verwonding, geen beloning, geen teller in beeld |
| Verkeer | Bestuurders remmen, slippen, keren om of geven vol gas. Ze botsen op elkaar, op lampen en op gevels. Inzittenden springen eruit. Een voet plet een auto. Hoogstens 9 auto's tegelijk bewegen met echte natuurkunde |
| Straat | Lampen, bomen, hekken, kramen en gewassen breken, vallen of vliegen weg |
| Gebouwen | Schudden, verliezen stukken en storten in met stof en puin. Boven 46 studs hoogte kost dat steeds meer klappen. Boven 130 studs, en bij kranen en het reuzenrad, breken er alleen stukken af |
| Geluid | Sirene, geschreeuw, claxons, piepende banden, klappen en instortingen. Elk belangrijk geluid heeft ook een zichtbaar teken, zoals rode lampen bij de sirene |
| Na afloop | De hele wijk staat weer zoals hij was |

**Wind.** In elke wereld staat een zacht briesje. Kruinen, palmen, vlaggen, was, graan, parasols en banieren wiegen een paar graden. Af en toe waait er een blad, een papier of een lichtje op. Boven Harborfields, Willow Creek en Palmshore staan vliegers. In Nova Prime zijn de vliegers van licht en hangen er lichtlinten aan de masten. In Ironhaven en Nova Prime komt er stoom uit de straat. De sterkte staat op één plek: `BREEZE` bovenaan `worlds/src/shared/Panic/Wind.luau`. Alleen in een aanval waait het hard: een brul of een klap geeft een windstoot, slingers en banieren scheuren los, en bij de sirene laten mensen hun vliegers los.

**Trage apparaten.** Kost de paniek meer dan 5 milliseconden rekentijd per beeld, dan daalt het aantal mensen vanzelf, met 40% als laagste doel. Mensen ver van de camera worden dan ook minder vaak bijgewerkt. Wordt het lichter, dan komen ze terug. De rem kijkt alleen naar de rekentijd van `Panic`, niet naar de videokaart of de echte beeldsnelheid.

**Minder beweging.** Staat die instelling aan, dan schudt de camera niet, springt het beeld niet bij een klap en blijft de lichtflits van Stormbreuk weg. Alarmlampen en alarmlichten van auto's branden dan zonder te knipperen.

Voor tests zet je deze attributen op de speler, in de client:

| Attribuut | Waarde |
| --- | --- |
| `World` | `Village`, `Town`, `Palmshore`, `Ironhaven` of `NovaPrime` |
| `Attack` | `Adult` of `Evolved` begint een aanval, een lege tekst stopt hem |
| `AutoWalk` | `true` loopt de hoofdroute, `"wreck"` loopt van gebouw naar gebouw |
| `Watch` | `"street"` kijkt van straathoogte, `"doll"` volgt een vliegend mens |

Op `workspace.Panic` staan de gemeten waarden: `Thrown` (iedereen die valt, ook wie struikelt of wegduikt), `Crashes`, `Close`, `Cost` in milliseconden, `Slowest` en `Many`. Zet daar `Slower` op bijvoorbeeld 6 om de rem voor trage apparaten te testen.

## Wat er staat

| | Village | Town | Palmshore | Ironhaven | NovaPrime |
| --- | --- | --- | --- | --- | --- |
| Geplaatste modellen | 1.038 | 757 | 1.004 | 1.075 | 842 |
| Bewegende onderdelen | 38 | 23 | 56 | 45 | 30 |
| Routes met breedte in studs | Main road 50 | Main street 50, Park route 30 | Boulevard 55, Beach 28, Shopping street 35 | Main street 52, Open quay 44, Warehouse passage 36 | Prime Boulevard 72, West gate 50, East gate 50 |

Park route, Shopping street en Warehouse passage zijn zijroutes. Alles is op schaal 1 stud ≈ 1 meter. Auto's, lampen en mensen zijn in alle werelden dezelfde.

### Uit de kits en zelf gemaakt

De kits in `D:/Projects/Vortxstudio/kits` zijn de basis. 102 van de 257 losse modellen bestaan geheel of deels uit kitonderdelen, overgeschilderd in de kleuren van `ArtTokens.luau`. De 18 grondstukken zijn eigen werk.

| Kit | Gebruikt voor |
| --- | --- |
| War | Winkels en huizen van Willow Creek, boerderijhuizen, twee bakstenen blokken in Ironhaven, hagen, hekken, lampen, hooi, kippenhok |
| Pirates | Palmen, winkelpanden en kloktoren van Palmshore, steiger, boten en havenkraan van Harborfields |
| City | Hoge gebouwen en skylines in Palmshore, Ironhaven en Nova Prime, wolken, kliffen, heuvels, struiken |
| Military | Dakwatertank, opslagtank en havenloods van Ironhaven |
| SciFi_Space | Gevels, dakinstallaties, landingsplaten, drones, banken en uitgangsplaten van Nova Prime |
| NatureBiomes | Bomen, rotsen, varens |

Zelf gemaakt is wat in de kits ontbreekt of niet past bij de art direction:

- Auto's, bus en mensen. De voertuigen in de kits zijn vooral legervoertuigen.
- De herkenningspunten: rode schuur, windmolen, klokkentoren, watertoren, art-decogevels, reuzenrad, viaduct met trein, containerkranen, hangbrug, Nova-toren en zweefbaan.
- Boulevardmeubels, strandspullen, bloembakken en verkeerslichten.

## Hoe het gemaakt wordt

| Stap | Bestand |
| --- | --- |
| Modellen in Blender | `tools/world-art/set_*.py`, gereedschap in `worldkit.py` |
| Plattegrond, routes, startpunt, camerastandpunten | `tools/world-art/plan_*.py` |
| Grond, wegen en water | `tools/world-art/build_ground.py` |
| Controle van routes en geplaatste objecten | `world_routes.py`, `check_items.py` (met `--lanes`: alles wat in de baan van het breedste lichaam staat) |
| Onzichtbare vloeren en muren, met controle op gaten | `floors.py` |
| Plannen als Luau-data | `export_data.py` → `worlds/src/build/Plans`, `worlds/src/shared/Worlds` |
| Bouwen in Studio | `worlds/src/build/init.luau` |

Een wereld veranderen zonder nieuwe modellen kost geen upload:

1. Pas `plan_<wereld>.py` aan.
2. Draai `python export_data.py`, en daarna `python floors.py`, `python check_items.py` en `python world_routes.py` in `tools/world-art`.
3. Bouw de place met `rojo build worlds/worlds.project.json -o <pad>.rbxl` en open die in Studio.
4. Voer in Edit `require(game.ServerStorage.WorldBuild).all()` uit. Dat haalt de acht modelsets op, bouwt de vijf werelden in ongeveer 20 seconden en ruimt de sets weer op.
5. Sla de place op.

De nummers van de sets staan in `worlds/src/build/Assets.luau`:

| Set | Asset |
| --- | --- |
| common | 93464950839507 |
| harborfields | 90671398841110 |
| willow | 136032742874005 |
| palmshore | 111739945734752 |
| ironhaven | 70991694227983 |
| novaprime | 83871044254670 |
| grounds | 94809813322865 |
| panic | 134485449634279 |

`*.rbxl` en `assets/upload` staan in `.gitignore`. De place en de geëxporteerde kitmodellen staan dus niet in de repository.

## Modules voor de game

- `Look` zet licht, lucht en nevel per wereld.
- `Life` beweegt verkeer, treinen, mensen, dieren en het reuzenrad op de client.
- `Sight` maakt doorzichtig wat tussen camera en Kaiju staat: palmkronen, viaduct, passerende trein. Vloeren, bruggen en uitgangsplaten blijven dicht, en ook het gebouw waar de Kaiju tegenaan staat. Zonder `Sight` verdwijnt een Kaiju onder het viaduct.
- `Panic` speelt de reactie van de straat: mensen, verkeer, schade, wind en geluid. Alles draait op de client en beslist niets over schade of buit. De game vertelt alleen waar de Kaiju is en wanneer een klap landt. De aanroepen staan bovenaan `worlds/src/shared/Panic/init.luau`.
- `client/Attack` is de proefbesturing van deze place. In de game doet de bestaande besturing dat werk. Neem wel de tweede duwcirkel bij de neus over: zonder die steken kop en klauwen door gevels.
- `Paint` is een vangnet voor de kleuren, zie hieronder.

## Getest op 24 december 2026

In Studio op een pc, tenzij anders vermeld.

| Toets | Uitkomst |
| --- | --- |
| Routes in het plan, kleinste tot grootste lichaam | Geen gebouw, pijler of muur in de weg. Lampen, bomen en auto's staan er wel, zie [Vrije ruimte per route](#vrije-ruimte-per-route) |
| Objecten op wegen, bruggen of in gebouwen | 4 meldingen, alle vier bedoeld: twee viaductdelen op hun pijler, een Nova-platform voor de toren en een reclamebord aan een gevel |
| Zicht op de Kaiju, 12 routes × 6 maten | Village, Open quay en Prime Boulevard volledig vrij. Het slechtst zijn Main street in Ironhaven (tot 14 van de 61 meetpunten met iets in beeld) en de westpoort van Nova Prime (tot 8 van de 41). De andere routes blijven op hoogstens 6 punten. `Sight` maakt doorzichtig wat er dan voor staat |
| Alle 12 routes te voet, van begin tot eind | Overal vrij, zonder vastlopen of vallen. In Willow Creek loop je over beide rivierbruggen |
| Naar de kaartranden rennen, 16 keer | Vlakke vloeren, en de randen houden tegen. In een rivier of de zee val je in het water en begin je opnieuw bij de start. Willow Creek had langs twee randen een gat in de vloer; dat is dicht en opnieuw gelopen |
| Onzichtbare vloeren en muren in het plan (`floors.py`) | Geen gaten en geen muur in de baan van een route |
| Beweging | 192 van 192 onderdelen bewegen |
| Beeldsnelheid op 27 camerastandpunten en 5 startpunten | 60 beelden per seconde, hoogstens 121 draw calls en 395.000 driehoeken |
| Telefoonindeling, gesimuleerde Galaxy A06 | Knoppen 44 hoog, geen overlap met duimstick of springknop. [Beeld](studio/phone-800x360.jpg) |

De aanval, gemeten met Voltide als Adult en Evolved, twee aanvallen achter elkaar in elke wereld:

| Toets | Uitkomst |
| --- | --- |
| Beeldsnelheid tijdens de aanval | 60 beelden per seconde in alle tien aanvallen, traagste beeld 26 milliseconden |
| Rekentijd van de paniek | 1,8 tot 2,8 milliseconden per beeld |
| Laagste beeldkwaliteit, huis voor huis slopen in Ironhaven en Nova Prime | 60 beelden per seconde |
| Rem voor trage apparaten, rekentijd kunstmatig keer zes | De drukte dicht bij de camera zakt van ongeveer 56 naar 33 mensen, de gemeten tijd van 17 naar 11 milliseconden. De eigen grens van 5 milliseconden haalt hij dan niet |
| Per aanval van 14 seconden | 18 tot 118 mensen vallen (geraakt, gestruikeld of weggedoken), 3 tot 19 botsingen |
| Herstel na twee aanvallen | Geen onderdeel weg of van uiterlijk veranderd, ook de zwaartekracht. Alleen wat op wind of een vaste baan beweegt staat ergens anders |
| Openingsshot, laatste ronde van tien | Geen zichtbaar voertuig in of tegen de camera. In een eerdere ronde schoof de camera één keer in een stilstaand voertuig. Zo'n voertuig blijft nu de hele opening onzichtbaar. Los getest door er een voor de camera te zetten |
| Knoppen met een echte muisklik, Palmshore | ATTACK, SKIP, de drie aanvallen, EVOLVED, STOP en een andere wereld werken |
| Wind zonder aanval, deel van het beeld dat per kwart seconde verandert | Harborfields 2,4%, Willow Creek 0,6%, Palmshore 1,9%, Ironhaven 1,0%, Nova Prime 0,9%. Dat is inclusief mensen en verkeer |
| Geluid | 30 van 30 opnames geladen vóór de eerste klap |
| Telefoonindeling tijdens een aanval, gesimuleerde Galaxy A06 | Aanvallen onder de rechterduim, Voltide vrij in beeld. [Beeld](studio/phone-attack.jpg) |
| Logboek | Geen fouten, behalve de bekende texturemelding onder [Bekende valkuilen](#bekende-valkuilen) |

De cameratests uit de art direction:

| Wereld | Uitkomst |
| --- | --- |
| Harborfields | De molen steekt boven de daken uit en het dorp loopt door achter het eerste erf |
| Willow Creek | De witte klokkentoren en de rode watertoren zijn overdag en in de avond uit elkaar te houden. De omweg door het park is vrij. Schild en generator bestaan hier nog niet |
| Palmshore | Vanuit de winkelstraat gaat de horizon in één beweging open. Palmen dekken de boulevard niet meer af |
| Ironhaven | De grootste maat loopt onder het viaduct door met zicht op voeten, straat en uitgang |
| Nova Prime | Toren, plein en uitgangen blijven herkenbaar zonder licht en reclame. Op de laagste beeldkwaliteit geldt dat ook, bekeken vanaf het startbeeld en bij de oostpoort |

### Vrije ruimte per route

Harde ruimte is de afstand van het midden van de route tot het eerste gebouw, de eerste pijler of muur. Het breedste lichaam is 28,3 breed en heeft dus 14,2 aan elke kant nodig. De laatste kolom noemt wat binnen die 14,2 staat en waar een Kaiju doorheen loopt.

| Route | Hard vrij per kant | Staat nog in de baan, met afstand tot het midden |
| --- | --- | --- |
| Village, Main road | 22,8 | 1 vrachtwagen (8,5) |
| Town, Main street | 23,1 | 2 verkeerslichten (6,6), bushalte (10,0), 21 lampen (11,1) |
| Town, Park route | 22,5 | Stenen brug (loopt eroverheen), fontein en grote boom (10,1) |
| Palmshore, Boulevard | 23,7 | 26 lage bloemperken (midden), 27 palmen (8,7), 8 geparkeerde busjes en taxi's (12,9) |
| Palmshore, Beach | 74,7 | 3 palmen (13,3), 1 parasol (14,1) |
| Palmshore, Shopping street | 16,1 | Bloemperken (bij de boulevard), 5 palmen (10,8), busje (11,4), 14 parasols (11,6), 14 lampen (13,5) |
| Ironhaven, Main street | 22,9 | 3 auto's (8,6), 13 bomen (8,9), 2 verkeerslichten (9,8), 3 kiosken (12,1), 13 lampen (14,0) |
| Ironhaven, Open quay | 23,7 | 2 containers (12,3) |
| Ironhaven, Warehouse passage | 22,3 | Heftruck (13,8), kratten (14,1) |
| NovaPrime, Prime Boulevard | 53,7 | Leeg |
| NovaPrime, West gate | 25,3 | Platform boven de weg (10,9) |
| NovaPrime, East gate | 27,4 | Leeg |

Met `Panic` lopen deze objecten omver of kapot. Gebruikt de game `Panic` niet en blijven ze staan, dan zijn de hoofdroutes van alle werelden behalve Nova Prime smaller dan de 1,5 × lichaamsbreedte uit `KAIJU_SCALE.md`. Die regel vraagt 21,2 per kant. Tussen 14,2 en 21,2 staan nog meer lampen, parasols, bloemen en kratten die niet in de tabel staan.

## Afwijkingen van de art direction

- Palmshore heeft op het speelstuk geen palmen in de middenberm maar lage bloemperken. Hoge palmen daar bedekten de Kaiju.
- Om de routes vrij te maken staan er geen pergola in de winkelstraat en geen volleybalnetten op het strand. De strandspullen staan in een strook langs het hek.
- Lampen, bomen en geparkeerde auto's staan in de baan van het breedste lichaam, zie de tabel hierboven.
- De ramen en lampen van Willow Creek hebben een warme kleur, maar gaan in de avond niet echt gloeien. De wereld staat nu vast op laat middaglicht.
- Van *Reactie en speelruimte* zijn alarm, vluchtend verkeer en instortende gebouwen gemaakt. Schild, generator en winkels die sluiten ontbreken. Treinen en kranen blijven tijdens een aanval gewoon doorgaan.
- Een beschadigd gebouw heeft geen eigen model met gaten of kale muren. Het verliest losse stukken en stort daarna in.
- Tijdens een aanval is de zwaartekracht 88 in plaats van 196, zodat mensen en auto's in een wijde boog vliegen.

## Nog niet getest

- Andere Kaiju's dan Voltide. Voltide loopt en vecht hier als Adult en Evolved. De andere maten zijn alleen getoetst met een doorzichtig blok. Proeven S1 tot en met S7 uit `KAIJU_SCALE.md` staan nog open.
- Een echte telefoon, en langere tijd spelen. De gesimuleerde telefoon toont alleen de indeling: hij rekent met de snelheid van de pc.
- Aanvallen met meer spelers tegelijk. Mensen en auto's worden per speler berekend en bewegen dus niet bij iedereen gelijk.
- De instelling voor minder beweging. Die is alleen in de code nagelopen.
- Of het geluid goed klinkt. Gemeten is dat het speelt, niet hoe het in het oor valt.
- Verdedigers, waarschuwingen en buit in deze werelden.

## Bekende valkuilen

**Zwarte modellen in Play.** Roblox heeft van een pas geüploade textuur soms nog geen versie voor het spel. In het logboek staat dan `No asset content representation found`. Bij het testen gebeurde dat in het ene Studio-venster wel en in het andere niet. `Paint` merkt het en tekent dezelfde kleuren met een `EditableImage`. In een gepubliceerde game werkt dat alleen als *Allow Mesh / Image APIs* aanstaat bij Experience Settings > Security.

**Geen SurfaceAppearance maken met een script.** Studio probeert dan zelf een TexturePack naar het account te uploaden. Een eerste versie van `Paint` deed dat. Het logboek toont drie geweigerde pogingen op 23 december rond 21:47. Gelukte uploads schrijft Studio daar niet op, dus een extra bestand op het account is niet uitgesloten. Kijk daarvoor in het Creator Dashboard. Dezelfde melding kwam die dag ook voor in testsessies van de game, waar geen SurfaceAppearances in de place staan.

**Import.** Elke mesh uit een `.glb` komt een halve slag gedraaid binnen. `Build.prepare()` draait hem terug.

**Botsvormen.** `CollisionFidelity` blijft alleen bewaard op onderdelen die in de place hangen. `Build.world` zet hem daarom als laatste. De grond zelf botst niet; onzichtbare vloeren en muren dragen de speler.
