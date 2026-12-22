# P-D01.2 · Van veld naar voer

## Spelregels

Deze correctie vervangt de parallelle routes uit de [eerdere meting](previous/TEST-REPORT.md). Alleen de machine maakt eetbaar voer. Gebruik **Play** in de bestaande Studio-place. De Rojo-build bevat de scripts en de place bevat de geïmporteerde modellen en het met Resurface gemaakte materiaal.

1. Broed Voltide uit op turquoise. Loop op het veld rechts over de planten. Het grondstoffenpakket op de rug en de voerstapels aan de heupen hebben elk tien plaatsen.
2. Stort op groen bij **INPUT**. E doet één stuk en F zoveel als er past. Ga gerust verder met verzamelen of voeren.
3. Haal de blokken bij geel **FOOD OUT** op en voer bij turquoise. E doet één stuk, F een stapel. Een worp telt pas bij de beet.
4. Koop op blauw een verbetering. Alle toetsen hebben ook een schermknop.

| Aankoop | Kosten | Effect |
| --- | ---: | --- |
| Q · Mutated Field | 90 RC | Van 6 naar 8 groeiplaatsen en van 13 naar 10 s hergroei. De eerste nieuwe plant is Mutated. Daarna per plaats 50% Organic en 50% Mutated. |
| E · Snellere pers | 100 RC | 2,8 → 2,15 s per portie. Bij de industriële machine 1,9 → 1,25 s. |
| F · Extra opslag | 75 RC | Tien extra invoerplaatsen én tien extra uitvoerplaatsen. |
| R · Industrial Food Processor | 300 RC | Basisinvoer 12 → 22, uitvoer 10 → 20, kortere cycli en kans op Overcharged uit Mutated. |

De starter verwerkt één Organic tot één Raw met 10 XP en 5 RC. Eén Mutated wordt één Enhanced met 20 XP en 10 RC, ook zonder machineaankoop. De industriële machine vervangt bij 5% van de Mutated-cycli de Enhanced-portie door één Overcharged met 30 XP en 15 RC. De aankoop van het veld ververst alleen de planten op de grond. Beide kleine machineverbeteringen blijven behouden bij de grote upgrade.

[Planten](organic.png) · [Invoer en uitvoer](hopper.png) · [Veld na de upgrade](mutated12.png) · [Industriële machine](factorycorr.png) · [Evolved](correctedevo.png)

## Meting vanaf een leeg perceel

Eén geautomatiseerde Studio Play-sessie. De [testroute](StudioRoute.luau) start na het laden van het personage, loopt met Humanoid.MoveTo en verstuurt dezelfde interactieverzoeken als de schermknoppen. De client kent alle plantlocaties. Er zijn geen grondstoffen, credits, XP of verkorte productietijden ingevoerd. De meetcode staat buiten de Rojo-boom. Alle tijden zijn verstreken clientseconden, inclusief lopen en de controle op voltooiing van aankopen. Zie de [meetlog](run.json).

| Gebeurtenis | Tijd |
| --- | ---: |
| Uitbroeden | 0m 0,9s |
| Eerste grondstof | 0m 1,9s |
| Eerste storting | 0m 7,9s |
| Eerste verwerkte portie in het vak | 0m 10,8s |
| Eerste beet | 0m 15,3s |
| Mutated Field | 1m 10,8s |
| Eerste Mutated gevonden | 1m 13,0s |
| Eerste Enhanced gegeten | 1m 32,8s |
| Eerste machineverbetering, snelheid | 1m 51,6s |
| Adult | 2m 8,7s |
| Industrial Food Processor | 3m 16,8s |
| Extra opslag | 3m 48,1s |
| Evolved | 4m 54,2s |

| Tijdsbesteding | Seconden |
| --- | ---: |
| Verzamelen | 93,5 |
| Grondstoffen vervoeren en storten | 52,8 |
| Voer ophalen | 28,5 |
| Overige beweging en aankopen | 35,3 |
| Voeren | 85,5 |
| Wachten | 0,8 |

| Handeling | Meerdere stuks / totaal |
| --- | ---: |
| Storten | 19 / 23 |
| Ophalen | 29 / 30 |
| Voeren | 29 / 30 |

| Deel van de route | Groei in XP | XP per minuut |
| --- | ---: | ---: |
| Start → Veld | 200 | 169,4 |
| Veld → Snelheid | 190 | 279,4 |
| Snelheid → Industrieel | 610 | 429,5 |
| Industrieel → Einde | 750 | 451,3 |

In 296,6 seconden at Voltide 65 Raw, 52 Enhanced en 2 Overcharged. Dat leverde 1750 XP op. De eerste fase omvat ook uitbroeden en opstarten. Voorraad uit een eerdere fase kan later zijn opgegeten. Dit zijn dus waargenomen snelheden over opeenvolgende perioden, geen geïsoleerde effecten van elke aankoop.

De route besteedde 39,3% van de tijd aan aanvoeren, ophalen, overige verplaatsingen en aankopen. De grootste open vraag is of die beweging als een reeks keuzes of als verplicht transport voelt. Een volle rugzak hoeft niet eerst leeg voordat de speler voer kan ophalen. De invoer en uitvoer liggen dicht bij elkaar. Als spelers vaak tussen groen en geel heen en weer blijven lopen, test dan één gecombineerde interactie aan de grens van beide vakken.

De route telt als batch wanneer de voorraad bij één handeling met minstens twee verandert. Transport omvat het teruglopen naar groen en de storting. Verzamelen omvat het lopen tussen planten. Wachten meet de expliciete pauzes zonder voer om in te leveren. Korte controles na een actie vallen onder die actie. Dit meet geen ervaren verveling.

## Architectuur en regressie

| Backlog | Wijziging en bewijs |
| --- | --- |
| F66 | [Field](../../src/server/Field.luau) levert uitsluitend grondstoffen. Het veld opent na uitbroeden. De server controleert positie, eigenaar, leven, capaciteit en de aanwezigheid van de plant. |
| F59 | Grondstoffen en voer hebben aparte serverlijsten en fysieke stapels. Alleen opgehaald machinevoer komt in de lijst voor de worp. Batchstortingen, ophalen en voeren zijn gemeten. |
| F67–F69 | De bestaande autonome toestanden en leeftijdsprofielen blijven actief. De verwachting van voer gebruikt de voerstapel. Planten tellen daarvoor niet mee. De beperking van de gedeelde beenmeshes blijft bestaan. |
| F70–F71 | Afzonderlijke grondstof- en voedseldefinities, groene spruiten en paarse kristallen tegenover voedselblokken. Bij ontdekking verschijnt de bestemming of voedingswaarde. De beloning staat per beet in beeld. Enhanced gebruikt de sterkere reactie. |
| F72–F73 | Veld en machine zijn afzonderlijk te koop. De [configuratie](../../src/shared/FeedingConfig.luau) bevat de gewichten, kwaliteiten, recepten, snelheden, capaciteiten, prijzen en voeding. Een nieuwe bron kan later hetzelfde type grondstof aanleveren. |
| F74 | De gebeurtenissen Hatched, Matured en Evolved en alle vier modellen blijven in de place. Adult vanaf 480 XP, Evolved vanaf 1700 XP, groeiplafond op 3200 XP. Geen stadsaanval toegevoegd. |

[Processor](../../src/server/Processor.luau) heeft één actieve taak. Alleen bij beschikbare uitvoerruimte verwijdert hij de eerste geldige grondstof uit de invoer. Hij legt het resultaat en de eindtijd vast. Een volgende taak kan pas na aflevering starten. Een upgrade herbouwt de machinebehuizing en behoudt de wachtrij, de lopende taak en het uitvoervak.

De [afzonderlijke servertest](ProcessorTest.luau) draaide in Play op een los model. Zonder grondstoffen begon geen taak. Een gedeeltelijke storting liet de overtollige grondstof in het pakket. De eerste tien afwisselende Organic- en Mutated-grondstoffen leverden exact de verwachte vijf Raw en vijf Enhanced op. Bij volle uitvoer bleven drie grondstoffen staan. Na ophalen hervatte de machine. Tijdens een lopende taak bleven na de upgrade de twee wachtende grondstoffen, de actieve taak en negen bestaande porties behouden. Eindcontrole van dertien grondstoffen gaf één opgehaalde en twaalf opgeslagen porties.

In de [tweede verse sessie](InteractionTest.luau) bleef de machine zonder invoer leeg. Storten vanaf het veld en voeren met alleen planten leverden geen invoer, XP of credits op. Na tien snelle stortverzoeken op groen waren van zes planten exact vijf in de buffer en één in verwerking. Het veld bleef op niveau 1 bij een aankoop zonder saldo. De eerste verwerkte portie gaf 10 XP en 5 RC.

De lange route is gemeten vóór de laatste visuele aanpassingen aan het doorgeven van de plant naar de pers en de positie van de veldlabels. De speciale variant is daarna met dezelfde kans in de machineconfiguratie gezet. In de tweede sessie zijn de gewijzigde keten en het eerste voer opnieuw gecontroleerd. De Rojo-build en controles op de acht combinaties van machine, snelheid en opslag slaagden. De losse servertest is ook herhaald met uitsluitend in het testmodel 100% kans op Overcharged bij Mutated. De laatste drie producten waren Raw, Overcharged en Raw zoals verwacht.

## Menselijke hertest

Er is nog geen menselijke meting van deze correctie. De oorspronkelijke scores voor verzamelen en gooien waren elk 2/5 en de motivatie om te upgraden was 5/5. De technische meting kan geen nieuwe scores geven. Start de volgende speler zonder uitleg en registreer de volgende observaties.

- Probeert de speler planten aan Voltide te geven? Waar gaat die heen als de machine stilvalt? Laat de speler het verschil tussen invoer en uitvoer aanwijzen.
- Vraag vóór de eerste aankoop wat Q en E volgens de speler veranderen. Vraag na een paarse vondst hoeveel XP die via de starter oplevert.
- Noteer losse en gebundelde ritten, vergeefse acties bij volle vakken, het eerste moment van verveling en de gekozen investering. Vergelijk daarna een route die snelheid eerst kiest.
- Laat de speler na twee en na tien minuten vrij kiezen om te stoppen. Vraag apart naar de duidelijkheid van de keten, het plezier van verzamelen, de reactie van Voltide en de motivatie om te verbeteren.

De proef omvat één eigenaar en geen afzonderlijke telefoon-, netwerkvertragings- of meerpersoonstest. Voortgang is sessiegebonden.
