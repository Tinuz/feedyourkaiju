# Voeren, trainen en verdienen

Plan van 24 december 2026, met de keuzes van de eigenaar tot en met 25 december. **Er is nog niets gebouwd.** Alle bedragen zijn startwaarden.

## De kernlus

**Voeren, trainen, slopen, upgraden. Herhaal tot het nieuwe ei er is.** Zo gekozen op 24 december 2026.

![De vier stappen als schermschets](schetsen/loop.jpg)

| Stap | Wat je krijgt | Waarom je naar de volgende stap wilt |
| --- | --- | --- |
| 1. **Voeren** | Hij wordt groter | Zijn krachtbalk krijgt meer ruimte |
| 2. **Trainen** tegen een mech | Hij wordt sterker | Nu kan hij de stad aan |
| 3. **Slopen** | Buit | Je hebt genoeg voor iets nieuws |
| 4. **Upgraden** | Een betere basis en nieuwe aanvallen | Je kookt sneller, en hij kan meer |
| **Nieuw ei** | Een nieuwe Kaiju. De oude blijft als Titan | Opnieuw, met een zeldzamer ei |

**Wanneer komt het ei?** Nu alleen door voeren, want een volgroeide Kaiju geeft altijd een nieuw ei. Dan kun je trainen en slopen overslaan. **Gekozen: het ei komt als hij volgroeid is én minstens één aanval heeft gewonnen**. Hoe zwaarder de tegenstander, hoe zeldzamer het ei. Dat laatste werkt nu al zo. Een balk "Next egg" staat altijd in beeld.

De regel erachter: **elke handeling geeft precies één ding, en dat ding is logisch.**

| De speler doet | Hij krijgt | Nooit |
| --- | --- | --- |
| **Voeren** | Een grotere Kaiju | Geld, kracht of een gebouw |
| **Trainen** | Een sterkere Kaiju: een hoger level | Buit, behalve de allereerste keer |
| **Slopen** | Buit: dollars en onderdelen | Een hoger level |
| **Upgraden**, met buit | Beter eten, sneller koken, betere eieren en nieuwe aanvallen | Een hoger level |

**Eén uitzondering:** wordt je Kaiju Adult of Evolved, dan groeien zijn Habitat, de Hatchery en het platform mee, in de film van dat moment. Bij Adult komt de poort erbij. Anders past hij er niet in.

### Het verschil tussen trainen en slopen

Trainen is de sportschool, slopen is de wedstrijd.

| | Trainen | Slopen |
| --- | --- | --- |
| **Waar** | Thuis, in de Habitat, waar hij op zijn eten wacht | In een dorp of stad |
| **Tegenstander** | Eén trainingsmech van je eigen basis | Leger, voertuigen en een legermech als eindbaas |
| **Verliezen** | Kan niet | Kan wel |
| **Duur** | Ongeveer 30 seconden | Ongeveer 70 seconden vechten |
| **Beloning** | Alleen kracht | Alleen buit. Winst telt ook voor het ei |
| **Stopt** | Als zijn krachtbalk vol is. Dan moet hij eerst groeien | Nooit, er is altijd een zwaardere tegenstander |

## Wat er nu niet klopt

Het spel geeft op vier vragen een antwoord dat een speler niet kan raden.

| Vraag | Nu | Straks |
| --- | --- | --- |
| **Waarom verdient het lab geld?** | Elke maaltijd geeft "Research Credits". Niemand betaalt die, het is een verborgen beloning voor voeren | Het lab verdient niets. **Je Kaiju verdient, je basis geeft uit** |
| **Waarom krijg ik XP?** | Die XP is van de Kaiju, niet van jou. In beeld staat alleen "+10 XP", en elke hap geeft tegelijk grootte én level | Het woord XP verdwijnt. Je ziet zijn **lengte**: "6,2 m → 6,4 m" |
| **Hoe wordt hij sterker?** | Door eten, door DNA, door dubbele Titans en door upgrades te kopen in het lab. **Niet door vechten** | **Door trainen tegen een mech.** Zijn DNA bepaalt zijn aanleg |
| **Waarom groeit mijn basis?** | Bij 100, 260, 480, 1.400 en 1.700 XP verschijnen er vanzelf gebouwen, midden in het voeren | Omdat jij iets koopt, of terugkomt van een aanval |

De kern van het probleem: **voeren doet alles en vechten doet bijna niets.** Vechten geeft onderdelen, maar je Kaiju komt er zelf niet sterker uit. Terwijl dat juist is wat iedereen verwacht.

**Waarom het zo gemaakt is:** een nieuwe speler kan pas vechten als zijn Kaiju volwassen is. Zonder RC uit voeren had hij de eerste vier minuten niets te kopen. Een eerste training lost dat beter op.

In de code zit dit in [FacilityConfig.luau](../../src/shared/FacilityConfig.luau) (gebouwen uit XP), [FeedingConfig.luau](../../src/shared/FeedingConfig.luau) (RC per maaltijd), [Progression.luau](../../src/shared/Progression.luau) (level uit XP) en [Research.luau](../../src/shared/Research.luau) (kracht te koop). Onze eigen regel in [KAIJU_SCALE.md](../KAIJU_SCALE.md) zegt al: "Houd groei en kracht los van elkaar."

## Het verhaal erachter

Nu is de speler een onderzoeker met een lab. Dat verklaart niet waarom hij een stad laat slopen. Voorstel:

**Jij bent de verzorger van een Kaiju, op een geheim eiland.** Hij heeft honger, hij wil vechten, en wat hij sloopt neem jij mee naar huis om zijn basis beter te maken.

- "Research Facility" wordt **Kaiju Base**. Er hoeft niets aan de gebouwen te veranderen, alleen aan de naam.
- Het lab blijft, maar bedenkt voortaan beter eten, betere eieren en nieuwe aanvallen. Spieren krijgt hij alleen van trainen.
- De basis bouwt ook zijn trainingsmech. Zo klopt het dat er een mech op het eiland staat.

## De titel: "Grow Your Kaiju, Destroy Cities"

**Gekozen op 25 december 2026, in plaats van "Feed Your Kaiju".** Voeren is één stap van de vier. De nieuwe titel noemt het hele spel:

| In de titel | In de kernlus |
| --- | --- |
| **Grow Your Kaiju** | Voeren en trainen: groter en sterker |
| **Destroy Cities** | Slopen: de beloning waar je naartoe werkt |
| Staat er niet in | Upgraden en het nieuwe ei. Dat hoeft ook niet, dat ontdekt de speler vanzelf |

**De titel is wel een belofte, en die maakt het spel nu nog niet waar.** Roblox vraagt ook dat naam en beelden het spel [eerlijk weergeven](https://create.roblox.com/docs/production/publishing/publish-experiences-and-places).

| Belofte | Nu | Nodig |
| --- | --- | --- |
| **Cities** | Sinds 25 december zitten er vijf gebieden in het spel: een dorp, een stadje en drie steden (Palmshore, Ironhaven en Nova Prime), zie [Aanvalswerelden](../Attack-Worlds/ATTACK_WORLDS.md). Die versie is nog niet gepubliceerd | De nieuwe versie publiceren vóór of samen met de titel |
| **Destroy**, en snel | Een testscript valt pas na 4 minuten voor het eerst aan | De eerste training slaat al binnen anderhalve minuut de platen van een mech af. Gebouwen slopen begint pas bij de eerste aanval. Dat wachten is een risico, dus meet het bij echte spelers |
| **Grow** | "+10 XP" | Lengte in meters, en zichtbaar zwellen bij elke hap |

- Kies de naam vóór de lancering. Vaak hernoemen maakt een spel volgens Roblox moeilijker vindbaar.
- Zet "Grow Your Kaiju" vooraan: valt het einde weg op een klein scherm, dan blijft het sterkste deel staan.
- **De naam is vrij op Roblox, voor zover te zien is.** Op 25 december 2026 kwam hij niet voor in 294 zoekresultaten van Roblox en ook niet in twee zoekopdrachten op het web. Een spel dat niet openbaar is, zie je zo niet. Of iemand de naam als merk heeft vastgelegd, is niet gecontroleerd.
- **Er zijn wel spellen met bijna dezelfde naam,** allemaal klein: twee keer "Grow a Kaiju" (13 en 9 spelers op dat moment) en "Kaiju: Destroy the City!" (5). Het grootste in deze hoek is "Train Kaiju to Destroy" (72, met 36.763 duimpjes omhoog). Wie op "grow a kaiju" zoekt, ziet die eerst. Icoon en beeld moeten het verschil dus maken.

## Welke oplossingen er zijn

| Optie | Voordeel | Nadeel |
| --- | --- | --- |
| A. Alleen de automatische gebouwen stoppen | Klein werk, klacht grotendeels weg | Voeren geeft nog steeds geld, vechten nog steeds geen kracht |
| B. Overtollig voer verkopen voor geld | Bekend uit boerderijspellen | Voer blijft geld. Slim is dan: niet voeren, maar verkopen |
| **C. Drie losse sporen** | **Elke handeling heeft een duidelijk doel, en de aanval is een echte mijlpaal** | **Meer werk, en alles moet opnieuw worden doorgerekend** |
| D. Trainen kost geld | Extra reden om te verdienen | Wie blut is, zit vast. Slecht voor een nieuwe speler |

**Advies: C.** A alleen is te weinig: dan verdwijnt het rare moment, maar blijft de lus zelf onlogisch.

Andere spellen scheiden dit ook. In *Digimon World* maakt de sportzaal je sterker, bepaalt eten het gewicht en komt geld uit gevechten. In *Dragon City* is voer er voor levels en goud voor gebouwen. Dit komt uit zoekresultaten, ik heb de spellen niet zelf gespeeld.

## Zo gaat het werken

### 1. Voeren maakt groter

- Een hap geeft alleen groei. In beeld staat zijn lengte, zonder XP of RC. Dat kan met zijn echte maat: van 6 naar 13 als Hatchling, 15 naar 26 als Adult en 29 naar 41 als Evolved. Eén stud noemen we een meter.
- Groei bepaalt de fase: Hatchling, Adult, Evolved. Die grenzen blijven gelijk.
- Voeren bepaalt ook nog steeds de strain.
- De Night Kitchen en de Harvest Drone geven daardoor alleen nog groei, geen geld.
- Een grotere Kaiju slaat iets harder. Dat blijft, want dat verwacht iedereen. **Zijn level stijgt er niet van.**

### 2. Trainen maakt sterker

De Kaiju krijgt een eigen teller voor **training**. Alleen die bepaalt voortaan zijn level, met dezelfde levelcurve als nu.

| Fase | Punten per ronde | Rondes tot zijn balk vol is | Grens |
| --- | --- | --- | --- |
| Hatchling | 160 | 3 | 480 |
| Adult | ongeveer 410 | 3 | 1.700 |
| Evolved | 500 | 3 | 3.200 |

- Wie goed vecht, krijgt een bonus en is in twee rondes klaar. Reken op ongeveer acht rondes per Kaiju, samen zo'n vijf minuten.
- **Een volle balk betekent: eerst groeien.** Zo blijven voeren en trainen allebei nodig.
- Een volledig getrainde, volgroeide Kaiju is **precies zo sterk als nu** (kracht 790 voor een gewone Voltide). De dreigingsniveaus blijven dus bruikbaar.
- **Slopen geeft geen level meer.** In een eerdere versie gaf een aanval vijf keer zoveel kracht als een training. Dan had niemand nog getraind.

**Zijn kracht bestaat uit vier dingen, en geen daarvan is te koop met Robux:**

| | Waar komt het vandaan | Voor wie |
| --- | --- | --- |
| **Aanleg** | Het ei: DNA. Meer Titans van dezelfde soort geven een kleine bonus, zoals nu | Deze Kaiju |
| **Level** | Trainen, met een grens per fase | Deze Kaiju |
| **Zwaardere trainingsmech** | Elke aanval verzwaart de mech. Versla je hem daarna één keer, dan krijgen al je Kaiju 6% aanval en 6% leven erbij | Al je Kaiju, zonder einde |
| **Nieuwe aanvallen** | Gebouwd met onderdelen uit de buit | Al je Kaiju |

De zwaardere trainingsmech vervangt Sharper Claws en Thicker Scales uit het lab. Een verloren aanval telt voor de helft, dus niemand loopt vast. Zo blijft trainen ook met een Titan nuttig.

### 3. Sterk genoeg voor de aanval

| Gebied | Opent bij | Wat dat vraagt |
| --- | --- | --- |
| Harborfields, het dorp | Adult **en** level 4 | Twee rondes als Hatchling |
| Willow Creek, het stadje | Evolved **en** level 16 | Een volle balk als Adult, en één ronde als Evolved |

- Bij de poort staat precies wat er nog mist: "LEVEL 3 / 4 — TRAIN".
- **Dit slot geldt alleen voor de eerste keer.** Daarna blijft een gebied open, ook met een nieuwe Kaiju die groot genoeg is.
- Willow Creek opent nu bij kracht 715. Level 16 komt voor een Voltide die net Evolved is neer op ongeveer 654, dus iets eerder. De richtlijn daarvoor is 560.
- **Nog te bepalen voor Palmshore, Ironhaven en Nova Prime.** Die bestonden nog niet toen dit plan werd gemaakt. Ze openen nu na elkaar, telkens als de Guardian van het vorige gebied is verslagen.
- Het slot kijkt naar het level en niet naar het krachtgetal. De richtlijn voor het dorp is 320, terwijl een net volwassen, volledig getrainde Voltide op 308 staat. Een slot op 320 zou hem buitensluiten.

### 4. Slopen levert buit op

RC wordt **Dollars**: één soort geld, met een groen briefje en een $ als teken. Gekozen op 25 december 2026. Groen valt ook beter op, want oranje en rond is in dit spel altijd voer. De vier materialen blijven bestaan voor grotere upgrades.

| Bron | Dollars |
| --- | --- |
| Allereerste training, uit de platen van de mech | eenmalig $100, precies genoeg voor de Turbo Press |
| Elke training daarna | niets, alleen kracht |
| Harborfields | ongeveer $400 per gewonnen aanval |
| Willow Creek | ongeveer $1.250 per gewonnen aanval |
| Palmshore, Ironhaven, Nova Prime | nog te berekenen |
| Sterker leger | +5% per niveau, geteld zoals de buit nu al doet (`Threat.even`) |

- **Je ziet het geld.** Briefjes vliegen uit het puin en gaan naar de teller.
- **Voertuigen en gebouwen geven geld, soldaten niet.** Zo belonen we nooit dat er mensen worden geraakt.
- **Dollars zijn nooit te koop met Robux.** Je koopt er snelheid en betere eieren mee, dus dat zou alsnog oneerlijk zijn.

### 5. De speler kiest zijn upgrades zelf

| Soort | Gebouwen | Regel |
| --- | --- | --- |
| **Groeit mee met de Kaiju** | Habitat, Hatchery, platform, en de poort bij Adult | Alleen op het moment dat hij Adult of Evolved wordt, als onderdeel van de film. Anders past hij niet in zijn verblijf |
| **Verdien je met een prestatie** | Loot Intake, Workshop, Laboratory | De eerste twee staan er als je terugkomt van je eerste aanval, gewonnen of verloren. Het Laboratory volgt na twee gekochte upgrades in de Workshop |
| **Koop je** | Turbo Press $100, Feeding Deck $150, Bulk Storage $200, Automated Intake $500, veld en pers met materialen. In het lab: beter eten, meer buit, meer geluk met eieren, de Harvest Drone en de Night Kitchen | Alleen als de speler op kopen drukt |

- De tussenstap van de Habitat bij 100 XP vervalt. **Voorwaarde:** de grootste Hatchling (schaal 1,65) moet in de eerste Habitat passen. Past hij niet, dan maken we die Habitat vanaf het begin groter.
- Die tussenstap is nu ook het eerste doel in beeld. In plaats daarvan komt "Turbo Press, $0 / $100".
- Feeding Deck en Automated Intake moeten bij aankoop iets merkbaars doen. Voorstel: sneller achter elkaar voeren, en 10% meer dollars per aanval.
- Tijdens het voeren wordt er nooit gebouwd. Kan iets gekocht worden, dan licht alleen de koopplek op.

**Nieuwe aanvallen, met onderdelen.** De drie aanvallen krijgen elk een paar uitbreidingen, die je in de Workshop bouwt. Voorbeelden:

| Aanval | Uitbreiding | Hoofdonderdeel |
| --- | --- | --- |
| Claw | Een tweede slag erachteraan | Alloy |
| Slam | Een schokgolf die verder reikt | Alloy en Mech Core |
| Bolt | De bliksem springt over naar een tweede doel | Mech Core, uit een verslagen legermech |

- Een uitbreiding doet iets **nieuws** en is niet alleen meer schade. Dan zie je meteen wat je hebt verdiend.
- Dit geeft Mech Cores en Alloy een doel. Die bleven in de berekening liggen.
- Het maakt een Kaiju wel sterker in gevecht. Prijzen en effect moeten dus mee in het echte rekenscript.

## Trainen tegen een mech

**Gekozen op 24 december 2026: hij traint in de Habitat, op de plek waar hij op zijn eten wacht, tegen een mech. Elke fase heeft een eigen mech.** Dat is beter dan een aparte plek achter de poort: geen reistijd, en voeren en trainen zijn samen te zien.

![Voltide traint in de Habitat](schetsen/2-train.jpg)

| Fase | Trainingsmech | Wat je leert | Voorgestelde hoogte |
| --- | --- | --- | --- |
| Hatchling | Klein en rond, twee bokshandschoenen | **Slaan** | 9 |
| Adult | Schouderplaten, grote zwaaien | **Ontwijken:** hij kondigt zijn klap aan | 18 |
| Evolved | Zwaar pantser, kern gaat af en toe open | **Wachten op je kans** | 29 |

![De drie trainingsmechs op schaal](schetsen/mechs.jpg)

**Zo gaat een ronde:** er gaat een luik open, de mech komt omhoog en ze vechten 30 seconden. Platen vliegen eraf, de krachtbalk loopt vol. Daarna zakt de mech terug voor reparatie. Verliezen kan niet: wordt de Kaiju geraakt, dan wankelt hij alleen. Voeren en trainen kunnen niet tegelijk.

**Wat hij leert, komt terug in de stad.** De legermechs kondigen hun klap ook aan en hebben ook een zwakke kern. Trainen is dus oefenen voor de eindbaas.

**Ze mogen niet op de legermechs lijken.** Trainingsmechs zijn geel met een blauwe kern en bokshandschoenen. Legermechs zijn groen, grijs of wit, met een gele kern en echte wapens.

### Past dat in de Habitat?

Op papier wel, **als ze op hun plek blijven staan.** De Habitat is van west naar oost 74 studs lang. Gemeten in Blender, met de nieuwe Voltide op zijn grootst en in vechthouding:

| Fase | Lengte van de Kaiju | Over voor de mech |
| --- | --- | --- |
| Hatchling | 13 | 61 |
| Adult | 41 | 33 |
| Evolved | 56 | 18 |

- **Een duel op de plaats dus:** slaan, ontwijken met het bovenlijf, geen rondjes lopen. Rondlopen of omdraaien past niet met een Evolved. Dat kan pas in de stad.
- **De mech komt omhoog aan de kant van het Feeding Deck.** Daar kijkt de Kaiju al naartoe. Hij hoeft dus niet te draaien, alleen een paar passen achteruit, en de speler op het deck staat vooraan.
- Zijn staart komt dan tussen het waterbekken en de Hatchery. Dat is het krapste punt.
- De Evolved-mech is kleiner dan zijn Kaiju, omdat er niet meer ruimte is. De Kaiju kleiner maken mag niet volgens [KAIJU_SCALE.md](../KAIJU_SCALE.md).
- Nog te meten in Studio: slaande armen, de staart, bomen, muren en de camera, voor elke soort. Alleen Voltide is gemeten.

### Wat we moeten maken

- **Drie mechs met skelet en beweging:** opkomen, slaan, geraakt worden en uitvallen. Zelf gemodelleerd, dus zonder onderdelen uit gekochte kits. Dan mogen ze in deze openbare repository staan.
- **Begin met de Hatchling-mech.** De [opdracht voor de modelleur](HATCHLING-MECH.md) ligt klaar. Werkt dat duel, dan volgen de andere twee op hetzelfde skelet.
- **Een gevecht voor de Hatchling.** Hij heeft nu geen gevechtsprofiel. Mantyx heeft als Hatchling al een aanvalsbeweging, voor Voltide heb ik er geen gevonden. Eén knop en één klap zijn genoeg.
- **Een klein duelsysteem op het eiland.** De aanvalscode werkt nu alleen in de verre gebieden.

## De eerste minuten

| Tijd | Nu | Plan |
| --- | --- | --- |
| 0:06 | Ei komt uit | Hetzelfde |
| 0:13 | Eerste hap, plus RC | Eerste hap, hij groeit zichtbaar |
| 0:15 – 0:45 | Oogsten, koken, voeren | Hetzelfde |
| 0:45 – 1:20 | Doorvoeren. Op 1:02 groeit de Habitat vanzelf | **Eerste training** in de Habitat, $100 |
| ongeveer 1:30 | Doorvoeren | **Turbo Press gekocht**, volgende maaltijd is zichtbaar sneller |
| 2:20 | Turbo Press gekocht | Tweede training, level 4 of hoger |
| ongeveer 4:00 | Adult op 3:52, eerste aanval op 4:01 | Doorvoeren |
| 4:15 – 5:15 | Aanvallen | Adult, daarna meteen de eerste aanval op het dorp |

De kolom "Nu" combineert metingen van twee testscripts, de kolom "Plan" is een schatting: 3:52, plus twee trainingen van ongeveer 35 seconden, min de tijd die een eerdere Turbo Press scheelt. **Het Jimmy-document wil het eerste dorp al na 2 tot 3 minuten. Dat haalt dit plan niet, en de eerste aanval komt zelfs iets later dan nu.** Daar staat tegenover dat de speler al binnen anderhalve minuut zijn eerste gevecht heeft. Sneller kan alleen als de eerste Kaiju minder hoeft te eten. Ik zou dat pas veranderen als echte spelers afhaken.

## Klopt het geld op lange termijn?

Ik heb 600 uur spelen nagerekend, met +5% dollars per dreigingsniveau, met een [klein rekenmodel](../../tools/economy/money.py). Voor een gemiddelde speler:

| | Nu | Plan, met acht trainingen per Kaiju |
| --- | --- | --- |
| Hoogste stadsniveau na 10 / 100 / 600 uur | 15 / 31 / 46 | 16 / 31 / 46 |
| Kaiju's grootgebracht na 10 / 100 / 600 uur | 19 / 203 / 1.248 | 18 / 190 / 1.201 |
| Upgrades en zwaardere mechs na 10 / 100 / 600 uur | 62 / 140 / 241 | 70 / 156 / 280 |
| Dollars die overblijven | 0% | 1% |

- **Het tempo blijft bijna gelijk.** Rustige spelers merken weinig. Fanatieke spelers brengen ongeveer 10% minder Kaiju's groot, omdat trainen voor hen naar verhouding meer tijd kost.
- **Slopen loont.** Wie twee keer zo vaak aanvalt, komt na 600 uur op niveau 51 in plaats van 46, maar brengt minder Kaiju's groot.
- **Nog niet meegerekend:** de nieuwe aanvallen. Zonder die blijven Mech Cores voor ruim 80% liggen en Alloy voor ongeveer 40%. Hun prijzen moeten dat opvangen.

**Het model kent alleen de eerste twee gebieden.** Het spel heeft er nu vijf, en de buit volgt de kracht van het leger. Deze cijfers moeten dus opnieuw voordat de bedragen in het spel komen.

**Dit is een vereenvoudigde berekening, geen bewijs.** Vergelijk de kolommen met elkaar en niet met het echte spel. Vóór de bouw moet het echte rekenscript, [Simulate.luau](Simulate.luau), dit in Studio bevestigen.

## Aanpak

| Fase | Wat | Klaar wanneer |
| --- | --- | --- |
| **1. Basis los van voeren** | Alleen de Habitat, Hatchery en het platform groeien mee, tijdens de film. De rest verdien of koop je. RC komt in deze fase nog uit voeren | Van 0 tot 3.200 XP voeren verandert alleen bij Adult en Evolved iets, en alleen die drie. De grootste Hatchling past in de eerste Habitat |
| **2. Trainen en verdienen** | Duel met de Hatchling-mech in de Habitat, trainingsteller, dollars uit slopen, lengte in plaats van XP, slot op het dorp. RC uit voeren verdwijnt **in dezelfde stap** | Een nieuwe speler koopt de Turbo Press vóór zijn eerste aanval, zonder RC uit voeren |
| **3. Meer mechs en nieuwe aanvallen** | Eigen mechs voor Adult en Evolved, steeds zwaardere mechs, uitbreidingen voor de drie aanvallen. Tot dan traint elke fase tegen een vergrote eerste mech | De grootste Evolved van elke soort traint zonder iets te raken. Het echte rekenscript klopt met de nieuwe aanvallen |
| **4. Uitleg en balans** | Doelen volgen wat de speler heeft gedaan, twee balken in beeld, bedragen bijstellen, meetpunten | Testers kunnen zeggen waar voeren, trainen en geld voor zijn |

Haal RC niet eerder weg dan dat de eerste training werkt. Haal de kracht pas uit het lab als zwaardere mechs die kunnen geven: dat hoort bij fase 3. Anders heeft een nieuwe speler weer niets te kopen.

### Bestaande spelers

- **Niemand wordt zwakker.** Elke Kaiju en elke Titan krijgt bij het laden training gelijk aan zijn groei, tot 3.200 punten.
- Gekochte Sharper Claws en Thicker Scales blijven staan als verslagen zwaardere mechs.
- RC wordt één op één dollars. Gebouwen en gebieden blijven open.
- Een nieuw ei begint op 0. Een Titan die nog niet klaar is met trainen, kan dat later afmaken.
- De save krijgt een nieuwe versie. Oude servers kunnen die niet lezen, dus **bij publiceren moeten alle servers tegelijk herstarten.**

### Wat er in de code verandert

| Onderdeel | Bestanden |
| --- | --- |
| Gebouwen | `FacilityConfig` (trappen, aankopen en `goal`), `Facility/init`, `Modules` |
| Voeren | `Feeding.server`, `Dynasty.meal`, `FeedingConfig`. De melding dat Willow Creek open is, komt voortaan na een training of aanval |
| Kracht | `Progression.stats` krijgt training als eigen waarde. Dat raakt alle aanroepen in `Dynasty`, `Roster`, `Profile`, `DiscoveryService`, `TestPanel` en de testscripts |
| Kracht uit het lab | `Research` (Might en Armor gaan eruit), `Progression.boost`, `Panels` |
| Toegang tot de stad | Nu op kracht, in `Progression`, `Dynasty`, `FacilityConfig` en `RampageHUD`, en ook via onderzoek in `Feeding.server`. Wordt: level, met een opgeslagen "ooit geopend" |
| Trainen | Nieuw duelsysteem op het eiland, `RampageConfig` (Hatchling), `Layout`, `FeedingMotion`, de bewegingen per soort |
| Slopen en aanvallen | `Rampage.server`, `RaidLoot`, `RampageHUD`, `Panels` (Workshop) |
| Opslag en metingen | `Profile`, `Persistence`, `Milestones` |

### Testen

1. Voeren van 0 tot 3.200 XP: geen dollars, geen level, en geen ander gebouw dan de drie die meegroeien.
2. Volledig getraind en volgroeid geeft dezelfde kracht als vandaag, voor elke soort.
3. Vanuit elke stand is er een volgend doel, en niemand kan zonder geld vastlopen. De controle in [Checks.luau](Checks.luau) moet training en dollars meenemen.
4. Alleen de allereerste training geeft dollars, ook na opnieuw meedoen. Een aanval geeft nooit level.
5. Geen enkele aankoop verandert zijn level of leven. Nieuwe aanvallen kosten altijd onderdelen uit de buit.
6. Oude saves laden zonder verlies van kracht, gebouwen, gebieden of saldo.
7. Schaalproeven uit [KAIJU_SCALE.md](../KAIJU_SCALE.md) in de Habitat: elke soort op zijn grootst tegen zijn mech, en de grootste Hatchling in de eerste Habitat.
8. Een Adult van level 4 kan Harborfields winnen. Hij heeft kracht 285, terwijl een nieuwe Adult nu 308 heeft. Lukt het niet, dan gaat het slot naar level 5 of 6, of wordt de eerste aanval makkelijker.
9. Vijf nieuwe spelers, zonder uitleg. Vraag daarna: "Hoe wordt hij groter? Hoe wordt hij sterker? Hoe kom je aan geld?"

Voeg ook Roblox' [economiemeting](https://create.roblox.com/docs/production/analytics/economy-events) toe. Die laat zien waar dollars vandaan komen en waar ze blijven.

## Wat dit betekent voor het Jimmy-document

Het document beoordeelt place-versie 26. Een deel is daarna [al hersteld in de code](../Jimmy-Test/JIMMY-TEST.md).

| Punt | Stand |
| --- | --- |
| .01 duimstick, .02 camera, .03 borden en poppetje | Hersteld |
| .05 eerste hap, .06 eerste groei, .07 toekomstbeeld | Hersteld. Eerste hap op 13 seconden, het doel is 10 |
| .10 tekst en knoppen op de telefoon | Grotendeels hersteld. Profielpaneel en overlappende labels nog niet |
| .04 begeleiding die volgt wat je doet | Deels. **Fase 4** |
| .08 oefenplek om te slopen | Wordt het duel met de mech. **Fase 2**. Er zijn geen gebouwen om op te oefenen |
| .09 eerste upgrade | De Turbo Press is er. **Fase 2** zorgt dat je hem met je eerste training verdient |
| .11 meetpunten | Deels. **Fase 4** |
| .12 echte toestellen, .13 echte spelers | Open. Na fase 2 |

Het document wil nieuwe inhoud bevriezen tot het begin goed is. Dit plan past daarbij: het voegt geen soorten of gebieden toe. Fase 3 is wel nieuwe inhoud en hoort dus na een test met spelers.

## Risico's

| Risico | Wat we eraan doen |
| --- | --- |
| Trainen voelt als een klus | Rondes van 30 seconden, hoogstens drie per fase, en goed vechten maakt het korter |
| Drie mechs maken kost veel tijd | Eerst één mech, en pas verder als kinderen dat duel leuk vinden |
| De mech lijkt op een vijand | Eigen kleur, bokshandschoenen, en hij komt uit je eigen vloer |
| Voeren voelt leger zonder geld | De groei zelf groter laten voelen: hap, geluid en zichtbaar zwellen |
| Twee balken zijn te veel | De krachtbalk pas tonen bij de eerste training |
| Alleen nog aanvallen loont te veel | Zonder training kom je niet hoger, want een aanval geeft geen level. Dollars na fase 2 opnieuw meten |

## Besluiten voor jou

**Gekozen**

- De kernlus: voeren, trainen, slopen, upgraden, tot het nieuwe ei er is.
- Trainen geeft alleen kracht, slopen geeft alleen buit. Met onderdelen bouw je nieuwe aanvallen.
- Trainen is vechten tegen een mech, in de Habitat, met een eigen mech per fase.
- Het nieuwe ei komt als de Kaiju volgroeid is én één aanval heeft gewonnen.
- De titel wordt "Grow Your Kaiju, Destroy Cities".
- De namen: **Dollars** in plaats van RC, **Kaiju Base** in plaats van Research Facility, en lengte in meters in plaats van XP.

**Nog open**

1. **Wat vragen de drie steden** aan level, en wat leveren ze op? Volgt uit de nieuwe berekening.

**Test dit eerst zonder te bouwen,** met drie tot vijf kinderen. Laat de losse schermen zien: [voeren](schetsen/1-feed.jpg), [trainen](schetsen/2-train.jpg), [slopen](schetsen/3-smash.jpg) en [upgraden](schetsen/4-upgrade.jpg). Laat de overzichtsplaat pas daarna zien, want daar staan de antwoorden op.

1. Wat gebeurt er als je hier drukt?
2. Hoe wordt hij groter? Hoe wordt hij sterker?
3. Waar komen de dollars vandaan, en wat doe je ermee?
4. Leg de vier schermen op volgorde. Wat doe je daarna?
5. Alleen de titel: wat voor spel is dit?

Raden de meeste kinderen dit goed, dan klopt de lus. Of spelers door de huidige lus echt afhaken, is niet gemeten: er heeft nog geen echte speler gespeeld.

## Bronnen

Eigen code en documenten op `main` van 24 december 2026. Verder:

- Roblox: [economie in balans](https://create.roblox.com/docs/production/game-design/balance-virtual-economies), [kernlus](https://create.roblox.com/docs/production/game-design/core-loops) en [economiemeting](https://create.roblox.com/docs/production/analytics/economy-events)
- *Digimon World*: [spelgids](https://www.video-games-museum.com/en/faqs/Playstation/26217-Digimon-World.pdf) en [training in het latere Next Order](https://www.cbr.com/digimon-world-next-order-training-guide/)
- *Dragon City*: [beginnersgids](https://deetlist.com/dragoncity/pages/beginners-guide) en [geldsoorten](https://www.supercheats.com/guides/dragon-city/currency)
- Aangeleverd: Jimmy Experience, P-UX01, versie 1.0 van 23 december 2026
