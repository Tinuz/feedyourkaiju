# P-D02.1 · Village Rampage in Harborfields

## Spelerskaart

Open **Feed Your Kaiju** in Studio en kies Play. Druk **V**. Loop met **WASD**. Houd de rechtermuisknop ingedrukt om te richten, zijwaarts te bewegen of achteruit te lopen. Scroll voor de camera. Probeer **1**, **2** en **3**. Met **R** begin je opnieuw, **G** wisselt de vorm en **V** brengt je terug.

[Startbeeld](villagefinal.png) · [Grondslag](impactfinal.png) · [Evolved](evolv.png)

## Bereik

De onderzoeker kan bij het ei al met V een tijdelijke Adult besturen. G start een nieuw dorp met de andere referentievorm. Vanaf Adult kan **B** de vorm en schaal van de eigen Voltide bij vertrek gebruiken. De server berekent deze uit de bestaande fase en XP. R behoudt de gekozen schaal. Schade aan het dorp levert geen voer, XP of credits op. De boerderij blijft tussen vertrek en terugkeer in dezelfde sessie bestaan. Een al gevulde machine mag verder werken.

De bestaande Adult meet circa 15 × 21 × 29 studs, Evolved circa 25 × 36 × 43. Deuren zijn 3,55 studs hoog. Huizen hebben muren van 6 of 11 studs. De watertoren komt met vlag tot circa 28 studs, het gemeentehuis met uurwerk tot circa 32. Het dorp combineert een marktstraat, twee erven, akkers, een molen, woonstraten en een centraal plein. De bouwstenen gebruiken de Studs-variant van het met Resurface gemaakte veldblok. Wegen en glas hebben gladde vlakken.

| Functie | Implementatie |
| --- | --- |
| F79 | Serverbeweging met snelheidsopbouw, remmen, draaiing en cirkelbotsing tegen intacte en beschadigde objecten. De client interpoleert de positie en stuurt een eigen camera, borst, armen en staart aan. |
| F80 | Dertig doelen met afzonderlijke HP, zijden, dak en fundering. Schade verwijdert eerst geveldelen aan de bronzijde. Bij instorting blijven brokstukken liggen. Maximaal 64 bewegende stukken met een levensduur van 1,55 s. |
| F81 | Klauw voor één doel vooraan, grondslag in een cirkel vóór de voeten, elektrische ontlading langs een lijn. Alle gebruiken de bestaande Riftbreaker-poses met kortere aanloop en herstel. |
| F83 | Tijdelijke lokale dorpsweergave, serverstatus per ronde, teller en herstart. |
| F16, F17 | Eerste elektrische vaardigheid en tactische keuze tussen bereik, snelheid en dekking. |
| F74, F84 | Gedeeltelijk. Groeischaal, directe testinzet en terugkeer zonder campagnevoorwaarden. |
| F82, F85, F86, F87 | Open. Doelstatus, trefferlijst, ronde en dorpsconfiguratie vormen mogelijke koppelingen voor verdediging, dreiging en zones. Er is geen beloningsverwerking. |

| Adult-aanval | Schade | Bereik | Impact / herstel klaar | Hergebruik |
| --- | ---: | --- | ---: | ---: |
| 1 of linkermuis · Claw Rift | 25 | 14 studs, halve breedte 5 | 0,18 / 0,48 s | 0,49 s |
| 2 · Quake Slam | 60 | 21 studs straal rond punt 6 studs vooruit | 0,46 / 0,97 s | 2,3 s |
| 3 · Stormbreuk | 100 | 68 studs, halve breedte 3,3 | 0,54 / 1,19 s | 5 s |

Evolved gebruikt op referentieschaal 1,65× fysieke schade, 1,85× elektrische kracht en 1,38× bereik. De basissnelheid is 29 in plaats van 26 studs per seconde. Er is geen spelersgezondheid. Beweging blijft tijdens aanvallen deels mogelijk. De aanval legt de richting vast. De client stuurt alleen bewegingsrichting, kijkrichting en actiekeuze. De server valideert speler, sessie, slot, timing, positie en doelen. Een ingestorte structuur kan geen tweede keer meetellen.

## Technische controles in Studio

- Eerst op een leeg terrein W en D gesimuleerd. De positie veranderde van (0, 66) naar ongeveer (13,5, 43,5) en de voorkant draaide naar +X. Daarna bij een hek op Z 53 gestopt op Z 58,3. Na de klauwslag kon Voltide voorbij het hek lopen.
- Los schadeproefstuk met 60 HP. De eerste klauwslag liet 35 HP over en verwijderde de voorzijde. Drie treffers sloopten het huis, de vierde telde niet. In een proef met 100 brokken bleven er maximaal 64 actief en na opruiming nul.
- In het proefcluster raakte de klauw één huis. De grondslag kon drie doelen raken. De ontlading vernietigde het huis op de lijn en liet de twee zijgebouwen staan.
- Na een echte eerste voerbeurt en een volledige Adult-ronde stonden bij terugkeer nog 10 XP, 5 RC en vijf geproduceerde porties op het perceel. De camera keerde terug naar Custom en de avatar kon weer lopen.
- Vijf opeenvolgende resets tijdens puinbeweging begonnen elk met 30 intacte doelen, nul actieve brokken en 1262 objecten onder de dorpsmap in die versie. Per reset werden een oud ronde-ID, aanval 99 en acht vrijwel gelijktijdige grondslagen aangeboden. Precies één grondslag per ronde werd geaccepteerd. Alle vier tijdelijke audiobronnen meldden IsReady.
- De eerste camerastand verborg een laag hek. Na aanpassing van hoogte, afstand en zijwaartse positie zijn een contour, richtpunt en HP-label toegevoegd. Een invoerbuffer onthoudt één vervolgaanval in de laatste 0,24 s van herstel.

## Geautomatiseerde rondes

De [Studio-route](Route.luau) draait buiten de Rojo-boom op een Play-client in de faciliteit. Zet evolved op false voor Adult. De route kent de coördinaten en zoekt steeds het dichtstbijzijnde intacte of beschadigde doel. Ze gebruikt dezelfde bewegings- en aanvalverzoeken als de speler en geeft bij korte afstand voorrang aan de grondslag. Dit bevoordeelt die aanval in de telling. De [meetlog](results.json) bevat de eerste Adult-ronde en Evolved. De [laatste Adult-meting](final-adult.json) omvat ook de nieuwe doelmarkering. De eerste Adult-meting was vóór toevoeging van het tijdelijke geluid en de treffermarkering.

| Vorm | Beweging | Aanval | Eerste sloop | Hele dorp | Klauw / slag / stroom | Gem. interval | Meerdere doelen / max. groep |
| --- | ---: | ---: | ---: | ---: | --- | ---: | ---: |
| Adult 1 | 3,18 | 3,08 | 3,57 | 54,05 | 20 / 17 / 10 | 1,10 | 9 / 5 |
| Evolved | 3,15 | 3,10 | 3,57 | 32,81 | 2 / 11 / 6 | 1,62 | 11 / 8 |
| Adult 2 | 3,17 | 3,08 | 3,55 | 56,05 | 20 / 18 / 10 | 1,12 | 9 / 5 |

Alle tijden zijn seconden vanaf de startmelding van de server, inclusief drie seconden stilstand voor de nulmeting. Beweging telt bij de eerste verplaatsing boven 0,2 stud. De route kan al aanvallen voordat die positie is gerepliceerd. Alle rondes eindigden op 30 van 30 doelen.

| Gemiddeld per klasse in seconden | Adult 1 | Evolved | Adult 2 |
| --- | ---: | ---: | ---: |
| Lamp | 0,47 | 0,47 | 0,47 |
| Hall | 5,30 | 13,88 | 5,80 |
| Cottage | 0,48 | 0,48 | 0,64 |
| Tree | 0,55 | 0,51 | 0,55 |
| Tower | 44,37 | 4,32 | 45,30 |
| Car | 0,48 | 0,48 | 0,47 |
| Shop | 0,53 | 0,47 | 0,53 |
| Villa | 2,52 | 1,38 | 2,22 |
| Mill | 2,93 | 3,72 | 2,85 |
| Barn | 3,48 | 1,28 | 3,48 |
| Fence | 0,48 | 0,47 | 0,47 |

De klassemeting loopt vanaf het begin van de eerste aanval die het doel raakt tot instorting. Een gebouw kan tussendoor verlaten worden. De hoge tijd voor de Adult-watertoren bevat bijvoorbeeld tijd waarin de route andere doelen sloopt.

## Prestaties

Gemeten met RunService.RenderStepped en Stats.GetTotalMemoryUsageMb op de Studio-client. De nulmeting en nameting duren elk ongeveer drie seconden. De nameting begint twee seconden na het opruimen van het dorp. Geheugen is de hoogste steekproef per fase, eens per dertig frames, inclusief Studio en overige spelsystemen. Dit is geen geïsoleerde meting van de dorpsmodellen.

| Ronde en fase | Frames | Gem. fps | Frames >33,34 ms | Max. bewegend puin | Geheugen MB |
| --- | ---: | ---: | ---: | ---: | ---: |
| Adult 1 voor | 181 | 59,37 | 2 | 0 | 3928,71 |
| Adult 1 tijdens | 3063 | 59,98 | 3 | 62 | 4021,80 |
| Adult 1 na | 181 | 60,01 | 0 | 0 | 3935,83 |
| Evolved voor | 182 | 59,67 | 2 | 0 | 3904,24 |
| Evolved tijdens | 1790 | 60,00 | 1 | 64 | 3965,27 |
| Evolved na | 181 | 60,01 | 0 | 0 | 3901,60 |
| Adult 2 voor | 181 | 59,66 | 1 | 0 | 3879,41 |
| Adult 2 tijdens | 3185 | 60,00 | 0 | 62 | 3887,82 |
| Adult 2 na | 181 | 59,99 | 0 | 0 | 3882,83 |

Het puin bereikte bij Evolved de limiet. Bij extra brokken verdwijnt het oudste stuk. De nametingen eindigden zonder actief puin. De korte runs sluiten geheugenproblemen op langere termijn niet uit. Er is geen mobiele prestatiemeting.

## Interpretatie en volgende proef

De automatische Evolved-route gebruikte maar twee klauwaanvallen. De grotere grondslag raakt tot acht doelen tegelijk. Test of mensen bewust een klauw kiezen bij een alleenstaand doel. Vergelijk daarna dezelfde situatie met een iets langere hersteltijd voor de grondslag. Beide vormen kunnen het dorp snel leeghalen. Kijk vóór uitbreiding van het dorp of spelers het vrijwillig opnieuw willen proberen.

De poten delen meshes. De stapcyclus beweegt het lijf, de armen en de staart op basis van afgelegde afstand. Afzonderlijke voetzolen kunnen nog schuiven. Het vlakke terrein heeft kleine hoogteverschillen die de besturing negeert. De botsingsvorm rond de romp is smaller dan de uiterste klauwen en staart. Ledematen kunnen gevels kruisen. De schade gebruikt de richting vanaf Voltide en gegroepeerde gevels. Een dak kan tot de laatste treffer op een gedeeltelijk open gebouw blijven staan. De camera vervaagt gebouwen op basis van afstand en hoogte. Toets vooral de zichtlijn naast de toren en bij de grotere vorm. De eigen groeischaal via B is geïmplementeerd, maar niet afzonderlijk van ei tot inzet doorgemeten. Geen tweede speler, fysieke telefoon of langzame verbinding getest.

## Menselijke speeltest

Geen menselijke uitslagen beschikbaar. Geef alleen de spelerskaart en laat de speler ongeveer tien minuten vrij spelen. Leg vast of die uit zichzelf aanvallen afwisselt, grote doelen kiest, groepen probeert te raken, nieuwe plekken zoekt, herstart of afhaakt. Noteer het moment en de aanleiding. Vraag na afloop elk onderdeel van 1 tot 5 te beoordelen. Laat de velden leeg tot de test plaatsvindt.

| Onderdeel | Score | Observatie |
| --- | --- | --- |
| Respons van de besturing | | |
| Gewicht en beweging | | |
| Schaal | | |
| Cameracomfort | | |
| Klauwslag | | |
| Grondslag | | |
| Elektrische aanval | | |
| Instorting | | |
| Variatie in schade | | |
| Keuze tussen aanvallen | | |
| Gevoel van kracht | | |
| Willen doorgaan | | |
| Vrijwillig herspelen | | |
| Nieuwsgierigheid naar een stad | | |

## Bestanden

Nieuw in de Rojo-code

- `src/shared/RampageConfig.luau` bevat schaal, beweging, aanvallen en locaties.
- `src/server/Rampage.server.luau` en `src/server/Destruction.luau` beheren de ronde, beweging, treffers en HP.
- `src/client/Rampage.client.luau`, `RampageHUD.luau` en `RampageFX.luau` regelen invoer, weergave, camera, animatie en feedback.
- `src/client/Village.luau` en `Breakage.luau` bouwen het dorp en verzorgen instorting en puin.

Gewijzigd zijn `src/server/Feeding.server.luau`, `src/client/Feeding.client.luau` en `src/client/FeedingMotion.luau` om de faciliteit en haar bediening tijdens inzet gescheiden te houden. Verder zijn `README.md`, `BACKLOG.md` en de Studio-place bijgewerkt. Dit rapport, de route, twee meetbestanden en de schermbeelden staan in `design/P-D02.1`. De Rojo-build slaagde. De geïmporteerde modellen blijven in de Studio-place.
