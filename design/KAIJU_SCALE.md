# Feed Your Kaiju! — Schaalhandleiding voor de AI-coder

Versie 1.0 · 22 december 2026 · Aanvulling op `ART_DIRECTION.md`

Lees dit bestand vooraf bij wijzigingen aan soorten, groei, camera, collision, het verblijf of de aanvalsgebieden. In dit document gebruiken we dezelfde sectienummers als de pagina’s in de PDF.

## 1. Schaal van Kaiju en spelwereld

Gebruik deze handleiding naast ART_DIRECTION.md bij elke nieuwe Kaiju, groeifase, route en camera. Meet alles in Roblox-studs. Noteer maten altijd als hoogte × breedte × lengte.

**Schaalvergelijking in zijaanzicht.** Woning tot dakrand 6 hoog, Voltide bij Adult 15,1 hoog en 20,9 lang, watertoren 28 hoog, Voltide maximaal 40,6 hoog en 48,6 lang. De rechtopstaande proefsoort wordt 42 hoog en 30 lang. De kruiper begint op 12 hoog en 32 lang.

### De wereld blijft de meetlat

Zet dezelfde referentieauto en straatlamp in alle aanvalsgebieden. Behoud de fysieke maat van de Kaiju bij vertrek en terugkeer. In het dorp kijkt Voltide over de daken. In de metropool verdwijnt zijn silhouet tijdelijk tussen de torens. Zo voelt een nieuw gebied groter zonder dat de speler zijn groei kwijtraakt.

### Werkwijze per opdracht

1. Lees de huidige configuratie. Bepaal voor welke kleinste en grootste vorm je wijziging geldt. Start voor een nieuwe soort met de referentieprofielen op pagina 4.

2. Meet de modellen in rust en in beweging. Bouw een eenvoudige proefopstelling met de werkelijke doorgangen. Controleer het eiland én de aanvalswereld.

3. Test alle uitersten vanuit de spelcamera. Lever meetwaarden en opnamen op volgens pagina 10 en 11. Benoem onzekerheden als je alleen de broncode kon inspecteren.

> **Status van deze uitgave**  
> Voltide is de bestaande referentie. De andere soorten en ruimtematen zijn ontwerpvoorstellen voor Studio. Gebruik deze voor nieuwe proefbouw. Laat bestaande levels, saves en balans ongemoeid totdat een speeltest een concrete wijziging rechtvaardigt.

## 2. Voltide als referentiemodel

De bestaande groeicurve vormt het ijkpunt. Het gerapporteerde Adult-model op schaal 1 is circa 21 × 15 × 29. De Evolved-vorm meet circa 36 × 25 × 43. De breedtes en lengtes hieronder zijn afgeleid.

### Wat er nu in het prototype staat

|Fase|XP en schaalfactor|Hoogte × breedte × lengte|
|---|---|---|
|Egg|Voor uitbroeden, 1,00|6,38 hoog. Meet breedte en lengte in Studio.|
|Hatchling|0 tot 480, 0,80 tot 1,65|6,23 tot 12,85 hoog. Alleen op het eiland.|
|Adult bij inzet|480, 0,72|15,1 × 10,8 × 20,9|
|Adult bovengrens|Vlak voor 1.700, richting 1,22|25,6 × 18,3 × 35,4|
|Evolved bij start|1.700, 0,81|29,1 × 20,3 × 34,8|
|Evolved maximaal|Vanaf 3.200, 1,13|40,6 × 28,3 × 48,6|

De bovengrens van een fase is theoretisch. Op de overgang zelf gebruikt de code al de volgende vorm. Voor de hoogte gebruikt FeedingConfig 20,96 en 35,9. RampageConfig rekent met 21 en 36. Bij schaal 1,13 geeft dat respectievelijk 40,57 en 40,68. Meet de zichtbare rig voordat je dit verschil in code aanpast.

### Rekenvoorbeeld voor de grootste vorm

Bij Evolved zijn de geschatte breedte 25 × 1,13 = 28,25 en lengte 43 × 1,13 = 48,59. De cirkel voor beweging heeft een diameter van 2 × 7,1 × 1,13 = 16,046. Bij een gecentreerde houding kan het model aan elke kant circa 6,1 studs verder uitsteken.

### Houd groei en kracht los van elkaar

Behoud de maximumgrootte na 3.200 XP. De bestaande levelprogressie mag doorlopen. Controleer bij wijzigingen ook het bereik, de bewegingsstraal en de snelheid. Die gebruiken nu dezelfde groeifactor. Controleer de uiteindelijke gevechtswaarden in Progression.stats.

> **Let op de overgang**  
> Adult kan aan het einde iets langer zijn dan Evolved aan het begin. Vergelijk bij 1.699 en 1.700 XP de borst, hoogte en houding. Rek de staart of rig niet uit om iedere as kunstmatig te laten groeien.

## 3. Toelating en lichaamsbouw

Controleer de natuurlijke stand van elke inzetbare vorm vanaf Adult. De ondergrenzen gelden uitsluitend voor inzet op de grond. Ei en hatchling krijgen eigen maten die bij de broedplek en voerroute passen.

### Voorgestelde grenzen in rust

|Maat|Bereik in studs|Wat telt mee|
|---|---|---|
|H · hoogte|12 t/m 42|Ondergrond tot hoogste vaste punt, inclusief hoorns of vinnen|
|W · breedte|8 t/m 30|Volledige breedte, inclusief ingevouwen vleugels|
|L · lengte|16 t/m 60|Neuspunt tot uiterste staartpunt langs de lengteas|
|S · spanwijdte|Maximaal 80 bij vlucht|Tip tot tip bij volledige opening. Alleen voor gevleugelde soorten.|

Alle drie de grondmaten moeten binnen hun band vallen. Daarnaast moet H minstens 15 zijn of L minstens 32. Een lange kruiper van 12 × 14 × 32 voldoet. Een dier van 12 × 14 × 31 voldoet niet. Een goede uitslag vraagt vervolgens een bewegingsproef.

### Grootteklasse bij maximale groei

|Klasse|Hoogte als richtlijn|Gebruik|
|---|---|---|
|I · Compact|18 tot onder 23|Kleine, snelle jager|
|II · Medium|23 tot onder 28|Wendbare allrounder|
|III · Heavy|28 tot onder 34|Stevige vierpoter|
|IV · Giant|34 tot onder 39|Hoog en zwaar silhouet|
|V · Colossal|39 t/m 42|Voltide op volle grootte|

Ken de klasse per soort toe. Beoordeel bij langgerekte of brede soorten ook de lengte, breedte en visuele massa. Leg de reden voor afwijking vast. De klasse stuurt geen damage, zeldzaamheid, XP, dreigingsniveau of toegangsrecht.

> **Grensgeval**  
> Een lage maximale vorm onder 18 studs krijgt een gemotiveerde handmatige indeling als zij de grondregels haalt. Gebruik geen extra groeifactor om een klasse te bereiken.

## 4. Vormprofielen voor de proefbouw

Gebruik Voltide als bestaand ijkpunt. Maak daarnaast drie eenvoudige proefmodellen voor hoogte, lengte en breedte. Voeg een kleine jager toe om ook de ondergrens te toetsen.

### Profielen voor de proefbouw

|Lichaamsbouw|Eerste inzet|Eindmaat en zwaarste test|
|---|---|---|
|Kleine jager|15 × 8 × 16|18 × 10 × 24. Zicht in hoog gras en verkeer.|
|Rechtop|21 × 9 × 16|42 × 18 × 30. Poort, viaduct en camera.|
|Lang en laag|12 × 14 × 32|20 × 22 × 56. Achteruitlopen en staartboog.|
|Breed pantser|15 × 17 × 22|28 × 30 × 40. Krappe bocht en voordek.|
|Insectachtig|Te ontwerpen|24 × 24 × 32. Maximale spreiding van poten.|
|Gevleugeld|Te ontwerpen|30 × 18 × 38 gevouwen. Test openen en landen apart.|

### Drie verschillende visuele accenten

Bij een rechtopstaande soort bepalen borst en kop de hoogte. Houd de schouders leesbaar tegen de horizon. Bij een langgerekte soort bepaalt de afstand van snuit tot staart het silhouet. Laat de camera in bochten genoeg grond tonen naast de kop. Bij een brede soort zijn de buitenste poten en pantserplaten het eerste risico bij een hek.

### Kies één uniforme schaal

Pas één factor per groeistap toe op alle assen van dezelfde rig. Wil je van lichaamsbouw veranderen, ontwerp dan een passende volgende vorm. Houd het contact met de grond, het mondpunt en het draaipunt consistent bij de overgang.

> **Geen automatische correctie**  
> Een model buiten de band krijgt een concrete foutmelding met as, gemeten waarde en grens. Behoud zijn natuurlijke verhoudingen. Kies bewust een andere uniforme factor, een andere houding of een aangepaste route en test opnieuw.

## 5. Meet de rig in drie stappen

Meet in de lokale assen van het model. Gebruik één vaste voorwaartse richting en één vast grondvlak. Een gedraaid dier mag door zijn kijkrichting geen andere lengte krijgen.

### 1   Leg de rustmaten vast

Zet de productie-rig op een vlakke vloer in de afgesproken neutrale houding. Noteer pivot en grondcontact. Gebruik de zijwaartse X-as, de verticale Y-as en de lengteas Z. Projecteer de zichtbare uitersten in dit lokale assenstelsel. Bereken W = maxX − minX en L = maxZ − minZ. Bereken H vanaf de vloer tot maxY.

Laat onzichtbare roots, hitboxes, stof, flitsen en tijdelijke sierobjecten buiten de meting. Controleer het silhouet bij vervormende meshes ook met gemarkeerde uitersten aan neus, hoorns, schouders, poten en staart. Alleen een omhullende doos kan extra lege ruimte meetellen.

### 2   Meet de bewegingsruimte

Loop de volledige animaties door voor rust, wandelen, rennen, voeren, draaien, aanvallen en herstellen. Begin met 30 meetmomenten per seconde en controleer de uiterste poses apart. Registreer per actie links, rechts, voor, achter en boven ten opzichte van de bewegende pivot. Meet de draaicirkel aanvullend op de vloer.

|Gebruik|Vastleggen|Toepassen op|
|---|---|---|
|Stilstaan|H, W, L in neutrale pose|Toelating en visuele vergelijking|
|Passeren|W_pass en H_pass tijdens lopen|Rechte route en geopende poort|
|Draaien|R_turn vanaf draaipunt tot verste punt|Kruisingen en draaiplek|
|Aanval en vlucht|Bereik van pose, staart en vleugels|Vrije ruimte en camera|

### 3   Houd drie soorten grenzen apart

Het zichtmodel bepaalt de omtrek. De bewegingscollision bepaalt waar de speler kan lopen. De aanvals- en schadevolumes bepalen wat wordt geraakt. Toon de drie als afzonderlijke debuglagen. Hergebruik het visuele model nooit automatisch als volledig schadevolume.

> **Controle**  
> Draai de rig 90 graden en herhaal de lokale rustmeting. Onderzoek een wijziging in H, W of L. Maak onderscheid tussen een andere pose, een meetfout en een echte schaalwijziging.

## 6. Eén meetlat voor vijf gebieden

Gebruik de gewone avatar als menselijke maat op Research Island. Gebruik één verkleinde menselijke referentie in alle aanvalsgebieden. De Kaiju blijft fysiek even groot. Meet gebouwen vanaf maaiveld tot dakrand of nok zoals aangegeven.

### Vaste referenties voor nieuwe gebieden

|Element|Maat in studs|Controle|
|---|---|---|
|Voetganger|1,5–1,8 hoog|Dezelfde referentiefigurant in alle vijf zones|
|Auto en vrachtwagen|4–5 en 9–13 lang|Gebruik hetzelfde voertuig voor vergelijkingsbeelden.|
|Straatlamp en palm|5–7 en 8–14 hoog|Houd een deel van de kop vrij tegen de lucht.|
|Huis en boerderij|7–10 en 9–13 tot nok|Noteer muurhoogte apart van de totale hoogte.|
|Molen en watertoren|18–25 en 22–30 hoog|Meet tot hoogste wiek of vlag.|
|Appartement en kantoor|18–30 en 30–55 hoog|Controleer de verhouding tussen verdiepingen en deuren.|
|Wolkenkrabber en megatoren|60–120 en 120–200 hoog|Behoud open zichtlijnen tussen de torens.|

### Dominante bebouwing per gebied

|Gebied|Hoogte in studs|Wat de speler moet zien|
|---|---|---|
|Harborfields|6–12|Eerste Adult ziet de molen boven de daken. Een kleine jager blijft zichtbaar.|
|Breakwater|8–22|Woonblokken wisselen af met open pleinen en een hogere Spire.|
|Palmshore|15–40|Hotels omlijsten het zicht op zee en reuzenrad.|
|Ironhaven|25–70|Spoorlijn en brug geven ook op korte afstand diepte.|
|Nova Prime|50–150|Een hoge toren verdwijnt boven het beeld. Houd de grond en uitweg zichtbaar.|

> **Bestaande gebieden**  
> In de oude proef zijn de dorpsmuren 6 of 11 hoog en is de auto in de configuratie 6 lang. Controleer visueel vóór aanpassing. Behoud Breakwater als bestaande Town. De overige nieuwe gebiedsnamen zijn werktitels.

## 7. Ontwerp de vrije doorgang

Meet van obstakel tot obstakel, ook tussen uitstekende balkons, pijpen, palen en relingen. Een wegdek van 45 studs kan door een stoeprand of gevel een veel smallere bruikbare route hebben.

**Voorbeeld van vrije ruimte.** Op een rechte route van 45 blijft naast een gecentreerd lichaam van 30 aan elke kant 7,5 vrij. In een opening van 20 steekt een lichaam van 28,25 aan elke kant 4,125 door de rand.

### Maten voor de eerste proefbouw

|Onderdeel|Startmaat|Pas aan op basis van de grootste toegelaten vorm|
|---|---|---|
|Zijstraat|18–30 breed|Alternatieve route of doorbraak. Bied iedere soort een bruikbare hoofdroute.|
|Hoofdroute|45–55 breed|Kies minimaal 1,5 × W_pass, ook op het smalste punt.|
|Boulevard|60–80 breed|Houd ruimte voor ontwijken naast bewegende verdedigers.|
|Inzetpoort|40 breed × 50 hoog|Begin bij max(40, 1,3 × W_pass) en max(50, H_pass + 4). Controleer de inloop.|
|Gevechtsplein|100–120 vrije diameter|Begin bij max(100, 2 × L, 2 × R_turn + 4). Vergroot indien de meting dat vraagt.|
|Verblijf|120 × 120 bruikbaar|Pas de vrije draaiplek van het plein toe. Trek decor en water dat lopen blokkeert van de ruimte af.|

De getallen 4 en 100 in de formules zijn ontwerpmarges voor de proef. W_pass en H_pass zijn de grootste gemeten waarden tijdens passage van alle toegestane vormen. Een bocht vergt altijd een aparte test.

> **Rekenvoorbeeld**  
> Bij W_pass = 34 door een brede stap vraagt de hoofdroute 51 studs en de poort 44,2. Rond bij bouwen naar boven af. Een poort van 40 is dan te smal volgens de gekozen veiligheidsmarge.

## 8. Laat groei zichtbaar blijven

Toon dezelfde plek bij de eerste inzet en bij maximale groei. Een bekende lantaarn, deur of boot maakt het schaalverschil zichtbaar, ook als de camera achteruit moet.

### Research Island

Plaats de hatchling op korte afstand van het voerdek. Laat een groot dier de kop naar de speler brengen. Behoud de aansluiting tussen hand, voerboog en bewegende bek. Test de kleine kop achter een volle stapel en de grote kop onder de camerarand. Schuif de achterwand van het verblijf op bij groei. Houd veld, processor en voerdek op dezelfde korte route.

### Spelcamera en vergelijking

|Beeld|Instelling als vertrekpunt|Voorwaarde|
|---|---|---|
|Voeren|52–60° verticale beeldhoek|Hand en bek gescheiden, hap zichtbaar|
|Vrij bewegen|60–70°|Pad en volgende actie zichtbaar bij elke draai|
|Aanval|Begin met de huidige beeldhoek van 62°|Test 66–76° als alternatief bij geblokkeerd zicht. Vergelijk op dezelfde locatie.|
|Schaalcontrole|Vaste positie en lens|Referentieauto op gelijke afstand bij Adult en maximaal|

Gebruik voor de speelcamera een volgpunt op de romp. Combineer hoogte met breedte en lengte bij de bepaling van de volgafstand. Kijk bij een lage soort iets verder vooruit. Houd een brede schouder of opgeheven staart uit de zichtlijn. Laat de camera na een obstakel rustig terugkeren.

### Massa zonder vertraagde bediening

Geef het eerste grondcontact direct feedback. Laat zware poten een tweede, lage dreun veroorzaken. Water rimpelt vanaf het raakpunt, stof volgt de grond en brokstukken vallen terug. Houd invoer en schade synchroon. Gebruik voor grote soorten een langere uitloop van het effect in plaats van extra invoervertraging.

> **Cameraproef**  
> Controleer een draai van 180° langs een gevel, lopen onder een viaduct en achteruitlopen door de poort. Laat de speler de aanvalsvloer en een vrije uitwijkroute zien. Herhaal met weinig effecten en zonder cameratrilling.

## 9. Controleer de onder- en bovengrens

Gebruik dit voorbeeld bij het valideren van een asset in de ontwikkelomgeving. Geef de werkelijke maten mee, vóór afronding. Voer de controle uit bij de eerste inzet, aan weerszijden van iedere overgang en bij maximale groei.

```luau
local function within(x, lo, hi)
    return type(x) == "number" and x >= lo and x <= hi
end

-- Alleen voor een inzetbare grondvorm in rust.
local function checkGround(h, w, l)
    if not within(h, 12, 42) then return false, "height" end
    if not within(w, 8, 30) then return false, "width" end
    if not within(l, 16, 60) then return false, "length" end
    if h < 15 and l < 32 then return false, "presence" end
    return true, "measure_motion"
end

assert(checkGround(15, 8, 16))
assert(checkGround(12, 14, 32))
assert(not checkGround(12, 14, 31))
assert(not checkGround(41, 31, 48))
```

### Een uitslag verwerken

Log soort, fase, XP, pose, meetas, gemeten waarde en toegestane band. De uitkomst measure_motion betekent dat de rustmaat past. Test daarna de toegestane bewegingen, inclusief een eventuele vleugelspanwijdte van maximaal 80. Deze voorbeeldfunctie wijzigt geen rig, profiel of serverstatus.

### Voorstel voor een soortprofiel

|Gegeven|Vastleggen|Eigenaar|
|---|---|---|
|Identiteit|speciesId, formId, modelVersion|Bestaande soort- en vormconfiguratie|
|Rustmaat|height, width, length, wingspan|Gemeten per vorm en schaalfactor|
|Beweging|passWidth, passHeight, turnRadius|Grootste waarde per geteste animatie|
|Spel|moveRadius, hitVolumes, attackReach|Bestaande serverlogica met eigen balans|
|Presentatie|cameraAnchor, mouthAnchor|Lokale punten in de rig|

> **Integratie**  
> Gebruik de bestaande XP-curve als enige bron voor groei. Pas de factor één keer toe op de oorspronkelijke maat. Vermenigvuldig nooit een al geschaalde meting opnieuw met dezelfde factor.

## 10. Bouw eerst een schaalproef

Gebruik een tijdelijke Studio-opstelling met eenvoudige volumes en één echte rig. Vervang proefvormen later door de geanimeerde modellen. Houd de test buiten de normale progressie en verwijder de proefbediening uit de productieversie.

### Opstelling

Maak een vlak met een raster om de 5 studs. Plaats dezelfde auto, een huis met een nok van 9, een watertoren van 28 en een toren van 120. Bouw een zijstraat van 18, een hoofdroute van 45, een haakse bocht, een poort van 40 × 50 en een vrij plein van 120. Voeg een verschuifbare wand toe voor een negatieve proef.

### Testmatrix

|Proef|Uitvoering|Geslaagd als|
|---|---|---|
|S1 · Klein|Jager 15 × 8 × 16 tussen auto en huizen|De kop blijft herkenbaar. Verkeer en loot zijn afzonderlijk leesbaar.|
|S2 · Hoog|42 × 18 × 30 door poort en onder brug|Hoofd en hoorns blijven vrij. De camera herstelt na passeren.|
|S3 · Lang|20 × 22 × 56 en grensproef L = 60|Geen staart door een vaste gevel bij keren en achteruitlopen.|
|S4 · Breed|28 × 30 × 40 bij 90° en 180°|Schouders en poten blijven vrij op de hoofdroute.|
|S5 · Voltide|479, 480, 1.699, 1.700, 3.199, 3.200 en 3.500 XP|Juiste fase, inzet vanaf Adult en gelijke eindmaat bij 3.200 en 3.500.|
|S6 · Te krap|Laat een brede rig een vaste opening van 18 naderen.|Geen doorgang dwars door de wand. Een omweg of echte doorbraak is mogelijk.|
|S7 · Terugkeer|Voer, vertrek, val aan, pak buit op en keer terug.|Na terugkeer kloppen soort, fase, afmetingen en camerabediening.|

### Herhaal onder belasting

Voer de proeven uit met HUD op pc en mobiel, eerst in de proefopstelling en vervolgens per toegankelijk gebied. Test een intacte straat en dezelfde straat na instorting. Voeg voor vliegers een afzonderlijke opstijg-, vouw- en landingsproef toe.

> **Afkeuren**  
> Een correcte route vraagt geen handmatige zoom, reset, ongemerkte krimp of passage door een vaste gevel. Documenteer elke bewuste uitzondering voor zacht decor zoals gras.

## 11. Lever bewijs per model en gebied

Een nieuwe soort is pas ruimtelijk beoordeeld als het team de maten, de zichtbare spelbeelden en de meetcondities naast elkaar kan leggen. Een ontwerpcontrole met proefblokken is een eerste stap.

### Registreer per testronde

|Onderdeel|Inhoud voor het testrapport|
|---|---|
|Context|Build of commit, zone, rigversie, fase, XP, toestel, kwaliteit, resolutie en cameralens|
|Maten|H × W × L in rust, W_pass, H_pass, R_turn, bewegingsdiameter en eventueel spanwijdte|
|Beeld|Zijaanzicht bij vaste lens, bovenaanzicht van de draai en echte spelcamera met HUD|
|Resultaat|Geslaagd, afgekeurd of niet getest, met reden en verwijzing naar opname|
|Herstel|Oorzaak, gewijzigde maat of pose en uitkomst van de herhaling|

### Voorbeeld van een bruikbare bevinding

“Breakwater, Evolved, 3.200 XP. De proefdoorgang is 20 studs breed. De berekende bewegingsdiameter is 16,046. De geschatte zichtbare breedte is 28,25. Risico op doorsnijding van de muur. Meet de loopanimatie en test een andere hoofdroute.” Dit is een rekenvoorbeeld. Het zegt niets over de feitelijke straatbreedte in Breakwater.

### Projectbronnen

- [FeedingConfig.luau](https://github.com/Tinuz/feedyourkaiju/blob/main/src/shared/FeedingConfig.luau) — Groeifasen, drempels en schaalfactoren
- [RampageConfig.luau](https://github.com/Tinuz/feedyourkaiju/blob/main/src/shared/RampageConfig.luau) — Vormprofiel, botsingsstraal en camera
- [Progression.luau](https://github.com/Tinuz/feedyourkaiju/blob/main/src/shared/Progression.luau) — Uiteindelijke gevechtswaarden
- [P-D02.1 · Studio-test](https://github.com/Tinuz/feedyourkaiju/blob/main/design/P-D02.1/TEST-REPORT.md) — Oorspronkelijke rigmaten en dorpsreferenties
- [P-D03.1 · Studio-test](https://github.com/Tinuz/feedyourkaiju/blob/main/design/P-D03.1/TEST-REPORT.md) — Maximale fysieke groei en progressie

### Plaats in de projectdocumentatie

Bewaar KAIJU_SCALE.md naast ART_DIRECTION.md. Gebruik dit hoofdstuk als uitwerking van de schaalregels voor nieuwe proefbouw. Laat het team na een Studio-test de gevalideerde grenswaarden bij de relevante soort en route vastleggen. Noteer bij afwijkingen welke ontwerpwaarde vervalt.

> **Bewijsniveau**  
> De waarden voor Voltide zijn herleid uit de bronbestanden en eerdere Studio-verslagen. De voorgestelde nieuwe modellen, camera-instellingen en routes zijn in deze handleiding niet opnieuw in Studio gemeten.
