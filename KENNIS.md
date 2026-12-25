# Kennisbank

Wat we al hebben uitgezocht over het maken, beoordelen en testen van Kaiju's en het leger. Lees dit vóór je begint en vul het aan als je klaar bent.

**Zo houd je het bij:** schrijf alleen op wat je zelf hebt gecontroleerd en wat een volgende keer tijd scheelt. Zet het onder het onderwerp, niet als logboek. Klopt iets niet meer, verbeter dan de regel. De regels voor stijl en maat staan in [ART_DIRECTION.md](design/ART_DIRECTION.md) en [KAIJU_SCALE.md](design/KAIJU_SCALE.md). Dit bestand herhaalt ze niet.

Laatst bijgewerkt: 25 december 2026.

| Ik wil… | Ga naar |
| --- | --- |
| een Kaiju dreigend en massief maken | [Ontwerpen](#ontwerpen) |
| een model bouwen, meten of renderen | [Blender](#blender) |
| een nieuwe soort of vorm in het spel krijgen | [Van model naar spel](#van-model-naar-spel) |
| soldaten, voertuigen of mechs maken of aanpassen | [Leger en mechs](#leger-en-mechs) |
| effecten of geluid in een gevecht maken | [Effecten en geluid](#effecten-en-geluid) |
| een aanvalswereld of het eiland veranderen | [Werelden en eiland](#werelden-en-eiland) |
| een verzamelkaart maken | [Kaarten](#kaarten) |
| groei, kracht, geld of upgrades aanpassen | [Groei, kracht en geld](#groei-kracht-en-geld) |
| Studio aansturen, uploaden of bewaren | [Studio](#studio) |
| testen of iets past en werkt | [Testen](#testen) |
| weten wat nog niet bewezen is | [Open punten](#open-punten) |

## Ontwerpen

Uit de art direction review (4,5/10), het [herontwerp van Voltide](design/Voltide/HERONTWERP.md) en dat van de [acht andere archetypen](design/Kaiju-Redesign/HERONTWERP.md). De eigenaar vindt de nieuwe Voltide veel beter: van kinderlijk monster naar woeste, gevaarlijke Kaiju. De artist heeft nog geen nieuw cijfer gegeven. Dit is dus wat de review vroeg en wat in onze beelden zichtbaar hielp, nog geen goedgekeurde standaard.

**Wat een lichaam van speelgoed naar roofdier brengt**

- Maak eerst de houding goed. Romp naar voren, kop laag, handen vooruit met gebogen ellebogen. Rechtop met hangende armen leest van voren als een bodybuilder, hoe goed de details ook zijn.
- Kleine kop, brede schouders, onderarmen dikker dan bovenarmen. Bij Evolved staan de schouders boven de kop.
- Klein oog, diep onder een pantserwenkbrauw. Tanden ongelijk van lengte, want een gelijke rij wordt een glimlach.
- Geen los donker vlak op de neuspunt: dat wordt een hondenneus. Een snavelplaat met smalle neusgaten ernaast leest als reptiel.
- Laat details uit het lichaam groeien: hoorn uit een kom in de schedel, klauw in het laatste kootje, plaat over een gewricht, lichtsnede langs een rib.

**Evolutie is een ander lichaam, geen andere maat.** Hatchling: verzorgen. Adult: besturen. Evolved: ontzag. Geef elke fase eigen verhoudingen, houding en silhouet, op dezelfde gewrichten. Controleer dat met zwarte silhouetten op gelijke hoogte.

**Geef elke soort één kenmerk dat je in zwart herkent,** en bouw de drie fases eromheen: Alien een ring met een zwevend oog, Botanical een scheve boom op één schouder, Biomechanical een half gezicht van bot en half van staal, Avian vleugels van messen. Het jong heeft er al een onhandige eerste versie van.

**Wat per lichaam steeds misging**

- Evolved werd een grotere Adult. Wat hielp: een andere romphouding (steigeren, rechtop, gehurkt) en iets dat opengaat, zoals dekschilden, borstdeuren of een gespleten stam.
- Zet Adult en Evolved in zwart onder elkaar (`silhouetten.jpg`) voordat je klaar bent. In kleur leek Biomechanical in orde, in zwart was het twee keer hetzelfde lichaam. Een geheven staart, opgerichte kanonnen en een waaier van pijpen losten dat op.
- Een vogel die rechtop gaat staan wordt weer een haan. Avian werd pas een luchtrover met de romp laag en de vleugels omhoog.
- De energiekern zat achter de kop. Zet de kop hoger of de kern lager en kijk recht van voren.
- Kaken of een gebit worden van voren een snor of een glimlach. Laat de punten omlaag lopen en maak ze ongelijk.
- Dunne poten blijven het eerste dat opvalt. Bij Insectoid moesten de pols en de klauw anderhalf keer dikker.
- Een rode kam maakt van een roofvogel weer een haan.
- Kinderen: felgele iris oogt streng. Amber of de energiekleur werkt zachter. Een los ooglid wordt een snor of wenkbrauw.

**Kleur en licht**

- Donkere huid in twee tinten, pantser donkerder, klauwen grijs. Fel licht alleen in dunne aders, sneden en één kern.
- Een heel kristalvlak in de energiekleur wordt een felle plaat, zeker van achteren, en dat is de kant die de speler ziet. Maak er een ader van die naar de punt verdwijnt.
- Geef vlakken een rol naar richting (boven licht, onder donker). Dat geeft diepte zonder texturen.

**Beoordelen**

- Bekijk altijd: vier kanten, gezicht, silhouet, oud naast nieuw, alle aanvallen, de camera van de aanval en de stad op ware schaal. Fouten zaten steeds in een beeld dat nog niet bekeken was.
- Een eigen cijfer is een schatting. Alleen de artist geeft het cijfer. Lever een blad met een lege kolom, zoals in HERONTWERP.md.
- Leg een zwakke plek die je zelf al ziet niet als vraag bij de artist. Los hem op.

## Blender

Blender 5.3.1 draait zonder venster. Het staat niet in het pad:

```sh
/Applications/Blender.app/Contents/MacOS/Blender --background --factory-startup --python SCRIPT -- ARGUMENTEN
```

| Bestand | Waarvoor |
| --- | --- |
| [kaijukit.py](tools/kaiju-base/kaijukit.py) | Basis: gewrichten, vormen, houdingen, animaties, export |
| [sculpt.py](tools/kaiju-species/sculpt.py) | Anatomie daarbovenop: `trunk`, `muscle`, `plate`, `channel`, `crystal`, `horn`, `claw` |
| [anatomy.py](tools/kaiju-species/anatomy.py) | Bovenop `sculpt.py`, voor elk skelet: `limb`, `guard`, `shingles`, `carapace`, `spear`, `sail`, `core`, `pupeye`, `sides`, `warp`, `fit`, `thrift`, `moves` |
| `<naam>kaiju.py` in [tools/kaiju-species](tools/kaiju-species/) | De acht herontworpen archetypen, elk drie lichamen op de rig en animaties van hun basismodel. Kopieer er een als begin |
| [redesign_build.py](tools/kaiju-species/redesign_build.py) | Eén zo'n archetype naar `design/Kaiju-Redesign`: `-- Alien`. Meet alles en leest de bestanden terug |
| [redesign_all.sh](tools/kaiju-species/redesign_all.sh) | Alle acht: bestanden, beelden en overzichten, in ongeveer zeven minuten. Eén soort: `redesign_all.sh Alien` |
| [redesign_sheet.py](tools/kaiju-species/redesign_sheet.py) | Het beoordelingsblad met gemeten maten. Draai het na elke modelwijziging. Stopt als er al cijfers in staan |
| [lineup.py](tools/kaiju-species/lineup.py) | Meerdere Kaiju's in één beeld, in kleur of zwart |
| [voltide.py](tools/kaiju-species/voltide.py) | Voorbeeld van drie lichamen op één rig, met de aanvalshoudingen |
| [voltide_build.py](tools/kaiju-species/voltide_build.py) | Bewaart `.blend`, `.glb` en `.json`, meet alles en leest de bestanden terug. Alleen voor Voltide, en het schrijft over `design/Voltide` heen |
| [render_all.sh](tools/kaiju-species/render_all.sh) | Alle beelden voor een beoordeling tegelijk, ongeveer een halve minuut: `render_all.sh Crustacean MAP`. Werkt voor Voltide, Mantyx, de negen basismodellen en de herontwerpen (`AlienKaiju`) |
| [shots.py](tools/kaiju-species/shots.py) | Eén van die beelden: `-- NAAM turn\|face\|shape\|poses\|looks\|raid\|city\|beside UIT.jpg [fasen]`. De herontwerpen heten hier `AlienKaiju`, `AvianKaiju` enzovoort |
| [build.py](tools/kaiju-base/build.py) van de basismodellen | Bouwt basismodellen. Schrijft over `design/Kaiju-Base` en `src/server/Kaiju/Bases` heen |
| [mantyx.py](tools/kaiju-species/mantyx.py) en [build.py](tools/kaiju-species/build.py) | Voorbeeld van een soort met eigen animaties |

**Afspraken in de kit:** x is opzij, y omhoog, z naar de neus. Eén eenheid is één stud. Eén mesh per gewricht per kleurrol.

**Handige functies in `Sculpt`**

- `stance` bakt een houding in de rusthouding. Zo krijgt een fase een eigen stand zonder het spel aan te passen.
- `fit` zet de voetzolen op de grond en maakt het model exact zo hoog. Alleen de zolen tellen, anders zweeft een model waarvan de klauwen lager hangen.
- `thin` voegt kleuren per gewricht samen om meshes te sparen. Kies dat zelf per gewricht. Automatisch samenvoegen maakte links en rechts verschillend.
- `twin` maakt de rechterarm het exacte spiegelbeeld van de linker.

**Handige functies in `Beast` (anatomy.py)**

- `with b.sides():` schrijf alleen de rechterkant (x > 0), links komt vanzelf. Laat het weg waar een lichaam scheef moet zijn.
- `shingles` en `carapace` leggen elke plaat op de huid zelf. Leg je platen op elkaar, dan klimmen ze op tot een muur.
- `fit` neemt hier y = 0 als grond en snijdt de zolen daar af.
- `swivel` draait alles aan één gewricht, zoals een geheven kanon. Laat het in de aanval weer zakken via `tweak`.
- `warp` buigt lichaam, rig en poten samen: scheef gegroeid (Botanical) of steigerend (Insectoid).
- `thrift` kiest per gewricht welke kleuren overblijven. Meer dan ongeveer 75 meshes per lichaam? Begin bij de poten en zwepen.
- `moves(..., tweak=...)` past een houding van het basismodel aan zonder dat model te wijzigen.

**Valkuilen**

- **Een `replace` in een script die niets vindt, zegt niets.** Tel eerst: `assert s.count(a) == 1`.
- Verschuif je in Blender alleen `frame_start` van een NLA-strook, dan rekt hij uit. Zet daarna `scale` weer op 1. De teruglees-controle vond dit, het oog niet.
- Blender crasht soms in de Metal-cache van macOS als er veel tegelijk starten. Er ontbreekt dan één beeld zonder foutmelding. `render_all.sh` probeert zo'n beeld daarom nog een keer. Crashverslagen staan in `~/Library/Logs/DiagnosticReports`.
- Blender bewaart je thuismap in elk `.blend`-bestand, en door de compressie ziet `strings` dat niet. De bouwscripts roepen daarom `no_home()` aan voor het opslaan.
- `render.py` zet eigen globale namen zoals `names`. Kies in een script dat het inlaadt andere namen.
- De `sh` van macOS is oud: een `case` binnen `$( )` geeft een schrijffout.
- Meet niet het kale model, maar de rusthouding van het spel. Die spreidt de armen 3 graden, en dat maakte Evolved 0,7 breder en dus te breed.
- Reken met de grootste schaal: bij Evolved 1,13 × 1,03 = 1,164. Passend bij schaal 1 is maximaal 36,08 hoog en 25,77 breed.
- Een houding die al naar voren leunt, duwt de klauwen bij bestaande aanvallen door de grond. Geef die aanval eigen hoeken (`OWN` in voltide.py) en controleer het laagste punt per gewricht.
- Blender laat een `.blend1` achter als je over een bestand heen bewaart. Haal die weg.
- Een open Blender-venster ververst niet als het script het bestand opnieuw schrijft. Open het bestand opnieuw, anders bewaart iemand de oude versie eroverheen.
- **Hang een script nooit stil aan één Kaiju.** `voltide_build.py` negeerde een andere naam en schreef over de bestanden van Voltide heen. Laat een script stoppen bij een naam die het niet kent.
- Een ander lichaam heeft geen `Head` (Crustacean), een kop zo groot als zijn romp (Aquatic) of zwaait ver buiten zijn rusthouding. Zet de camera daarom op de gemeten maat van kop en beweging, niet op de hoogte.
- Dezelfde beelden komen tot op de byte gelijk terug. Maak dus vóór een wijziging aan een beeldscript een set, en vergelijk daarna met `cmp`.
- Blender eindigt ook na een Python-fout met code 0. Geef `--python-exit-code 1` mee.
- Voor een beeldbestand uit meerdere foto's is Pillow nodig: `python3 -m venv MAP && MAP/bin/pip install pillow`. `ffmpeg` en ImageMagick staan niet op deze Mac.

## Van model naar spel

De stappen voor een nieuwe soort staan in [Basismodellen](design/Kaiju-Base/BASE_MODELS.md#van-basismodel-naar-soort), met [Mantyx](design/Kaiju-Species/MANTYX.md) als voorbeeld. Wat daar niet vanzelf uit blijkt:

- **Voltide heeft tien gewrichten waar het spel aan draait:** Base, Chest, Neck, Head, Jaw, Tail, ArmL, ArmR, ClawL, ClawR. Houd die namen gelijk, want `VoltideMotion` en `RiftbreakerMoves` gebruiken ze. Sinds 25 december heeft hij ook losse benen (Hips, Leg, Shin, Foot) en een loop uit Blender. Een model zonder `Hips` zweeft nog op de oude manier: `Bodies.walk` ziet dat. `Mouth` en `Crown` zijn extra punten die `Bodies.luau` begrijpt.
- **Evolved heet in de code `Riftbreaker`.** Hoogtes van Voltide: 7,79, 20,96 en 35,9.
- **Het ei blijft zoals het is.** De film van het uitkomen haalt E00 tot en met E05 bij naam uit elkaar.
- **Het spel schildert elk lichaam over** in `src/client/Looks.luau`, per rol. De kleuren uit Blender zie je in het spel dus niet. De rij `Tide` geldt voor Voltide én Mantyx. Onbekende rollen, zoals `Iris` en `Mouth`, houden hun eigen kleur. De rol `Energy` wordt neon en dus feller dan in Blender.
- **Een aanval of film kan stil op Voltide rekenen.** Zoek bij een nieuw lichaam naar vaste hoogtes, `Bodies.of` en `RampageConfig.Forms`.
- **Schuift een Kaiju over de grond?** Daar zijn vier oorzaken voor:
  1. *Zijn benen hebben geen gewrichten.* Dat was zo bij Voltide. Dan helpt geen enkele animatie, het model moet anders.
  2. *Hij gaat een andere kant op dan hij kijkt.* Thuis draait een Adult hooguit 42 graden bij, ook als hij opzij of achteruit gaat. [Strides.luau](src/client/Strides.luau) draait de stappen dan mee. Alleen Voltide gebruikt dat. Mantyx en de acht herontwerpen schuiven thuis dus nog wel als ze opzij of achteruit gaan.
  3. *De opname is te grof.* Met 15 beelden per seconde en 3 decimalen kroop een lange arm nog 8% van de loopsnelheid. Met 30 beelden en 4 decimalen is dat onder de 1% in een aanval, en 1 tot 3% bij het trage lopen thuis.
  4. *De loop wordt maar voor een deel getoond.* In een aanval komt de snelheid schokkerig van de server en blijft `s.walk` rond 0,87. De passen waren daardoor te klein en elke voet schoof 3 tot 4 studs per seconde. De passen doen nu volledig mee zodra een Kaiju loopt. Dat geldt voor alle soorten. Een rekentest ziet dit niet, alleen een meting in het draaiende spel.
- **Voetstappen:** `Battle` laat stof, geluid en trillen volgen op `s.stride`. Geeft `walk` het aantal passen terug, dan vallen ze samen met de voet. Alleen Voltide doet dat.
- **Loop nakijken:** `walk_check.py` meet in Studio (Edit) of voeten van Voltide schuiven, in 25 richtingen, zonder de place te veranderen. In het draaiende spel meet `play.py` hetzelfde: `"feet('NovaPrime','Voltide 2 1.185',4)"` in een aanval en `"home(3,1699,3)"` thuis, op een nieuwe testsave met een ei. `walk_film.py` maakt een filmpje van elke soort met clips, `shots.py` met `walk` een vel met houdingen.
- **Botsstraal:** meet `Radius` aan wat op de grond staat. Volg je de romp, zoals bij Voltide, dan steken armen en staart door muren.
- **De aanvalscamera rekent alleen met de hoogte** (`Rampage.client.luau`). Een laag, lang lichaam komt daardoor te dichtbij. Geef zo'n soort daarom een `View` in `RampageConfig.Forms`: de hoogte waar de camera van uitgaat. De acht herontwerpen hebben die waar het nodig is en zijn zo in het spel bekeken.
- **Meshes tellen:** oude Voltide 37 tot 40 per lichaam, nieuwe 50 tot 80 met losse benen, Mantyx 66 tot 69. Op een telefoon is dat nog niet gemeten.

## Leger en mechs

Het resultaat staat in [LEGER.md](design/Leger/LEGER.md), de scripts in [tools/army](tools/army/). Alles bouwen, controleren, exporteren en fotograferen duurt ongeveer drie minuten:

```sh
KITS=<map met de POLYGON-kits> tools/army/all.sh             # of alleen: build, check, export, pictures
```

**De kits zijn gekocht en deze repository is openbaar.** Alles waar vormen uit een kit in zitten (`.blend`, `.glb`, kleurplaten, cache) blijft in `assets/upload/army`. Die map staat in `.gitignore`. Alleen scripts, getallen en beelden gaan in Git.

**Waar pas je wat aan?** Vorm en kleur in `army.py`, animaties in `moves.py`, gewicht en grenzen van de ragdoll in `ragdoll.py`.

- **Richting:** de modellen kijken naar +Z, zoals de Kaiju's. De vijanden in het spel kijken naar −Z. `install.py` lost dat op met `PivotOffset`, dus `PivotTo` klopt gewoon.
- **Animaties** hebben hetzelfde formaat als die van de Kaiju's en spelen met dezelfde `Clips.luau`. Bij de mechs en voertuigen is het raakmoment (`Hit`) gelijk aan de waarschuwingstijd in `DefenseConfig.luau`. Soldaten kent de server niet. Verander je daar een tijd, verander hem dan ook in `moves.py`.
- **Meet draairuimte met `reach.py`, niet op breedte.** Mk2 leek op zijn maten van 28 bij 30 te groot, maar past net. Een zwaard of slag telt mee.
- **`Core` is een losse mesh,** omdat het spel hem van kleur verandert.
- **De kleuren van een kit zitten in één plaatje** met vlakjes. `armykit.py` leest de kleur per driehoek en vertaalt die naar onze rollen. Zo wordt elk onderdeel van een kit meteen van ons leger.
- **Knip een kitfiguur met vlakke sneden,** niet op botgewicht. Op botgewicht kregen schouders en ellebogen punten.
- **Het zwaard van de kit** heeft zijn oorsprong in de greep en het blad langs +y.
- **Handen aan een wapen:** laat het wapen bewegen en reken de armen daarvandaan uit. `check.py` meet de afstand van de hand tot de greep.

**Ragdolls**

- Alleen een server mag een botsingsgroep maken. Roep `Ragdoll.prepare()` daar één keer aan, ook als de clients de soldaten tekenen.
- Een mens van 2 studs valt in Roblox te snel om te zien. Met 40% zwaartekracht (`Ragdoll.Weight`) vliegt hij zichtbaar.
- Een gewricht schiet bij een harde klap één beeld lang voorbij zijn grens. Beoordeel in een test dus hoe lang hij erbuiten is en hoe hij eindigt, niet de hoogste piek.
- Testen gebeurt met blokken uit de getallen: `studio.py checks design/Leger/tests/Ragdoll.luau`.
- **Physics draait bij een speler alleen waar de wereld geladen is.** Het slagveld ligt 3000 studs van het eiland, dus soldaten bleven daar in de lucht hangen. Zelfs een losse steen viel niet. `RequestStreamAroundAsync` vanaf de speler helpt niet. `player:AddReplicationFocus(deel)` op de server wel, zie `RaidGround` in `Rampage.server.luau`. Een ragdolltest op de server ziet deze fout niet: meet hoogte bij de speler.
- `throw.luau` neemt echte worpen op. `shots.py throw` tekent ze met het echte model. Zo zie je of knieën en ellebogen goed buigen.

**Modellen uploaden en in het spel zetten**

```sh
python3 tools/army/upload.py          # privé, op het account van de eigenaar. Vraag eerst toestemming.
python3 tools/army/install.py         # in Edit: zet ze in de open place en vergelijkt elke mesh met de getallen
```

- De nummers van de uploads staan in `assets/upload/army/assets.json` (niet in Git). Wat al geüpload is, gaat niet nog een keer.
- De modellen staan in de place, in `ReplicatedStorage.ArmyModels`. Alle eenheden doen nu mee, ook die van de metropool. Wie waar vecht, staat in `Army.Zones`. Bewaar de place daarna, anders zijn ze weg. Zonder model tekent het spel zonder waarschuwing de oude blokken. Kijk dus in `ReplicatedStorage.ArmyModels` of alle vijftien er staan. Dat is getest in twee aanvallen; `raid.py` keurt dan wel de soldaten en animaties af, want die zijn er niet.
- **Een geïmporteerde mesh met een kleurplaatje negeert `Color`.** Wil je hem zwart blakeren, maak dan `TextureID` leeg. Lampen krijgen een `SurfaceAppearance`, die alles overschildert. `install.py` haalt die weg en maakt er Neon van.
- **Zoveel ruimte een mech nodig heeft, zoveel kan hij ook vastlopen.** Simuleer een nieuwe `Size` voor de `Guardian` eerst: met 6 kwam hij in een ongeschonden stad in 75% van de gevallen binnen 14 seconden tot een aanval, met 4,5 in 90%.

## Effecten en geluid

Alles staat in [src/client/Battle](src/client/Battle/): `init.luau` (wat er gebeurt), `Arms.luau` (recept per vijand), `Pool.luau` (vaste voorraad onderdelen), `Sound.luau` (geluiden), `Troops.luau` (soldaten) en `Sky.luau` (vliegtuigen). `src/client/Army.luau` laat de modellen lopen, richten en vuren. Het tekent alleen wat de server al besloten heeft.

```sh
python3 tools/studio/studio.py play start
python3 tools/studio/battle.py test                          # 26 controles, ongeveer een minuut
python3 tools/studio/battle.py MAP [scene ...]               # stilgezette momenten uit de spelcamera
python3 tools/studio/raid.py                                 # echte aanvallen in Willow Creek en Harborfields, zet eerst ProgressTest
python3 tools/studio/sounds.py find "tank cannon"            # opnamen zoeken bij de uitgever die we gebruiken
python3 tools/studio/sounds.py measure [NUMMER ...]          # sterkte en het moment van de klap
```

- **Schade valt op `Shot`.** Laat raketten daarom tijdens de waarschuwing vertrekken en op `Shot` aankomen. Een effect dat pas op `Shot` begint, lijkt anders te laat.
- **Een treffer verdwijnt achter het lichaam.** Mik niet op het midden, maar op de rand van het silhouet aan de kant van de schutter.
- **Vuur:** alleen gloeiende bollen worden één platte oranje vlek. Gebruik een gloeiend hart, vlammen die kort gloeien en dan hun vlakken tonen, en meteen al donkere rook ertussen.
- **Een zwakke scène kan aan de plek liggen.** Een misser leek leeg, maar viel achter een huis. Zet hem eerst op open gras en oordeel dan.
- **Nep-berichten bewijzen de timing niet.** De server stuurt de resttijd tien keer per seconde. Meet daarom ook met `raid.py`, dat de echte server een mech laat sturen.
- **Fotografeer elk effect dat je belooft.** De rook van een gewonde Kaiju bestond wel, maar bleef in zijn lichaam verstopt, en daarna was hij even donker als het lichaam.
- **Uiterste maten in een gevecht:** Voltide 0,59 tot 1,164 en Mantyx 0,63 tot 1,185. Dat is groei maal genetische lengte.
- **Lichaam en camera:** wankelen en duwen komen boven op de getekende pose. De plek van de Kaiju zelf verandert nooit.
- **Geluiden komen alleen van Pro Sound Effects.** Uploads van spelers in de Creator Store zijn vaak uit andere spellen gehaald.
- **Bijna elke opname begint met stilte,** het kanon met ruim een halve seconde. `start` in de bank slaat die over. Meet twee keer: bij één explosie werd de eerste keer zacht gerommel voor de klap aangezien.
- **Een speeltest kan niets horen.** Sterkte en moment zijn te meten, of het mooi klinkt moet een mens beoordelen.
- **Stilzetten:** het script dat de klok stopt moet een eigen `LocalScript` zijn. Het stopt anders zodra de opdracht klaar is.
- **Nep-aanval altijd afsluiten.** Bleef er een openstaan, dan dacht de volgende test dat de aanvalscamera de gewone was.

## Werelden en eiland

De vijf aanvalswerelden staan in de place, in `workspace.AttackWorlds`, ver van de eilanden en van elkaar. Een speler krijgt alleen de wereld van zijn eigen aanval toegestuurd (`AddPersistentPlayer` in `Battlefield.luau`), en die gaat na afloop weer weg. Meer spelers kunnen tegelijk in dezelfde wereld vechten zonder elkaar te zien. De aankleding van het eiland staat in `ReplicatedStorage.IslandArt`.

- **Eén bron voor wat er staat.** `tools/world-art/plan_*.py` is de plattegrond. `export_data.py` maakt daar de plannen voor de bouwer én `src/shared/AttackWorlds/Fields` van. `Arena.luau` leest die velden, op de server en op de client. Verplaats dus nooit een gebouw met de hand in Studio: dan botst de Kaiju met iets dat er niet staat.
- **Bijwerken zonder upload:** pas het plan aan, draai `export_data.py`, `floors.py`, `check_items.py` en `world_routes.py`, en daarna `tools/world-art/install.py` met het venster open in Edit.
- **Plekken in berichten** zijn plat en tellen vanaf het midden van de wereld. `C.Origin` zegt waar dat midden op dit scherm staat. `arena:Lift(p)` geeft de hoogte van de grond.
- **Gegooide mensen bleven eerst stil in de lucht hangen.** Een client rekent natuurkunde alleen uit waar de wereld is ingeladen. Daarom loopt er een onzichtbaar punt met de Kaiju mee als tweede `ReplicationFocus`.
- **Zet `Camera.Focus` elk beeld** zolang de speler naar een wereld ver weg kijkt. Roblox rekent licht en detail uit rond dat punt, en niet rond de camera.
- **`EditableMesh` werkt in Edit, maar niet in Play** zolang *Allow Mesh / Image APIs* uit staat. Het goedgekeurde eiland maakte er zijn vormen mee. Daarom staan die nu als gewone meshes in één upload (`tools/island-art/build.py`, daarna `install.py`).
- **Kitmensen lopen pas goed met losse ledematen.** `tools/world-art/kitpeople.py` knipt een Synty-figuur in hoofd, romp, armen en benen. Bewoners en onderzoekers komen daaruit.
- **Kitauto's** komen via `kitcars.py`. De City-kit heeft er geen. De auto's, bussen en vrachtwagens komen uit twee andere Synty-pakketten, *POLYGON Apocalypse* en *POLYGON Military*. Alleen de tractor en de capsule van Nova Prime zijn eigen modellen.
- **Buit en geluk volgen de kracht van het leger** (`Threat.even`), niet het nummer op de knop. Voeg je een gebied toe zonder dat, dan loont een hoog niveau in het eerste stadje meer dan de nieuwe stad.

## Kaarten

Het plan staat in [KAARTEN.md](design/Kaiju-Cards/KAARTEN.md). Een kaart bestaat uit drie lagen: het beeld, de losse Kaiju en de lijst met tekst. Het plan is van 24 december: sindsdien zitten alle tien soorten en de nieuwe Voltide in het spel. De kaarten zelf nog niet.

| Script | Wat het doet |
| --- | --- |
| [voltide_art.py](tools/kaiju-cards/voltide_art.py) | De drie scènes van Voltide. `-- Evolved MAP 0.3 16` geeft in tien seconden een proef, `1 96` het echte beeld. Draai de fasen na elkaar: tegelijk raakt het geheugen van de videokaart vol |
| [stage.py](tools/kaiju-cards/stage.py) | De studio: verf met lichte randen, gloed, bliksem, rotsen, wolken, camera, nabewerking |
| [card.py](tools/kaiju-cards/card.py) | Lijst, naam, stats en verhaal eromheen: `card.py BEELDEN UIT Legendary Evolved` |
| [sheet.py](tools/kaiju-cards/sheet.py) | Kaarten naast elkaar op een donker vel: `sheet.py UIT.png 3 330 KAART ...`. 330 is de hoogte op een kleine telefoon, 210 die in het album |
| [rim.py](tools/kaiju-cards/rim.py) | Meet of een beeld of kaart de eigen rand raakt. `None` aan elke kant is goed |

- **Eén render tegelijk.** Een proef naast een volle render gaf `Insufficient Memory` op de videokaart. De scripts kiezen zelf de videokaart, ook op Windows. De eerste render op een pc duurt daar ongeveer anderhalve minuut, daarna een paar seconden.
- **Doorbreken van de lijst** komt van een tweede render met alleen de Kaiju (`alone()`). Gebruik die laag alleen búiten het venster. Binnen het venster dekt hij de gloed van oog, bliksem en lantaarn af.
- Ledematen die de rand van het beeld raken, geven een rechte snee over de lijst. Meet dat in de proef met `rim.py`. De haak van de lantaarn mag de bovenrand raken.
- **Donkere huid verdrinkt in een donkere lucht.** Zet het felste licht achter het lichaam en houd de lucht achter de rugkristallen juist donker.
- **Recht van onderen verdwijnen de rugkristallen.** Voorover, drie kwart van voren en een klauw naar de camera werkt voor de Evolved.
- **Laat de Hatchling met beide ogen naar de kijker kijken.** Met de kop ver achterover zie je vooral kin.
- **Een gloed op het lichaam** (oog, kern) moet vóór de huid hangen, anders verdwijnt hij in het pantser. Bij de kern van de Evolved was dat 6 studs naar de camera toe. Houd hem gekleurd en zacht: een witte kern leest als een geplakte bal.
- De naam als SVG-tekst met meerdere randen tekenen. `background-clip: text` gaf in Chrome een egaal vlak.

## Groei, kracht en geld

De lus is aanvallen, laden, groeien. Het plan met alle afspraken staat in [VOEREN-TRAINEN-VERDIENEN.md](design/Core-Loop/VOEREN-TRAINEN-VERDIENEN.md).

- **Alle groei komt uit ladingen** en uit de eerste gratis lading en de mech. [Feeding.server.luau](src/server/Feeding.server.luau) doet het laden, `Processor.luau` maakt de energie. Bedragen staan in [FeedingConfig.luau](src/shared/FeedingConfig.luau).
- **Elementen zijn de oude buit met een nieuwe naam:** `Cell` is Volt, `Core` is Lava, `Module` is Slime. `Scrap` is Alloy en dient alleen om te bouwen. In code en saves staan de oude namen.
- **Gewone energie telt niet mee voor de soort lading,** alleen elementen. Zonder elementen wordt het Tide.
- **Gebouwen volgen niet meer uit groei.** De `When`-regels in [FacilityConfig.luau](src/shared/FacilityConfig.luau) kijken naar fase, aanvallen en aankopen. `Config.goal` in hetzelfde bestand bepaalt waar pijl, kaart en grote knop naartoe wijzen. Wijst niets naar de volgende stap van de lus, dan staat een speler stil, ook als alles werkt.
- **Speel ook een verloren aanval na.** Jimmy en de bots winnen altijd, en juist na verlies met lege handen verdween het doel "Attack a city". `play.py @edges` verliest echt. `play.py` slaat de rusttijd over, anders kan het geen twee rondes achter elkaar spelen.
- **Kracht** komt uit groei (`Progression.stats`) en uit het lab (Might en Armor). Vechten geeft buit, geen groei.
- **[Simulate.luau](design/Core-Loop/Simulate.luau) speelt 300 uur na** met de echte bedragen, in ongeveer 15 seconden: eerste keren, wachten, wat er blijft liggen. [money.py](tools/economy/money.py) en de schetsen in [tools/loop-sketch](tools/loop-sketch) horen bij het vorige plan.
- **De save heeft versie 5.** Een oude server weigert die. Publiceren kan dus alleen met herstart van alle servers.
- **Ruimte in de Habitat:** 74 studs van west naar oost. De nieuwe Voltide op zijn grootst en in vechthouding is 13 (Hatchling), 41 (Adult) en 56 (Evolved) lang. Een Evolved past daar naast een mech, maar kan niet omdraaien.

### Het laadstation

- **De modellen** maakt [build_station.py](tools/facility-art/build_station.py) in Blender uit de kits, de mech uit niets. `preview_station.py` rendert ze. `compose_island.py` schrijft de botsvormen naar `Shapes.json`. [install_kit.luau](tools/facility-art/install_kit.luau) zet het geüploade bestand klaar: `ServerStorage.FacilityStation` en `ReplicatedStorage.FacilityStation.Mech`.
- **De Kaiju staat bij elke maat recht voor de laadplek** (`CenterX` in FeedingConfig), tussen de twee palen. Stond hij opzij, dan stak de noordelijke paal door de snuit van een Evolved. Alle tien soorten passen er op hun kleinst en op hun grootst.
- **De camera kijkt recht over de speler.** Van opzij staan een paal en de omzetter in beeld. Alleen bij een kleine Hatchling stapt hij opzij, anders zit die achter de rug van de speler.
- **Zet iets nieuws nooit op de lijn van de camera naar de Kaiju.** De mech stond eerst aan de kant van de leiding en was vanaf de laadplek niet te zien.
- **`s.stock` bevat echte onderdelen,** geen tekst. Zet er in een test niets zelf in, maar roep `Processor.serve(s)` aan. Een fout in de laadlus stopt het laden voor de hele speeltest.
- **Portret in een `ViewportFrame`:** onze modellen kijken naar +Z, dus de camera hoort daar te staan. Een donkere huid heeft een lichtere achtergrond nodig.
- **Houd de weg van de Attack Gate en het veld naar de laadplek helemaal vrij.** Dat is de drukste route van de lus. De leidingpaal en een hekje stonden er eerst in: een speler met een straal van 1,4 liep 134 studs om, en na het verplaatsen botste het testscript er nog tegenaan. Nu staat de paal bij de pers en is het 69 studs. De scène `paths` in `multi.py` meet elf routes in alle vier de fasen en valt om als een open plek onbereikbaar is.
- **Het station laadt vanzelf zodra er energie in het rek ligt,** ook als de speler er niet bij staat. Een testsave met twintig ladingen is dus zestien seconden na de start leeg. Fotografeer het laden meteen, of je ziet "The station is empty".

## Studio

Studio heeft een ingebouwde verbinding (StudioMCP). [studio.py](tools/studio/studio.py) stuurt die aan. Zonder argumenten toont het alle opdrachten.

```sh
python3 tools/studio/studio.py windows          # welke vensters staan open
export STUDIO_ID=...                             # kies er bewust één
python3 tools/studio/studio.py compare          # verschilt de place van de map src?
python3 tools/studio/studio.py shot /tmp/a.jpg Edit
```

**Een eigen venster openen.** Zo blijft een venster met onbewaard werk van iemand anders met rust. Via `open -n -a RobloxStudio` kwam er geen tweede venster, rechtstreeks wel:

```sh
nohup /Applications/RobloxStudio.app/Contents/MacOS/RobloxStudio -task EditPlace -placeId 87330118156307 -universeId 10790732689 >/tmp/studio.log 2>&1 &
```

**Valkuilen**

- Vergelijk eerst place en repo. Een venster dat al lang openstaat, kan een oude versie zijn. Bewaren zet die over de nieuwe heen.
- `lua` krijgt eigen kopieën van de modules en ziet de toestand van het spel niet. Gebruik tijdens een speeltest `game`. In dezelfde speeltest zag `lua` 0 actieve profielen en `game` 1.
- Eén opdracht tegelijk. Van twee verbindingen tegelijk krijgt er één geen antwoord. `studio.py` laat ze daarom op elkaar wachten.
- Een opdracht mag ongeveer 50 seconden duren. Zet langer werk in een `task.spawn` en lees het resultaat later uit een `StringValue`.
- Na elke `lua` zet Studio de camera terug. Geef de cameraplek mee aan `shot`. Meldt de camera daarna `Scriptable`, dan komt dat van Studio en niet van het spel. Controleer het in een verse speeltest.
- Verbindingen en threads die je met `game` maakt, stoppen zodra de opdracht klaar is. Moet iets blijven luisteren, zet dan een eigen `Script` neer, zoals `play.py` doet.
- Een kopie van een model om te fotograferen zet je tijdens een speeltest neer. Dan is hij weg na `play stop`. `compare` kijkt alleen naar scripts en ziet een achtergebleven model niet.
- Een mesh uit een bestand tonen zonder upload (`EditableMesh`) kan alleen in Edit, om te bekijken. In Play staat het uit in de beveiligingsinstellingen van het spel. Alleen de eigenaar kan dat veranderen.
- Draait `rojo serve` en is het venster verbonden, dan staan wijzigingen in `src` meteen in de place. Controleer met `compare`. Een lopende speeltest krijgt ze pas na opnieuw starten.
- **Schermafdrukken laten geen zwevende tekens zien die altijd bovenop staan** (`BillboardGui` met `AlwaysOnTop`). De meter van de mech en de naambordjes ontbreken dan op je plaatje, terwijl de speler ze ziet. Zet `AlwaysOnTop` in de speeltest even uit om ze te controleren.
- **De gameplaycamera beslist.** Wil je in een speeltest een ander standpunt proberen, zet je eigen stand dan met `BindToRenderStep` ná de camera (`Camera.Value + 6`). `Scriptable` wordt teruggezet.
- **Telefoon nabootsen:** `StudioDeviceSimulatorService:SetDeviceAsync("samsung_galaxy_a06")` in Edit, vóór de speeltest. `"default"` zet het uit. De toestellen staan in `GetDeviceListAsync()`.
- **Jimmy laten spelen:** [Legs.luau](design/Jimmy-Test/tests/Legs.luau) speelt als een kind en [Recorder.luau](design/Jimmy-Test/tests/Recorder.luau) schrijft mee. De recorder telt alleen pijlen die in beeld zijn. Springt `Arrows` elke seconde van `shown` naar `none`, dan ligt het doel achter de camera en knippert er niets.
- **`play start` doet niets als er al een speeltest loopt.** Je kijkt dan naar de oude, met een andere testsave. Stop dus altijd eerst.
- `sync` slaat `.json`-modules over. Voor nieuwe animaties: `sync --json Motion/Mantyx`.

**Modellen uploaden en installeren.** Zo ging het bij Mantyx:

1. Upload het `.glb` met `studio.py call open_cloud_invoke up.json`:
   ```json
   {"method": "POST", "endpoint": "/assets/v1/assets", "scopes": ["asset:read", "asset:write"],
    "body": "{\"request\":{\"assetType\":\"Model\",\"displayName\":\"...\",\"description\":\"...\",\"creationContext\":{\"creator\":{\"userId\":\"<game.CreatorId>\"}}}}",
    "files": [{"name": "fileContent", "path": "/volledig/pad/Naam.glb", "contentType": "model/gltf-binary"}]}
   ```
2. Vraag het nummer op met `GET /assets/v1/operations/<id>` en scope `asset:read`.
3. Haal het binnen met `game:GetObjects("rbxassetid://<nummer>")`. Geeft Roblox een HTTP 500, probeer dan `InsertService:LoadAsset(<nummer>)`. Kijk of er geen scripts in zitten.
4. Zet het klaar als `ServerStorage.SpeciesImport`, met het manifest als `StringValue`, en draai [install.luau](tools/kaiju-species/install.luau). Die vergelijkt elke mesh met het manifest.
5. Bewaar met `studio.py save`. Dat maakt een versie en publiceert niets. Bekijk de versies met `GET /assets/v1/assets/87330118156307/versions?maxPageSize=5`.

**Het spel gebruikt de nieuwe modellen.** Ze staan in `ReplicatedStorage`: `VoltideForms` (het herontwerp), `MantyxForms` en acht mappen met werknamen, zoals `BasalgorForms`. De oude Voltide staat in `ServerStorage.VoltideFormsOld`. Het attribuut `Archetype` op elk model zegt welk archetype het is. Elke map heeft vier fasen; het ei is een kopie van dat van Voltide.

- **Onzichtbare punten in `Rig`:** elk nieuw model heeft `Mouth` en `Crown`. Gewrichten van Voltide die een lichaam mist, zoals `Head` bij de krab, staan er als los punt bij, omdat de films en het voeren ernaar vragen. Zo'n punt heeft geen `Motor`.
- **De koppeling is getest in het spel:** films, voeren, een aanval per soort, alle automatische controles en de schaalproef in de straten.
  - `src/client/BeastMotion.luau` beweegt alle acht en vertaalt de gewrichten van Voltide naar die van hen (`Map`). `Bodies.apply` voegt dat samen.
  - `Looks.luau` geeft elke soort eigen kleuren, via het attribuut `Species` op het model. `RiftbreakerMoves.of(stage)` heeft de hoeken voor de nieuwe Voltide.
  - Rijen staan in `SpeciesRegistry` en `RampageConfig.Forms`. Zonder rij in `RampageConfig.Forms` vecht een soort ongemerkt als Voltide. `View` is de hoogte waar de camera van uitgaat, voor lange, lage lichamen.
  - Kansen in een gewoon ei: Voltide 100, elke andere soort 60. Dat is 15,6% voor Voltide en 9,4% voor elk van de negen andere. Een soort zonder modellen in `ReplicatedStorage` komt niet uit een ei.
- **Modellen koppelen in een andere place:** `couple.py` verplaatst de mappen uit `ServerStorage.KaijuNew` naar `ReplicatedStorage` en bewaart de oude Voltide. `install.py` doet hetzelfde vanaf de uploads, maar heeft `assets/upload/kaiju/assets.json` nodig, en die staat niet in Git.
- **Aanvallen aanpassen:** wijzig `tools/kaiju-species/strikes.py` en draai `game_build.py -- <Archetype>` in Blender. Met een `.jpg` erachter maakt het alleen een plaatje van alle aanvallen.
- **`films.py`** speelt de films van een soort af in een speeltest en maakt er plaatjes van. De look is stam én afwerking (`Tide/Wild`). Lanthorn is de breedste en laagste soort, Razorok de smalste. Controleer een andere camera in elk geval met die twee.
- **De basis groeit tijdens een film.** De server vervangt dan een gebouw door een groter gebouw. De filmcamera zoekt daarom opnieuw wat in de weg staat zodra er iets bijkomt (`Reveal/Camera.luau`). Machines verdwijnen als één geheel, anders blijven er losse stukken hangen. Film na elk nieuw hoog bouwwerk de Evolved-film opnieuw.
- **Verbergt een film een deel van de basis, dan moet de aankleding mee.** Bladeren en stenen van het eiland zet `Island/Dress.luau` er op elk scherm los overheen. `Now.veil` koppelt die twee. Zonder dat stond er een halve palm voor de lens.
- **Een voetsteen van een brede rotswand draait mee met die wand** (`crag` in `Island/Dress.luau`). De eilanden liggen 45 graden gedraaid. Een steen van 44 studs die vrij draaide, stak door de rechterdeur van de Attack Gate, en alleen bij sommige worpen van het toeval. Kijk bij zulke aankleding dus op alle vier de eilanden, en vaker dan één keer.
- **De eigen speler hoort naast de Kaiju in beeld, niet ervoor.** `Camera.beside` in `Reveal/Camera.luau` rekent uit hoeveel de camera opzij moet.
- **Studio onthoudt in Edit wat een module de eerste keer gaf.** Wil je een gewijzigde module lezen, kloon hem dan naast het origineel en `require` de kloon.

## Testen

- **Voortgang van spelers blijft buiten schot.** Een speeltest in Studio gebruikt een eigen opslag (`FYK_Studio_v3`). Voor een lege testsave zet je vóór de start op `workspace` het attribuut `ProgressTest` met een naam. Haal het weg vóór je bewaart.
- **Typecontrole:** `sh tools/studio/typecheck.sh` toont alleen meldingen die nieuw zijn sinds de laatste commit. Op Windows wijs je de hulpbestanden zelf aan met `LUAU_LSP` en `LUAU_TYPES`. De bestaande code geeft er al 162. Een verkeerd type ziet hij alleen in bestanden met `--!strict`, en dat zijn er drie. In de rest vindt hij wel schrijffouten en onbekende namen. Lange typebeschrijvingen laat het script weg, want die zijn elke keer anders genummerd. Zo'n melding telt daardoor alleen als er een bij komt.
- **Bestaande controles:** start een speeltest en draai `studio.py checks`. Dat doet DNA, kernlus, basis en eerste minuten. In Edit geven ze soms de uitslag van oude code. 
- **Het spel zelf laten spelen.** Zet eerst `ProgressTest`, en start dan een speeltest:
  ```sh
  python3 tools/studio/play.py "round('Town',1,40)" uit.jpg 6 5      # één aanval, met plaatjes, beeldsnelheid en wat er thuis overblijft
  python3 tools/studio/play.py "scale('Town','Mantyx 2 1.185',25)"   # schaalproef in de echte straten, zie hieronder
  LONG=100 python3 tools/studio/play.py @edges                       # verliezen, doodgaan, doodgaan tijdens het laden, meteen opnieuw
  python3 tools/studio/bot.py start BotMinutes=12                    # speelt de hele lus: voeren, kopen, aanvallen, nieuw ei
  python3 tools/studio/raids.py "zone=Town threat=1,3 xp=3200"       # honderden gevechten op een snelle klok, in Edit
  python3 tools/studio/multi.py mixed                                # vier spelers tegelijk, zonder lopende speeltest
  python3 tools/studio/studio.py lua design/Core-Loop/Simulate.luau  # 600 uur op papier
  ```
- **Vier spelers:** `multi.py` opent vijf extra vensters (server en vier spelers) en sluit ze weer. De spelers beginnen met de saves uit `_Saves.luau`. Elke regel van de scène staat ook in het logboek van de testserver, met `[Scene]` ervoor: zo zie je waar hij blijft hangen. Studio kapt een opdracht af na 300 seconden, tenzij je `timeout` meegeeft (hoogstens 900). De test loopt dan door en blokkeert de volgende. **Wacht twaalf seconden tussen twee scènes.** Start je meteen de volgende, dan geeft die `nil` en blijven zijn vijf vensters open staan. De scène daarna krijgt haar spelers dan niet. Sluit zulke vensters ("Server" en "Place1") voordat je iets concludeert.
- **Een `LocalScript` in `ReplicatedStorage` draait niet.** Gebruik daar een `Script` met `RunContext` op Client, net als Rojo hier doet. De server wacht anders eindeloos op antwoord van zo'n speler.
- **Wat een `studio.py game`-opdracht start, stopt als de opdracht eindigt**, ook `task.spawn`. Laat je de basis groeien, wacht dan in de opdracht tot de bouwrij leeg is.
- **Elke Kaiju hoort bij één speler.** Kopieer je in een test de save van een ander, dan weigert de server die Kaiju, en dat is goed. Pas ook de eigenaar aan.
- **Een ronde begint pas als de client de wereld heeft gemeld.** Tot die tijd neemt de server geen opdrachten aan, ook `Return` niet. Wacht in een proef op het eerste `Pose`-bericht. Terugkeren stopt ook als de Kaiju geraakt wordt. Een speler die net dood is, kan nog niet aanvallen.
- **Eén testbestand:** `studio.py checks BESTAND`. Het mag een lijst, tekst, functie of tabel met `run()` teruggeven. Geen antwoord telt als fout, en de opdracht eindigt dan met code 1. Een module die nog niet in `src` staat, geef je mee met `--module BESTAND`.
- **Basismodellen:** laat Blender eerst de juiste gewrichtsplekken uitrekenen en geef die map mee. Er hoeft niets in `src`:
  ```sh
  ANSWERS=MAP /Applications/Blender.app/Contents/MacOS/Blender --background --factory-startup --python tools/kaiju-base/verify.py
  python3 tools/studio/studio.py checks design/Kaiju-Base/tests/Bases.luau --json MAP
  ```
- **Schaalproeven:** `play.py` met `scale(...)` loopt door de echte straten naar het verste gebouw, keert onderweg om en meet elk beeld hoe diep een zichtbaar deel in een gebouw steekt. De proefbaan in [design/Kaiju-Species/tests](design/Kaiju-Species/tests/) hoort bij het vorige dorp en werkt niet meer. De kijkrichting in een `Move` moet lengte 1 hebben. Een langere wordt genegeerd en dan test je iets anders dan je denkt.
- **Vind je niets, controleer dan de meting** met een geval dat zeker raak is. `checks` gaf bij een tweede keer in dezelfde speeltest de uitslag van de eerste. Dat viel pas op met twee bestanden die elk iets anders teruggeven. Dit is hersteld.
- **Voltide vóór en na:** leg de vechtwaarden vast vóór je gedeelde code aanpast en vergelijk ze daarna.

**Bekende uitkomsten.** Een straat van 45 breed is te smal om in te keren voor een lang lichaam: de grootste Krakshell en Mantyx staken in Ironhaven tot 10 en 8 studs in een woonblok dat nog stond. In Harborfields, Willow Creek, Palmshore en Nova Prime bleef dat bij hoogstens 4,2. Maak straten in nieuwe gebieden 54 breed of leg een draaiplek aan. Een bredere Kaiju kleiner maken mag niet.

## Git en GitHub

- `gh` staat in `~/.local/bin` en is ingelogd (Homebrew is er niet). PR maken: `gh pr create --base main --body-file BESTAND`. Bijwerken: `gh pr edit NUMMER --title ... --body-file BESTAND`. Lees eerst de huidige tekst met `gh pr view NUMMER --json title,body`, want iemand kan hem op GitHub hebben aangepast. Inloggen verlopen: `gh auth login --web`, en de eigenaar keurt de code goed in de browser.
- `.gitignore` sluit `*.rbxl` uit. De modellen in de place zitten dus niet in de repo. Mergen publiceert niets.

## Open punten

- Oordeel van de 3D artist over de nieuwe Voltide en de acht andere soorten in het spel.
- De acht herontwerpen zijn zwaarder: 55 tot 77 meshes en 8.000 tot 21.000 driehoeken per Adult of Evolved. Niet gemeten op een telefoon.
- Mantyx heeft nog de oude stijl en is een andere Kaiju dan het nieuwe Insectoid.
- Snelheid op een echte telefoon, voor Mantyx, de nieuwe Voltide en de gevechtseffecten.
- Het geluid van de gevechten is gemeten, maar nog door niemand beluisterd.
- Als de Kaiju verliest, stopt de server de aanval meteen. Een val in beeld kan dus nog niet.
- De mapnamen van de acht soorten (`Basalgor`, `Scarabrax`, …) zijn werknamen, maar staan nu in saves. Een andere naam op het scherm kan altijd via `Name`. De `Id` mag nooit meer veranderen.
- Wie de rij `Tide` in `Looks.luau` aanpast, verandert ook Mantyx.
- Vliegtuigen zijn alleen voor het beeld en kunnen niet geraakt worden.
- Soldaten zijn naast een Evolved ongeveer 12 van de 650 beeldpunten hoog. Of dat op een telefoon werkt, is niet getest.
- Mk3 past niet in een straat van 45 (36,9 studs nodig vanaf het draaipunt), Mk2 net wel (21,6 van 22,5). In Blender gemeten met `tools/army/reach.py`.
- Het spel houdt 6 studs vrij rond de `Guardian`. Mk2 (13,5 tot zijn poten) schampt daardoor langs gevels en staat bij een vuistslag deels in de Kaiju.
