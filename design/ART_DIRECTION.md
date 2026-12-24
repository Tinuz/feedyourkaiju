# Feed Your Kaiju! · Art direction 1.0

**22 december 2026 · Cinematic Stylized Low-Poly · Roblox Studio**

Gebruik deze handleiding bij het ontwerpen, implementeren en beoordelen van scènes. De nummers verwijzen naar de bijbehorende pagina’s in de PDF. De afbeeldingen en module zijn beschikbaar in het bijbehorende ontwikkelpakket.

## 02. Richting · Een eiland dat je wilt ontdekken

De speler ziet een mysterieus ei binnen handbereik. Een waterval stort langs basalt naar zee. Daarachter beweegt een onderzoeksschip door het rif. Dat is het eerste speelbeeld van Feed Your Kaiju!

*Beeld in het ZIP-pakket · Eiland, verblijf, machine, dorp en stad · `references/world.png`*

### Wat vaststaat

Ontwerp in Cinematic Stylized Low-Poly. Gebruik grote gefacetteerde vlakken, rijke kleur, duidelijke schaduwen en zorgvuldig gegroepeerde details. Laat zichtbare bouwstuds, plastic speelgoedglans en uniforme blokrasters weg. De term stud blijft in dit document de Roblox-maateenheid.

### Wat de beelden bepalen

De startillustratie bepaalt de eerste blik. De overzichtsplaat bepaalt hoe een uitgebouwde basis, het verblijf en de productie bij elkaar horen. De oude plattegrond telt alleen mee voor de functie en nabijheid van ruimtes. De illustraties tonen ontwerpintenties. Behoud de bestaande Voltide-rig, animaties, economie en spelregels.

### Wat je mag afstellen

Kleurrollen en herkenningstekens gelden in alle gebieden. Afstanden, timings, verhoudingen en prestatiedoelen zijn startwaarden voor een speeltest. De gebiedsnamen na Harborfields zijn werknamen. Behoud bestaande interne zone-ID’s.

> **Beslisregel**  
> Los conflicten op in deze volgorde. Eerst de werking en leesbaarheid van de actie, daarna de herkenbaarheid van Voltide, vervolgens de identiteit van de plek en als laatste de aankleding.

## 03. Richting · Leeswijzer voor de AI-coder

Begin met één speelbare scène. Beoordeel die met de gewone spelcamera en de HUD aan. Een overzicht vanuit de lucht is een aanvullende controle.

| Onderdeel | Pagina’s |
| --- | --- |
| Richting | 2–3 |
| Beeldtaal | 4–6 |
| Research Island | 7–10 |
| Voltide & voeding | 11–13 |
| Aanvalswerelden | 14–19 |
| Spelregie | 20–23 |
| Interface | 24–25 |
| Techniek | 26–28 |
| Kleurregister | 29–34 |
| Overdracht | 35 |

### Opdracht bij elke wijziging

Lees eerst de relevante hoofdstukken. Zoek de bestaande modellen, configuratie, interactiepunten en eigenaarschap van de spelstatus. Leg een vooropname vast. Wijzig de kleinste herbruikbare set onderdelen die het beoogde beeld oplevert.

### Wanneer werk klaar is

Lever dezelfde uitsnede voor en na, de gebruikte kwaliteitsstand en een lijst met afwijkingen. Scheid een ontwerpbeeld, een Studio-opname en een meting op een fysiek toestel. Benoem ontbrekende assets precies.

> **Eerste opdracht**  
> Bouw de startplek, inclusief ei, kustlijn en eerste voerroute. Laat daarna dezelfde plek zien met de volwassen Voltide en alle huidige upgrades.

## 04. Beeldtaal · Eerst de vorm, dan het detail

Neem uit Relic Rampage de uitgesproken rotsvlakken, verzadigde voorgrond en koelere verte mee. Gebruik de dorps- en stadsreferenties om te bepalen wat mensen op die plek doen.

### Bouw in drie formaten

| Formaat | Wat het doet | Voorbeeld bij de processor |
| --- | --- | --- |
| Groot · 70% | Vorm en functie, zichtbaar op afstand | Donker chassis, trechter links, tanks achterop |
| Middel · 25% | Richting en gebruik | Gele klemmen, pijpbocht, band naar het verblijf |
| Klein · 5% | Schaal en gebruikssporen | Handgreep, peilmarkering, drie bouten bij een luik |

Deze verhouding beschrijft visueel gewicht. Verdeel het detail ongelijk. Houd de ondergrond bij een interactie rustig. Plaats kleine spullen bij een werkbank, in een nis of langs een stoeprand.

### Regels voor de vorm

Techniek krijgt een brede voet, afgeschuinde hoeken, een verzonken middenvlak en een zichtbare aansluiting. Begin met een afschuining van 3 tot 6% van de kortste paneelzijde. Gebruik één duidelijke lichtvangende rand. Laat kleine naden weg als ze op mobiel flikkeren.

Natuur krijgt asymmetrische groepen. Bouw een rotspartij uit een groot gekanteld hoofdblok, een gebroken richel en losse voetstenen. Wissel hoogte en draairichting. Geef bladkronen een vlakke onderzijde in schaduw en drie ongelijke, naar het licht gerichte volumes.

### Voorbeeld van een correctieronde

Een machine oogt als een blauwe kubus. Trek de invoer naar voren, verlaag de uitloop en maak de tank hoger dan de kap. Test het silhouet in één kleur. Voeg pas daarna materiaal en indicatielicht toe.

> **Controle**  
> Verklein een opname tot 320 pixels breed. De speler moet het ei, de voermachine en de uitgang aan hun omtrek kunnen onderscheiden.

## 05. Beeldtaal · Kleur die de speler helpt

Gebruik kleur samen met vorm en beweging. Een groene boom is decor. Een oogstbare plant heeft bovendien een volle bladkrans en een kort pluksymbool binnen bereik.

| Kleur | HEX | Betekenis | Vorm |
| --- | --- | --- | --- |
| Bio | #A5DF45 | Oogsten | Open bladkrans met bladsymbool |
| Feed | #FF842D | Voeren | Oranje facetbol met vlakke voet |
| Charge | #28E4F2 | Energie | Smalle lijn met één lopende puls |
| Build | #FFB72E | Investeren | Hoekklem met steeksleutel |
| Lab | #B981FF | Onderzoek | Zeshoekige cassette met kern |
| Danger | #FF5362 | Gevaar | Driehoek en gesloten getande rand |
| Safe | #5BE5AF | Extractie | Twee open pijlen door een poort |

### Verdeling per beeld

Begin bij een faciliteit met ongeveer 60% rustige omgevingskleur, 30% contrasterende bouwelementen en 10% accenten. Laat één object het helderste kleine licht in beeld krijgen. Bij de start is dat de scheur in het ei. Tijdens een aanval heeft de waarschuwing voorrang.

### Twee soorten geel en oranje

Build zit op klemmen, gereedschap en technische upgrades. Feed vormt het hele volume van een eetbare portie. Een oranje portie blijft rond en heeft geen metalen band. Technische buit heeft een hoekig metalen frame. Houd beide objecten in grijswaarden herkenbaar.

### Voorbeeld van een foute lezing

Een actieve tank achter Voltide lijkt een tweede paar rugvinnen. Verlaag de helderheid van de vloeistof, draai de tank uit de zichtlijn en behoud alleen een klein Charge-peilstreepje.

> **Kleurbeheer**  
> HEX en RGB zijn invoerwaarden in sRGB. Licht, materiaal en nabewerking veranderen de uiteindelijke pixel. Vergelijk bij gelijk licht en corrigeer eerst de oorzaak van het verschil.

## 06. Beeldtaal · Materialen en afwerking

Elk materiaal heeft een herkenbare rand, een eigen reactie op licht en een reden om op die plaats te zitten. Gebruik de matte basis als referentie voor de rest.

| Onderdeel | Basis en accent | Bouwrecept |
| --- | --- | --- |
| Basalt | Basalt / Shelf | Grote vlakke breukvlakken. Leg Shelf op enkele uitstekende richels. Houd spleten donker. |
| Blad en gras | Canopy / Leaf / Sunleaf | Massieve kronen met vlakke facetten. Grassprieten alleen rond een voet, steen of padrand. |
| Gevelplaat | Ceramic / Hull | Mat gebroken wit, brede rand, donkere terugliggende voeg. Laat bevestigingen op de hoeken samenkomen. |
| Staal | Hull / Steel / Rim | Eén lichte, hard afgetekende rand op constructieve delen. Bewaar glans voor assen en zuigers. |
| Glas | Ocean / Lagoon | Donker gekleurd raamvlak met een bleke reflectiestrook. Doorzichtig glas waar de inhoud telt. |
| Energie | Charge / Ice | Gekleurde kern met smalle lichtrand. Laat de behuizing donker om de capaciteit afleesbaar te houden. |
| Zand en aarde | Sand / Clay | Brede onregelmatige kleurvlakken. Voeg karrensporen toe bij een bocht of laadplaats. |
| Schubben | ScaleDeep / Scale | Platen overlappen in de richting van de staart. Gebruik een helderder bovenvlak op kop en schouder. |

### Uitwerking in Studio

Begin met een mat effen proefmodel. Vergelijk SmoothPlastic voor egale geverfde vlakken, Metal voor blootliggende delen en Neon voor een smalle lichtbron. Kies op basis van het zichtbare resultaat. Beperk gedetailleerde materiaalkaarten tot nabije objecten waar ze verschil maken.

### Voorkom storende patronen

Bak een klein rooster of een reeks bouten in een gedeelde textuur. Vermijd een apart onderdeel per klinknagel. Controleer herhaling op lange wanden, z-fighting op markeringen en donkere naden tussen identieke modules.

> **Controle**  
> Zet de gloed uit en bekijk de scène bij neutraal licht. Glas, metaal, steen en loof moeten elk nog een eigen uiterlijk hebben.

## 07. Research Island · Het eerste speelbeeld

De camera kijkt vanaf de schouder van de onderzoeker naar het ei. Een vrij pad verbindt beide. Links begint de voerroute. Rechts blijft de oceaan open.

*Beeld in het ZIP-pakket · De eerste seconde op Research Island · `references/spawn.png`*

### Compositie vanaf de spawn

Gebruik schermcoördinaten vanaf linksboven. Richt op het midden van het ei bij x 50–56% en y 43–52%. Zet de avatar links van het midden, rond x 25–32%. Het ei beslaat circa 24–34% van de beeldhoogte. Houd de rechter derde vrij voor de rotsboog en de zee.

### De eerste beweging

Laat het ei zacht pulseren. Een paar seconden later breekt een golf bij de boog. Houd de waterval continu in beweging. Geef de speler onmiddellijk controle. De eerste actie is uitbroeden. Toon hooguit één korte aanwijzing bij de voet van het ei.

### Op een smaller scherm

Behoud ei, pad en ten minste één herkenningspunt aan zee. Laat de buitenste begroeiing uit de uitsnede vallen. Verplaats uitleg die de schaal bedekt. Plaats de camera terug achter de speler zodra die zelf draait.

> **Test**  
> Start zonder geluid op een nieuw profiel. De speler kan binnen 5–10 seconden de broedactie starten. Meet daarna de eerste echte beet, met als streefwaarde minder dan een minuut vanaf spawn.

## 08. Research Island · Het eiland bepaalt de horizon

Bouw de kust, het rif, de toppen en de watervallen al in de eerste fase. De gebouwen groeien later mee. De opvallendste vormen van de kust blijven vanaf het pad herkenbaar.

**Lokale kleuren**  
Ocean `#105896` · Lagoon `#18BBC4` · Foam `#D9FAF1` · Sand `#F4DCA4` · Basalt `#374760` · Leaf `#65AC3F`

### Vorm het eiland van ver naar dichtbij

Laat de kust een gebroken halve maan vormen. Links rijzen twee ongelijke basaltpieken uit zee. Water valt over ten minste twee terrassen naar de lagune. Rechts kadert een open rotsboog de oceaan. Laat vanuit de lagune diepblauw water ónder de boog zichtbaar.

### Werk met vier afstanden

| Afstand | Element en beweging | Begrenzing |
| --- | --- | --- |
| Voet van het pad | Blad, steen, bloemen en een lage rand | Niets tussen avatar en ei |
| Speelvlak | Gras, voerdek, tanks, laboratorium | Rustig vlak achter kop en rug |
| Eilandrand | Klif, palm, aanlegsteiger, waterval | Losse silhouetten met lucht ertussen |
| Horizon | Oceaan, wolken, verre vogels | Geen vasteland of aangrenzende percelen in het openingsbeeld |

### Water en leven

Bouw de overgang van Sand via Lagoon naar Ocean geleidelijk op. Toon rotsen onder ondiep water. Plaats gebroken stroken Foam waar golven basalt raken. Een afgemeerde boot deint zacht. Een varende boot laat alleen tijdens het varen een kort kielzog achter.

> **Rondgang**  
> Draai vanaf het dek helemaal rond. Werk ook de achterkant van de boog, de uitstroom van de waterval en de bodem onder de steiger af. Controleer het uitzicht opnieuw na elke grote bouwfase.

## 09. Research Island · Routes en schaal

Gebruik het verblijf als vast oriëntatiepunt. De speler kan vanaf de processor de bek van Voltide zien en vanaf de werkplaats de inzetpoort herkennen.

| Positie | West | Midden | Oost |
| --- | --- | --- | --- |
| Achter | Biomass Field | Deployment Gate | Loot Intake |
| Centraal | Oogstpad | Kaiju Habitat | Facility Workshop |
| Aan de voorzijde | Food Processor | Feeding Deck links en Hatchery rechts | Research Lab |
| Aan zee | Kust | Spawn en aanlegsteiger | Rotsboog |

Voerroute van veld via processor naar voerdek en verblijf. Technische route van losplaats naar werkbank en onderzoek. Alleen upgrades verbinden beide routes.

### Afstanden voor de eerste proefopstelling

| Traject of maat | Startwaarde | Controle in de speelbare scène |
| --- | --- | --- |
| Spawn naar ei | 6–10 studs | Loop rechtdoor zonder tegen een reling te botsen. |
| Oogst naar invoer | 10–18 studs | Eén korte oversteek vanaf de dichtstbijzijnde plant. |
| Uitvoer naar voerdek | 6–12 studs | Behoud zicht op portie en kop tijdens de hele route. |
| Pad voor de speler | 8–12 studs vrij | Test ook draaien met een volle stapel op de rug. |
| Inzetpoort | Minimaal 1,3 × W | Meet W over de breedste bewegende houding die passeert. |

Meet tussen de echte interactiepunten. Gebruik de volledige animatie om ruimte voor poten, hoorns en staart te bepalen. Laat het verblijf uitbreiden aan de achterzijde, zodat de voedselroute kort blijft.

> **Uitzondering**  
> De broedplek mag naar de zuidrand schuiven om het openingsbeeld te halen. Behoud de aansluiting op het verblijf. Laat geen teleport of trap nodig zijn voor de eerste beet.

## 10. Research Island · Van buitenpost tot complex

Behandel iedere uitbreiding als een herkenbare verandering van functie, vorm en activiteit. Bouw op vaste aansluitpunten en laat de speler zijn eigen route terugvinden.

| Aanleiding | Fysieke wijziging | Wat de speler eraan ziet |
| --- | --- | --- |
| Nieuw profiel | Eén broedsokkel, klein veld, één tank, lage observatiepost | Ei centraal. De rest van het eiland blijft natuur. |
| Veld verbeterd | Tweede terras, irrigatieboog en andere bladkrans | Nieuwe grondstof herkenbaar aan vorm en groeiplaats |
| Processor verbeterd | Tweede tank, langere uitvoer of tweede pers volgens functie | Meer opslag via echte vakken, hoger tempo via kortere cyclus |
| Adult bereikt | Poort in basalt opent. Werkbank en losplaats worden bereikbaar. | Speler ziet de route naar de eerste aanval. |
| Eerste buit terug | Kisten staan aan de losplaats. Werkbank toont betaalbare upgrade. | Buit eindigt aan de technische zijde. |
| Onderzoek beschikbaar | Glazen bovenbouw, paarse monsterhouders en schotel | Onderzoeksinteractie verschijnt alleen bij werkende functie. |

### Montage in het zicht van de speler

Laat een nieuw apparaat van onder naar boven opbouwen. Voet vergrendelt, kap sluit, één lamp gaat aan. Probeer 0,7–1,3 seconde. Laat het gebruik direct volgen uit de bevestigde serverstatus. Speel de montage uitsluitend bij een nieuwe aankoop en nooit opnieuw bij inloggen.

### Houd de plek herkenbaar

Houd de onderrand van het verblijf laag. Breid het lab naar de zijkant uit. Laat tussen schotel, hangar en toppen duidelijke stukken lucht. Beperk nog niet beschikbare modules tot een vloerplaat of open landschap.

> **Afhankelijkheid**  
> Zorg dat veld en machine in beide aankoopvolgordes werken. De eerste inzetpoort mag geen buit uit een eerdere aanval vereisen. Voer geen extra faciliteitslevel in voor de presentatie.

## 11. Voltide & voeding · Van biomassa naar een hap

De speler moet aan de machine zien wat erin gaat, waar de verwerking plaatsvindt en wat eruit komt. Het voerdek ligt direct na de uitvoer.

**Lokale kleuren**  
Hull `#20364C` · Ceramic `#F4EAD4` · Build `#FFB72E` · Charge `#28E4F2` · Bio `#A5DF45` · Feed `#FF842D`

### Eén machine, drie herkenbare vormen

Maak de open trechter breed en schuin. Laat bladeren boven de rand uitsteken. Geef de pers een zwaar middendeel. Plaats daarachter een tank met vloeistofniveau. Laat de uitvoer laag eindigen in vakken met ronde porties. Richt de band op het voerdek.

| Toestand | Zichtbaar gedrag | Volgende handeling |
| --- | --- | --- |
| Leeg | Open, lege trechter en stilstaande pers | Bladicoon bij invoer |
| In bedrijf | Eén slag per echte cyclus, oplopende meter | Vrij bewegen of verder oogsten |
| Gereed | Echte porties in zichtbare vakken | Pak één of een stapel |
| Vol | Band staat stil, laatste vak is gevuld | Laat aantal en capaciteit zien |

### Bijzondere voeding

Geef een overcharged portie een gespleten bovenrand en een bliksemsymbool. Toon bij de eerste vondst het effect uit de actuele configuratie. Behoud de gewone oranje basisvorm. Geen willekeurige kleuren op standaardvoer.

> **Controle**  
> Een betere grondstof blijft herkenbaar als plant. Een Mech Core past visueel bij een werkbank. Laat geen van beide als direct eetbare portie in de bek verdwijnen.

## 12. Voltide & voeding · De speler herkent zijn Voltide

Behoud de vorm van de snuit, de lijn van de rug en de richting van de vinnen door alle groeifasen heen. Het warme oog geeft de speler een plek om naar te kijken.

**Lokale kleuren**  
ScaleDeep `#0D324B` · Scale `#116876` · ScaleLight `#218F99` · Belly `#EAC993` · Iris `#FFD14B` · Charge `#28E4F2`

### Wat blijft en wat verandert

| Vorm | Silhouet en houding | Reactie op de speler |
| --- | --- | --- |
| Egg | Donkere facetten, selectieve lichtnaden | Kleine kanteling en één heldere puls bij benaderen |
| Hatchling | Relatief grote kop, lage rug en korte pas | Volgt de portie met de ogen en zet een stap dichterbij |
| Adult | Brede borst, dragende poten en langere nek | Verplaatst gewicht, buigt de kop naar het dek |
| Evolved | Sterkere ruglijn en uitgesproken energiepatroon | Beweegt zwaarder, een golf loopt langs de vinnen |

### Het contactmoment

Laat het oog eerst op de hand reageren. Draai daarna nek en bek naar het voer. Laat de worp het bewegende mondpunt volgen. Sluit de kaak bij contact, verwijder dan het voerbeeld en toon de werkelijke beloning. Verlaag een grote stapel in beeld zodra die de kop afdekt.

> **Modelbehoud**  
> De bestaande vormen in ReplicatedStorage.VoltideForms zijn leidend voor anatomie en rig. Gebruik het concept voor uitstraling en licht. Een nieuwe lichaamsbouw vraagt een afzonderlijk modelbesluit.

> **Modelbesluit Voltide, 23 december 2026**  
> Na de art direction review krijgt Voltide per groeifase een eigen lichaam, op dezelfde tien gewrichten. Het ontwerp staat in [HERONTWERP.md](Voltide/HERONTWERP.md). Tot de 3D artist het goedkeurt en het is geïnstalleerd, blijven de vormen in VoltideForms leidend in het spel.
>
> **Modelvoorstel andere archetypen, 24 december 2026**  
> De acht andere archetypen hebben op dezelfde manier drie eigen lichamen per soort gekregen. Het ontwerp staat in [HERONTWERP.md](Kaiju-Redesign/HERONTWERP.md). Tot de 3D artist het goedkeurt, is dit een voorstel. De basismodellen en Mantyx blijven zoals ze zijn.

## 13. Voltide & voeding · Vier momenten met een eigen ritme

Het uitkomen voelt persoonlijk. Adult laat gewicht voelen. Evolved maakt de kracht tot in de omgeving zichtbaar. Het ei verraadt alleen de kleur van de energie.

| Moment | Voorbereiding | Hoogtepunt en terugkeer |
| --- | --- | --- |
| Ei gevonden · 0,7 s | Kleine lichtpuls aan de voet | Licht loopt naar één schaalnaad. De camera blijft bij de speler. |
| Hatched · 1,8 s | Kantel het ei naar de speler. Laat de naad kort oplichten. | Schalen wijken. De hatchling kijkt op en volgt de hand. Eerste oogstpunt komt in beeld. |
| Matured · 2,4 s | Kop omlaag, poten zetten zich breed. Bladeren bewegen naar buiten. | Toon de volwassen borst naast een bekende reling. De eerste zware stap laat water kringen. |
| Evolved · 3,2 s | Breng omgevingsgeluid kort terug. Laat de staart beginnen met laden. | Energie loopt naar de kop. Trek uit tot boog, schouders en vinnen samen zichtbaar zijn. Eindig bij de nieuwe actie. |

### Een beet van 0,8 seconde als proef

| Tijd | Beeld | Geluidsaccent |
| --- | --- | --- |
| 0–0,18 s | Blik en bek richten zich op de worp. | Een korte inademing |
| 0,18–0,48 s | Portie volgt de boog. Kaak opent vlak voor contact. | Luchtverplaatsing |
| 0,48–0,64 s | Bek sluit, portie verdwijnt, kop veert terug. | Doffe hap, één heldere beloningstoon |
| 0,64–0,80 s | Nek ontspant. Volgende portie kan in beeld. | Afloop zonder stapeling |

### Aansluiten op spelstatus

Behandel de tijden als montagevoorstel. Stem af op de bestaande cadans en animatie-events. Eén bevestigde faseovergang geeft één presentatie. Bewaar bij een overgang midden in een stapel de resterende hoeveelheid. Laat overslaan en opnieuw verbinden nooit een tweede beloning veroorzaken.

> **Toegankelijk**  
> Bij minder beweging blijven vormwisseling, oogcontact en eindpose overeind. Sla camerazwiep, trilling en beeldvullende flits over. Maak elke langere presentatie direct overslaanbaar.

## 14. Aanvalswerelden · Schaal die je kunt voelen

Laat een tractor, straatlamp en deur in alle gebieden dezelfde maat houden. De speler ervaart groei doordat bekende objecten steeds verder onder Voltide verdwijnen.

### Stel de maat één keer vast

Gebruik H voor de gemeten hoogte van Adult in rust, W voor de grootste breedte van de toegelaten vorm in beweging en L voor de lengte inclusief staart. Bepaal de maat in de gevechtsscène. De spelersavatar in de basis en de bevolking in de aanvalsgebieden hebben een eigen schaalreferentie.

| Referentie | Proefmaat | Voorbeeld bij H = 16 studs |
| --- | --- | --- |
| Voetganger | 0,09–0,12 × H | 1,4–1,9 studs hoog |
| Personenauto | 0,22–0,30 × H | 3,5–4,8 studs lang |
| Woning tot nok | 0,40–0,65 × H | 6,4–10,4 studs hoog |
| Winkelblok | 0,9–1,5 × H | 14,4–24 studs hoog |
| Metropooltoren | 4–8 × H of hoger | 64–128 studs of hoger |

### Test de grootste vorm

Reserveer op de hoofdroute ten minste 1,5 × W vrije breedte en op een gevechtsplein circa 2 × L voor draaien. Meet de staartboog en controleer aanvallen op hoeken. Gebruik in de verte smallere straten als decor. Houd een geplande route herkenbaar aan ondergrond en breedte.

### Diepte vanaf de rug

Plaats een bewegend klein object op de voorgrond, een bereikbaar doel in het midden en een herkenningspunt aan de horizon. Laat tussen de grote volumes lucht open. Bouw een bocht zo dat de speler het volgende herkenningspunt ziet vóór het vorige uit beeld gaat.

> **Vaste vergelijking**  
> Leg Adult en Evolved op hetzelfde kruispunt vast met gelijke lens en vaste referentieauto. Laat bij een terugkeer naar het dorp het verschil in kracht en formaat intact.

## 15. Aanvalswerelden · Harborfields Village

Aan de ene kant van het erf wordt geoogst. Aan de andere kant zie je waar de oogst naartoe gaat. Volg de weg langs de molen tot aan de vissershaven.

**Lokale kleuren**  
Barn `#B94C3D` · Wheat `#E8B853` · Clay `#B57B4B` · Leaf `#65AC3F` · Ocean `#105896` · Porch `#F1E5CC`

### Eerste aanblik

Begin op een lage heuvel. Een houten hek verdwijnt schuin het dal in. De rode schuur staat links van de weg. De windmolen steekt vrij af tegen de lucht. Een boot beweegt in de verte door een strook koudblauw water.

### Aankleding en dagelijks leven

Maak drie erven met verschillende functies. Zet een silo en combine bij het graan, een plukladder tussen de fruitbomen en transportkisten voor de kas. Laat een tractor keren aan het eind van een rij en de sproeiers na elkaar aangaan.

### Reactie en speelruimte

Bij nadering vliegen vogels op en rijdt de tractor naar de erfuitgang. Een kapotte silo verliest graan en laat een gebroken voet achter. Houd de eerste verdediger zichtbaar tussen lage gebouwen. Leg technische buit bij machines en opslag.

> **Cameratest**  
> Controleer door de ogen van de speler of de molen boven de daken uitkomt, de eerste tegenstander leesbaar is en het dorp voorbij het eerste erf verder lijkt te lopen.

## 16. Aanvalswerelden · Willow Creek Town

Een rustige rivier verdeelt de woonwijken. Een bus voert de blik langs veranda’s naar winkels en de klokkentoren. De watertoren blijft boven de bomen zichtbaar.

*Beeld in het ZIP-pakket · Willow Creek, Ironhaven en Nova Prime · `references/districts.png`*

**Lokale kleuren**  
Sage `#82AA80` · Porch `#F1E5CC` · River `#4588AB` · Barn `#B94C3D` · Leaf `#65AC3F` · Window `#FFD58C`

### Eerste aanblik

Laat een lage heg en een gekleurde auto de bocht van de straat aangeven. Zet de klok bij de winkelstraat en de watertoren aan de woonrand. De rivier verbindt beide via een brug. Laat een tweede route langs het park lopen.

### Aankleding en dagelijks leven

Varieer dakrichting, luiken, garages en gebruik van de tuinen. Eén huis krijgt een fiets en moestuin, een ander een basketbalring en open garage. Een bus remt bij een halte. In de avond brandt licht in enkele ramen, met donkere verdiepingen ertussen.

### Reactie en speelruimte

Laat het alarm van straat tot straat reizen. De bus verlaat de route, winkels sluiten, een knipperend schildsegment maakt de koppeling met de generator zichtbaar als die mechaniek actief is. Gebruik het park als open uitwijkruimte.

> **Cameratest**  
> Bij dag én schemer zijn de twee torens uit elkaar te houden. Een speler kan het schild, de bron en een vrije omweg tegelijk vinden zonder drie zwevende tekstlabels.

## 17. Aanvalswerelden · Palmshore City

De zee geeft ruimte. De hotels zorgen voor hoogte. Volg de diagonale lijn van de boulevard tot het reuzenrad op de pier.

**Lokale kleuren**  
Peach `#F39974` · Mint `#74D6BC` · Lilac `#B89ADA` · Lagoon `#18BBC4` · Sand `#F4DCA4` · Ceramic `#F4EAD4`

### Eerste aanblik

Begin langs het water met een palmblad aan de rand. Een speedboot kruist de voorgrond. Houd een strook zee naast de gevels open en laat de skyline achter de hotels koeler en lichter worden. Plaats het reuzenrad tegen lucht.

### Aankleding en dagelijks leven

Wissel gebogen art-decogevels af met verticale hotelborden, zonneluifels en terrassen. Maak een fietsstrook, parkeerplaatsen en een taxistandplaats. Laat een taxi stoppen, het rad langzaam draaien en een parasol in de wind bewegen.

### Reactie en speelruimte

De boulevard loopt leeg. Het rad remt geleidelijk af. Op de pier schakelen witte lampen over op richtinggevende signalen. Houd strand en boulevard als twee leesbare routes. Maak de kade visueel duidelijk voordat de speler het water bereikt.

> **Cameratest**  
> Beweeg van de dichte winkelstraat naar het strand. De horizon moet in één vloeiende beweging opengaan. Controleer dat palmen de actieve aanvalswaarschuwing niet afdekken.

## 18. Aanvalswerelden · Ironhaven City

De speler kijkt onder een geel treinstel door naar een drukke haven. Een hoge rode hangbrug bepaalt de horizon. Baksteen en donker staal geven de straten gewicht.

**Lokale kleuren**  
Brick `#A84E3C` · Bridge `#D7623D` · Rail `#F3C046` · Steel `#526A80` · Ocean `#105896` · Ceramic `#F4EAD4`

### Eerste aanblik

Gebruik trappen en luifels om het oog vanaf een bakstenen hoekpand naar het spoor te leiden. Achter het spoor komen kranen, de brug en een vrachtschip los van elkaar in beeld. Maak de brug visueel groter dan het viaduct.

### Aankleding en dagelijks leven

Geef elk blok een eigen dak. Combineer een watertank met ventilatie, óf een onderhoudstrap met waslijnen. Laat een kraan een container laden. De trein rijdt door het beeld, gevolgd door een korte strook bewegende schaduw.

### Reactie en speelruimte

Schakel bij onderbroken spoor het volgende treinstel buiten beeld uit. Een beschadigde kraan stopt. Reserveer een draaiplein bij de terminal. Laat de speler kiezen tussen de open kade en een beschutte doorgang langs de pakhuizen.

> **Cameratest**  
> Loop met Evolved onder of langs het viaduct. Behoud zicht op de voeten, de volgende verdediger en de uitgang. Laat een te lage passage fysiek en visueel consequent afgesloten.

## 19. Aanvalswerelden · Nova Prime Metropolis

Hoog boven Voltide doorbreekt één toren de skyline. Aan het einde van het plein hangt een amberkleurige kern tussen twee spitsen.

**Lokale kleuren**  
Dusk `#252659` · Twilight `#6C61A8` · Window `#FFD58C` · Charge `#28E4F2` · Build `#FFB72E` · Hull `#20364C`

### Eerste aanblik

Kader de gespleten toren met twee donkere zijgevels. Geef hem een vrije achtergrond van violetblauwe lucht. Een trein kruist op halve hoogte. Een tweede lijn loopt lager en verdwijnt achter een gebouw. Laat de voorgrond breed en rustig.

### Aankleding en dagelijks leven

Gebruik mat donkerblauw voor grote vlakken. Bouw groepen van warme ramen met donkere tussenstukken. Plaats verlichte lijnen alleen op belangrijke verbindingen. Kleine drones volgen een vaste baan buiten de kijkrichting van de speler.

### Reactie en speelruimte

Toon de activering van de verdediging als een golf die vanaf de toren langs de wijken trekt. Een uitgeschakeld segment sluit zijn lichtlijn. Bewaar rood met een scherpe, driehoekige contour voor directe aanvallen. Laat twee ontsnappingsroutes vrij.

> **Cameratest**  
> Zet alle reclame en achtergrondgloed tijdelijk uit. De kern, een vijandelijke aanval en de extractieroute moeten afzonderlijk te herkennen blijven. Controleer dit ook op lage grafische kwaliteit.

## 20. Spelregie · Een wereld die reageert

Begin elke aanval met iets dat al bezig is. Een tractor keert, een bus remt af of een boot trekt een spoor. Laat diezelfde activiteit veranderen wanneer Voltide verschijnt.

### Eén straat, vier toestanden

| Toestand | Beweging en beeld | Geluid en spelinformatie |
| --- | --- | --- |
| Normaal | Bus stopt, terras is in gebruik, luifel beweegt. | Bandengeruis, bestek en een korte haltebel. |
| Detectie | De dichtstbijzijnde wandelaar kijkt op. De bus remt. Duiven vliegen uit. | Plaatselijk valt de muziek van het terras stil. |
| Alarm | Mensen wijken uit, luiken sluiten, verkeer rijdt van de straat weg. | Een korte sirene en een zichtbaar signaal aan de gevel. |
| Nasleep | De straat is leeg. Een defect bord dooft. Ramen zijn donker. | Wind en een los rammelend paneel blijven hoorbaar. |

### Laat het gebeuren waar de speler kijkt

Koppel de reactie aan afstand en bestaande dreigingsstatus. Laat een aangrenzende wijk enkele tellen later reageren. Plaats evacuatiepunten achter een hoek of buiten de speelruimte. Geef burgers geen beloningswaarde, doelmarkering of zichtbare verwonding.

### Variatie die de weg herkenbaar houdt

Houd straten, hoofdgebouwen en silhouetten vast. Varieer bij een volgend bezoek de bezetting van het terras, kleuren van luifels, verkeersfase en geluidsmomenten. Laat een trein nooit uit het niets verschijnen in een vrij zichtveld.

### Sluit de cyclus

Een kapot station laat geen reizigers meer ontstaan. Een voertuig rijdt niet door een ingestorte gevel. Herstel bij een nieuwe aanval de toestand van de hele wijk, inclusief licht, routes en achtergrondgeluid.

> **Test**  
> Neem tien seconden op zonder de speler te bewegen. Zoek een nabije actie, een activiteit in de middengrond en beweging in de verte. Na detectie verandert minimaal één van die drie zichtbaar.

## 21. Spelregie · Schade, dreiging en buit

De speler moet tijdens een zware inslag nog kunnen zien waar het gevaar begint, waar de buit ligt en langs welke route ontsnappen mogelijk is.

### Bouw een gebouw in herkenbare delen

| Fase | Voorbeeld van een schuur | Voorbeeld van een kantoor |
| --- | --- | --- |
| Intact | Nok, brede deuren, laaddak en strobalen | Ramenritme, plint, hoekpijlers en dakkast |
| Geraakt | Luik hangt scheef. Eerste planken ontbreken. | Eén raamgroep dooft en een gevelplaat schuift weg. |
| Zwaar beschadigd | Dak knikt aan één zijde. Balken worden zichtbaar. | Een verdieping ligt terug. Pijlers blijven leesbaar. |
| Ingestort | Lage voet, gebroken kap en een stuk deur | Herkenbare plint met getrapt puin |

Koppel schadebeelden aan bestaande toestanden. Gebruik een verwisselbaar model met enkele korte brokstukken. Verwijder bijbehorende reclame, rookbronnen en zwevende uitrusting. Laat puin de buit, het ontwijken en de route naar extractie vrij.

### Vijanden en aanvallen

Een lichte eenheid is smal, laag en beweegt in korte versnellingen. Een zware eenheid krijgt brede schouders en een trage draai. De Guardian heeft een hoog centraal silhouet en één herkenbare kern. Geef aanloop, inslag en herstel elk een andere pose. Teken het echte gevaarvlak met een scherpe, rood omrande vorm en naar binnen lopende markeringen.

### Buit als fysieke beloning

Toon Alloy Scrap als twee gebundelde profielen, Energy Cell als een cilinder in een kooi, Research Module als een zeshoekige cassette en Mech Core als een gespleten metalen ring. Deze namen zijn voorbeelden. Koppel elk model aan het bestaande item-ID. Gebruik een smal voetlicht. Laat een opgepakt item precies één keer verdwijnen na bevestiging.

> **Volgorde in beeld**  
> Een actieve gevarenzone staat bovenaan, daarna Voltide en vrije grond, vervolgens buit en tenslotte stof of vonken. Controleer de zwaarste inslag met een buitobject in hetzelfde beeld.

## 22. Spelregie · Camera en belichting

Kies de lens en lichtval in het speelbare beeld. Verplaats een storende lamp of boom eerst in de wereld. Gebruik een cameracorrectie als de speler zelf achter een object terechtkomt.

| Situatie | Verticale beeldhoek als startpunt | Compositie |
| --- | --- | --- |
| Eerste spawn | 58–65° | Ei bij midden, speler linksonder, kustlijn rechts. |
| Voeren | 52–60° | Hand en bek gescheiden. Houd de volledige boog in beeld. |
| Rondlopen | 60–70° | Toon een bruikbaar stuk pad, ook vlak voor een deur. |
| Aanval | 66–76° | Laat vóór de poten ruimte voor een waarschuwing en uitwijkroute. |
| Eerste aankomst | 55–65° | Een korte beweging langs een herkenningspunt. Binnen 3–5 s terug naar speelcamera. |

### Licht per locatie

| Locatie | Zon en sfeer | Bewaar contrast op |
| --- | --- | --- |
| Eiland | Hoge schuine zon, koele rots, warme zandreflectie | Schil tegen de waterval |
| Dorp | Lage ochtendzon dwars op de rijen | Rode schuur en molenwieken |
| Stadje | Warm strijklicht, koele rivier, losse raamlichten | Veranda en kruispunt |
| Kuststad | Helder zonlicht met zachte verte | Bleke gevel tegen blauwe lucht |
| Havenstad | Lange dwarsschaduwen onder het spoor | Gele trein en rode brug |
| Metropool | Blauw uur, warme ramen, koele schaduw | Dreiging op de vloer tegen lichtreclame |

### Afregeling

Begin zonder nabewerking. Kies lichtinval en belichting. Voeg vervolgens afstandsnevel, kleurcorrectie en als laatste zachte gloed toe. Houd de rand van het ei scherp. Sla vorige camera- en lichtinstellingen op en herstel ze bij vertrek, overslaan of respawn. Houd ze per speler gescheiden.

> **Aankomst**  
> Laat een eerste korte camerabeweging direct overslaan. Start het aanvalsvenster en schade pas bij overdracht van controle. Ga bij herhaalbezoek meteen naar de speelcamera.

## 23. Spelregie · Effecten met een duidelijke oorzaak

Elke actie heeft een korte voorbereiding, een moment van contact en een zichtbaar gevolg. Stem effecten af op de bevestigde actie en het oppervlak dat geraakt wordt.

| Gebeurtenis | Voorbereiding en contact | Restbeeld en duur als proef |
| --- | --- | --- |
| Plukken | Bladeren buigen naar de hand. Een enkele bladvorm beweegt mee. | Een afgeknipte kroon blijft tot echte hergroei. |
| Pers klaar | Klem sluit, drukmeter slaat uit, klep opent. | Eén puls van 0,25 s. Portie blijft fysiek liggen. |
| Voetstap | Poot zakt iets door bij contact. | Gras buigt of water kringt 0,4–0,8 s. |
| Claw Rift | Schouder draait. Een dunne gebogen lichtlijn volgt de klauw. | Snel uitdovende snede. Geen permanent lichtspoor. |
| Quake Slam | Gewicht zakt. Radiale breuk volgt de echte trefzone. | Enkele zware scherven en laag stof, circa 0,6 s. |
| Stormbreuk | Lading loopt van rug naar kop. Silhouet blijft donker. | Korte kern van Ice met Charge-rand. Doof vóór de volgende waarschuwing. |
| Extractie | Dubbele open pijl en poort lichten op bij beschikbaarheid. | Bevestigingspuls na de bevestigde afrekening. Schakel terug naar basisgeluid. |

### Geluid helpt bij schaal

Combineer bij een zware stap een lage klap met een herkenbaar materiaalgeluid. Geef de speler een korte bevestiging voor een portie. Maak de laatste hap van een reeks iets voller. Verlaag achtergrondgeluid tijdens een waarschuwing. Beperk gelijktijdige herhalingen van identieke klanken.

### Bescherm de invoer

Houd de trefferregistratie los van visuele vertraging. Beperk gelijktijdige deeltjes per camera. Schakel schudden en felle pulsen uit bij minder beweging. Geef iedere belangrijke audiomelding ook een zichtbaar teken.

> **Werkvolgorde**  
> Bouw eerst silhouet, timing, vloerindicatie en eindtoestand. De uitgebreide VFX en reveals zijn een regievoorstel voor de latere productiefase. Behoud bestaande aanvalsnamen en spelwaarden.

## 24. Interface · Een HUD die het spel vrijlaat

Gebruik een rustige donkerblauwe ondergrond met één dominante actie. Houd de kop van Voltide, de worp en de grond vóór zijn poten zichtbaar.

Voorbeeld met fictieve waarden. Links staan VOLTIDE, ADULT, Growth 840 / 1,700 XP en 4 portions ready op Ink. Rechts staan de gele primaire knop “Feed stack × 4” met donkere letters en de secundaire actie “Feed one”. Laat de balk de werkelijke verhouding tonen.

### Typografie en ruimte

Gebruik een stevige smalle schreefloze letter voor gebiedstitels en een open schreefloze letter voor acties en getallen. Barlow Condensed Bold en Inter zijn vormreferenties. Kies een goed leesbaar lettertype uit het project. Bewaar hoofdletters voor korte titels. Zet hoeveelheden in cijfers met gelijke breedte.

| Element | Startmaat op mobiel | Voorbeeld in de Engelstalige spelinterface |
| --- | --- | --- |
| Gebiedstitel | 24–30 px vet | Harborfields |
| Primaire actie | 18–22 px vet | Feed × 4 |
| Status en voorraad | 16–18 px | Processor full · 10/10 |
| Secundair label | 14–16 px | Next harvest |

### Bediening

Werk op een raster van 8 px met minimaal 12 px binnenruimte. Begin met een aanraakvlak van 48 × 48 px. Respecteer de veilige schermrand en de ruimte voor springen en de joystick. Wissel toetsen, controllerknoppen en touchsymbolen mee met het actieve invoerapparaat.

> **Leesbaarheid**  
> Hanteer als eigen doel minimaal 4,5 op 1 voor tekst. Op een dekkende Ink-achtergrond haalt Paper 16,3 op 1 en Mist 11,3 op 1. Test het uiteindelijke scherm ook tegen wit schuim en donkere rotsen.

## 25. Interface · Informatie per spelmoment

Laat een speler zonder uitleg zien wat er nu kan gebeuren. Toon nieuwe systemen wanneer ze bruikbaar zijn. Tekstvoorbeelden zijn in het Engels en horen in de lokalisatielaag.

| Moment | Toon | Laat verdwijnen zodra |
| --- | --- | --- |
| Eerste bezoek | Ei met één actie “Hatch” | Het uitkomen is bevestigd. |
| Oogsten | Blad en “Harvest”, daarna werkelijke draaglast | De plant leeg is of de speler wegloopt. |
| Machine | “Load” bij invoer, “Collect” bij uitvoer | De bijbehorende voorraad op is. |
| Voeren | “Feed” en “Feed stack” met echt aantal | De reeks start. Toon dan alleen wat resteert. |
| Upgrade | Huidige en nieuwe functie, prijs, bezit, tekort | De speler koopt of het paneel sluit. |
| Gevecht | Gezondheid, aanvalsgereedheid en tijdelijke dreiging | De aanval is afgehandeld. |
| Terugkeer | Behouden buit en eventuele extractiebonus apart | De speler naar de werkbank gaat of sluit. |

### Drie verschillende soorten voortgang

De levensfase bepaalt de vorm van Voltide. Het blijvende niveau en de krachtcategorie horen bij het profiel. De tijdelijke dreiging hoort bij de aanval en daalt terug bij terugkeer. Geef ze verschillende namen en iconen. Bij maximale fysieke grootte kan het niveau blijven groeien volgens de actieve configuratie.

### Werkbankvoorbeeld

“Second tank” met een silhouet van de machine vóór en na. Daaronder “Storage 10 → 20” en “Alloy Scrap 8/12”. Maak de ontbrekende vier onderdelen zichtbaar met een lege inkeping en de tekst “Need 4 more”. Gebruik echte gegevens. Laat ook zien waar de grondstof te vinden is.

### Bedieningsfeedback

Geef focus een dubbele lichte rand. Toon bij onvoldoende voorraad het tekort. Laat een bevestiging maar één keer verschijnen. Koppel een schermpijl aan de bereikbare rand van een zone en haal die na de actie meteen weg.

> **Test**  
> Vergroot de tekst met 30%, speel zonder geluid en controleer bediening met touch en controller. Houd cijfers, actie en foutmelding tegelijk leesbaar. Test de langere Nederlandse vertaling.

## 26. Techniek · Eén bron voor alle kleurwaarden

De meegeleverde module ArtTokens.luau bevat 49 benoemde kleuren en semantische verwijzingen. Plaats hem in de gedeelde projectstructuur en pas het require-pad aan op de werkelijke Rojo-indeling.

```luau
-- Voorbeeld in een script naast ArtTokens
local Art = require(script.Parent.ArtTokens)
local function setTankLamp(lamp, running)
    lamp.Color = running and Art.Role.Power or Art.Color.Steel
    lamp.Material = running and Enum.Material.Neon
        or Enum.Material.SmoothPlastic
end
```

### Regels voor de implementatie

Geef een asset met meerdere materialen afzonderlijk aanspreekbare kleurvlakken. Laat de kleur van een lamp de werkelijke status volgen. Houd decoratieve emissie zwakker dan een actieve melding. Controleer geïmporteerde kleuren en texturen voordat je een tint over het hele model legt.

### Een module verwisselen

Houd het interactiepunt en de invoer buiten het verwisselbare siermodel. Leg de pivot op de vloer bij de voorzijde. Gebruik dezelfde lokale assen en verbindingspunten in elke variant. Maak varianten voor leeg, actief en vol wanneer die zichtbaar verschillen.

| Voorbeeldnaam | Verantwoordelijkheid |
| --- | --- |
| FoodProcessor_T02 | Model met vaste voet, herkenbare invoer en bereikbare uitvoer |
| Input / Output / FX_Port | Lokale aansluitpunten voor overdracht en lichteffect |
| Collision / Visual | Eenvoudige spelvorm en apart vervangbaar zichtmodel |
| Damaged / Ruin | Schadevarianten met dezelfde basispositie als het intacte gebouw |

> **Grenzen**  
> De server bepaalt bezit, voorraad, groei, schade, buit en ontgrendelingen. De client presenteert materiaal, geluid en timing. Herstel bij opnieuw laden de huidige toestand zonder de beloning te herhalen.

## 27. Techniek · Detail waar het verschil maakt

Bescherm de herkenbaarheid van de speelwereld op een klein scherm. Meet de invloed van animatie, transparantie, decor en vernietiging afzonderlijk.

| Detailniveau | Nabij | Middenafstand | Achtergrond |
| --- | --- | --- | --- |
| Gebouwen | Diepe kozijnen en luifel | Samengevoegde gevels | Silhouet en grote kleurvlakken |
| Bomen | Stam, kronen en enkele bladeren | Twee of drie kroonmassa’s | Groepen op de horizon |
| Verkeer | Bochten, remlichten en stops | Eenvoudige route | Enkele bewegingen in de verte |
| Water | Schuim, rimpels en rif | Grote kleurvlakken | Rustige horizonlijn |
| Schade | Puinmodel en enkele stukken | Eén zichtbaar schademodel | Alleen de veranderde omtrek |

### Kies wat als eerste verdwijnt

Verlaag bij drukte eerst de frequentie van verre beweging en het aantal losse scherven. Verminder daarna glaslagen, deeltjes en extra schaduwen. Bewaar de omtrek van de stad, het oog van Voltide, de interactievorm, de gevarenrand en elk echt buitobject.

### Praktische bouwregels

Hergebruik dezelfde basismesh voor terugkerende klemmen, bomen en kozijnen. Vermijd overlappende transparante lagen bij tanks, mist en glas. Geef verre figuranten een eenvoudige lokale route. Verdeel updates over meerdere frames. Stop effecten wanneer de eigenaar uit de scène verdwijnt.

### Meetplan voor de eerste build

Meet per toestel 60 seconden bij spawn, volle basis en maximale aanval. Doe drie herhalingen met dezelfde camera. Noteer p50 en p95 frametijd, geheugen, laadtijd tot bediening en pieken bij instorten. Begin met p95 tot 33,3 ms op het gekozen instaptoestel en 16,7 ms op de referentie-pc als ambities. Stel die na echte metingen bij.

> **Controle**  
> Herhaal vijf aanvallen met terugkeer. Noteer of instanties, actieve geluiden, events en geheugen blijven groeien na de opruimfase. Noteer fysiek toestel en Studio-emulatie afzonderlijk.

## 28. Techniek · Acceptatie in de speelbare build

Gebruik deze lijst bij iedere levering. Een conceptillustratie bepaalt de richting. Voor acceptatie telt het vastgelegde spelbeeld van dezelfde build.

| Opname | Slaagcriterium | Herstel bij een afwijking |
| --- | --- | --- |
| 01 Start | Ei, pad, zee en boog leesbaar zonder HUD. Eerste actie bereikbaar. | Verlaag beplanting en verleg zichtlijn. |
| 02 Eerste beet | Speler ziet de portie van band tot bek en herkent de beloning. | Scheid hand, stapel en kop in de camera. |
| 03 Uitbreiding | Twee verschillende upgrades zijn op vaste afstand te herkennen. | Verander silhouet en functie van elke variant. |
| 04 Groei | Dezelfde omgeving toont een duidelijk schaalverschil. | Behoud referentieobject en lens. |
| 05 Aankomst | Elk gebied heeft een herkenningspunt, beweging en eerste route. | Open een zichtlijn naar het doel. |
| 06 Alarm | Dezelfde straat verandert van gedrag na detectie. | Koppel reacties aan wijk en dreiging. |
| 07 Inslag | Gevaar, uitweg en echte loot blijven herkenbaar zonder geluid. | Verlaag effecten en onderbreek decor. |
| 08 Terugkeer | Buit komt één keer binnen. Eilandlicht, bediening en camera herstellen. | Ruim lokale effecten en verbindingen op. |

### Werkvolgorde

Begin bij het eiland en de voerroute. Maak Harborfields vervolgens als volledig speelbaar kwaliteitsvoorbeeld af. Beoordeel daarna het stadje en pas de bewezen bouwstenen toe op beide steden en de metropool. Gebruik een testprofiel voor vergrendelde gebieden. Bewaar de echte voortgangseisen.

### Bij de overdracht

Registreer build, zone, vorm, toestel, resolutie, kwaliteit, teststap, verwacht beeld, waarneming en correctie. Voeg een opname toe met dezelfde uitsnede vóór en na. Benoem ontbrekende modellen en niet-geteste toestellen.

> **Eindvraag**  
> Laat iemand zonder uitleg vijf seconden naar het speelbeeld kijken. Vraag waar die is, wat er beweegt en wat de eerstvolgende actie is. Noteer de letterlijke antwoorden.

## 29. Kleurregister · Techniek en interface

Gebruik Ink voor de donkerste tekstdrager. Maak diepe voegen met Hull. Laat Ceramic het licht vangen. Paper blijft beschikbaar voor scherpe schermtekst.

| Kleur | HEX | RGB | Toepassing |
| --- | --- | --- | --- |
| Ink | #0C1C30 | 12, 28, 48 | Donker vlak achter tekst en iconen |
| Hull | #20364C | 32, 54, 76 | Dragend frame, scharnieren en plint |
| Steel | #526A80 | 82, 106, 128 | Machinewand en steen in halfschaduw |
| Rim | #98AFC2 | 152, 175, 194 | Afgeschuinde rand aan de lichtzijde |
| Ceramic | #F4EAD4 | 244, 234, 212 | Matte kap, lichte gevel of balkonrand |
| Paper | #F5FAFF | 245, 250, 255 | Primaire tekst op Ink |
| Mist | #C2D4E1 | 194, 212, 225 | Secundaire tekst op Ink |
| Shadow | #112739 | 17, 39, 57 | HUD-paneel of terugliggende nis |

> **Gebruik**  
> Op Ink heeft Build een contrast van 9,9 op 1. Gebruik Ink als tekstkleur op een volle gele actieknop. Laat de lichte tekst op het donkerblauwe paneel staan.

## 30. Kleurregister · Acties en signalen

Gebruik een vorm naast elk signaal. De kleur van een decorstuk op zichzelf zegt niets over interactie.

| Kleur | HEX | RGB | Toepassing |
| --- | --- | --- | --- |
| Charge | #28E4F2 | 40, 228, 242 | Energie, actieve machine en puls in het ei |
| Ice | #9BF8FF | 155, 248, 255 | Kort hooglicht op energie of schuim |
| Build | #FFB72E | 255, 183, 46 | Technische investering, klem en upgrade |
| Feed | #FF842D | 255, 132, 45 | Geproduceerde portie, altijd een volle vorm |
| Bio | #A5DF45 | 165, 223, 69 | Oogstbare bladeren en veldroute |
| Lab | #B981FF | 185, 129, 255 | Onderzoek, in combinatie met een zeshoek |
| Danger | #FF5362 | 255, 83, 98 | Vijandelijke waarschuwing met contour |
| Safe | #5BE5AF | 91, 229, 175 | Extractiepoort, met open dubbele pijl |

> **Gebruik**  
> Versterk Danger met een gesloten, gekartelde rand. Teken Safe als een open doorgang. Gebruik bij een Energy Cell een metalen houder rond de energiekleur.

## 31. Kleurregister · Kust en vegetatie

Plaats drie groenwaarden in één groep. Houd de lichtste kleur boven op de kroon. Gebruik de kustkleuren in de volgorde van diep water naar strand.

| Kleur | HEX | RGB | Toepassing |
| --- | --- | --- | --- |
| Ocean | #105896 | 16, 88, 150 | Diep water voorbij de rifrand |
| Lagoon | #18BBC4 | 24, 187, 196 | Ondiepe lagune, matte waterkleur |
| Foam | #D9FAF1 | 217, 250, 241 | Gebroken schuimlijn aan de kust |
| Sand | #F4DCA4 | 244, 220, 164 | Zand en droog pad |
| Basalt | #374760 | 55, 71, 96 | Rotslichaam, onderbreek lange wanden |
| Shelf | #71859B | 113, 133, 155 | Zonvlak van de rots |
| Canopy | #166452 | 22, 100, 82 | Diepe bladeren en schaduw onder kroon |
| Leaf | #65AC3F | 101, 172, 63 | Middenvlak van tropische vegetatie |
| Sunleaf | #C2E551 | 194, 229, 81 | Lichtzijde van jonge bladeren |
| Bloom | #D362CF | 211, 98, 207 | Lokale bloemkleur, nooit een los lootbaken |
| Sky | #75C5EC | 117, 197, 236 | Daghemel en open kust |
| Haze | #B1D9E5 | 177, 217, 229 | Afstandskleur bij daglicht |

> **Gebruik**  
> Zet per groep hooguit een klein deel van de vegetatie in Bloom. Houd het rif lichter dan diep water en behoud donkere rotsen als anker.

## 32. Kleurregister · Voltide en het ei

Laat ScaleDeep tussen de platen zichtbaar. Beperk Iris tot het oog en Shell tot het ei. De energiebanen gebruiken Charge met een klein accent Ice.

| Kleur | HEX | RGB | Toepassing |
| --- | --- | --- | --- |
| ScaleDeep | #0D324B | 13, 50, 75 | Diepe naad en onderzijde vin |
| Scale | #116876 | 17, 104, 118 | Rugplaten en kop van Voltide |
| ScaleLight | #218F99 | 33, 143, 153 | Schoudervlak met licht |
| Belly | #EAC993 | 234, 201, 147 | Onderkaak en buikplaten |
| Iris | #FFD14B | 255, 209, 75 | Oog, een enkele warme focus |
| Shell | #1A426B | 26, 66, 107 | Eischaal, verwant aan de rugplaten |

> **Gebruik**  
> Stem het contrast van de bestaande skin af bij daglicht. Behoud de richting en opbouw van de vinnen. Beoordeel het profiel opnieuw tegen de oceaan.

## 33. Kleurregister · Land en kuststad

Gebruik per locatie één groep van drie kleuren als herkenning. Leen grond, hout, groen en metaal uit de gedeelde reeksen.

| Kleur | HEX | RGB | Toepassing |
| --- | --- | --- | --- |
| Barn | #B94C3D | 185, 76, 61 | Landelijke gevel |
| Wheat | #E8B853 | 232, 184, 83 | Rijp graan en veldranden |
| Clay | #B57B4B | 181, 123, 75 | Landweg en erf |
| Sage | #82AA80 | 130, 170, 128 | Veranda en luiken |
| Porch | #F1E5CC | 241, 229, 204 | Gevelhout en raamkozijnen |
| River | #4588AB | 69, 136, 171 | Rivier en brugomgeving |
| Peach | #F39974 | 243, 153, 116 | Hotelpleister en luifel |
| Mint | #74D6BC | 116, 214, 188 | Gevelbanden aan de kust |
| Lilac | #B89ADA | 184, 154, 218 | Hotelgevel in schaduw |

> **Gebruik**  
> Een gele taxi valt op tussen koele gevels. Laat de nabije luifels rustiger zodat de taxi zichtbaar blijft. Gebruik voor de haven in de verte een koelere toon.

## 34. Kleurregister · Haven en metropool

Gebruik de eerste drie voor Ironhaven en de laatste drie voor Nova Prime. Houd de tijdelijke gevaarkleur vrij van permanente gevelverlichting.

| Kleur | HEX | RGB | Toepassing |
| --- | --- | --- | --- |
| Brick | #A84E3C | 168, 78, 60 | Baksteen in havenwijk |
| Bridge | #D7623D | 215, 98, 61 | Brugconstructie |
| Rail | #F3C046 | 243, 192, 70 | Treincabine en stationsrand |
| Dusk | #252659 | 37, 38, 89 | Nachtelijke hoogbouw |
| Twilight | #6C61A8 | 108, 97, 168 | Avondlucht en verre torens |
| Window | #FFD58C | 255, 213, 140 | Bewoonde ramen, gebroken patroon |

> **Gebruik**  
> Laat de verlichte ramen slechts een deel van het gevelraster vullen. Gebruik bij de helderste toren een brede donkere rand rond de centrale kern.

## 35. Overdracht · Bestanden en technische naslag

Geef de AI-coder de inhoud van het pakket samen met de bestaande projectbestanden. Het Markdown-document is de tekstuele werkinstructie. De PDF geeft de overeenkomstige beelden, schema’s en kleurproeven.

| Bestand in het pakket | Toepassing |
| --- | --- |
| ART_DIRECTION.md | Plaats bij de projectdocumentatie. Volg de kleurrollen, de beschrijvingen en de acceptatietest. |
| ArtTokens.luau | Gedeelde kleurbibliotheek met Color3.fromRGB, zonder afhankelijkheid van spelstatus. |
| palette.csv | Exacte RGB-waarden, hexadecimale codes en Nederlandse gebruiksregels voor import of controle. |
| references/spawn.png | Startbeeld van de eerste sessie. |
| references/world.png | Uitgebouwde basis, verblijf, processor, Harborfields en Palmshore. |
| references/districts.png | Van boven naar beneden Willow Creek, Ironhaven en Nova Prime. |

### Technische naslag voor implementatie

- [Roblox Creator Hub · Color3 · fromRGB](https://create.roblox.com/docs/reference/engine/datatypes/Color3)
- [Roblox Creator Hub · Camera · FieldOfView](https://create.roblox.com/docs/reference/engine/classes/Camera)
- [Roblox Creator Hub · GuiService · ReducedMotionEnabled](https://create.roblox.com/docs/reference/engine/classes/GuiService)
- [Roblox Creator Hub · Rendering en prestaties](https://create.roblox.com/docs/performance-optimization/improve)

### Status van deze uitgave

De beelden zijn originele conceptillustraties voor het project. Eerdere beelden van Relic Rampage en de aangeleverde stads- en boerderijbeelden dienden als visuele referentie. De kleuren zijn gekozen ontwerpwaarden. De bestaande spelcode, rig, apparaten en prestaties zijn voor deze uitgave niet in Roblox Studio getest.

> **Versiebeheer**  
> Houd namen in de module, het CSV-bestand en de voorbeelden gelijk. Werk bij een wijziging ook de bijbehorende voorbeeldopname en het versienummer bij.
