# Feed Your Kaiju — Backlog

## Spelverloop uit het schema

**Kaiju Base** · ei → laden → eerste gevecht tegen een mech → Adult  
**Stad** · slopen → Guardian → elementen, Alloy en dollars → veilig vertrekken  
**Kaiju Base** · rusten en laden met het element → uitbreiden → zwaardere stad  
**Hatchery** · volgroeid en één aanval gewonnen → Titan → nieuw ei

## Kaiju DNA en basismodellen

Elke Kaiju heeft een eigen genetisch profiel, zie [Kaiju DNA](design/Kaiju-DNA/KAIJU_DNA.md) en [testverslag](design/Kaiju-DNA/TEST-REPORT.md). Voor alle negen archetypes staat een [basismodel](design/Kaiju-Base/BASE_MODELS.md) met skelet, Idle, Walk en Attack klaar.

| Onderdeel | Nu | Volgende toets |
| --- | --- | --- |
| Genetica | Eén keer loten per ei, zeven zeldzaamheden, vijf categorieën, drie mutaties | Begrijpen spelers het verschil tussen zeldzaamheid en categorie? |
| Kaiju-profiel | Toets K, toont per groeifase meer | Lezen spelers het, en op een echte telefoon? |
| Soorten | Tien soorten: Voltide 15,6% en negen andere elk 9,4% van de gewone eieren | Vinden spelers een nieuwe soort een reden voor nog een ei? Acht namen zijn nog werknamen |
| Basismodellen | Negen lichamen, 18 schetsen voor jong en Evolved. Acht zijn uitgewerkt tot soort | – |
| Reveals | Vier films per levensfase, zie [reveals](design/Reveals/REVEALS.md) | Geluid op gehoor en reactie van echte spelers |

Daarna, in deze volgorde:

1. **FYK-17 · De eerste extra soort met vier groeifasen.** Gebouwd en getest in Studio, zie [Mantyx](design/Kaiju-Species/MANTYX.md). Nog publiceren en op een echte telefoon bekijken.
2. Een prismatische presentatie voor Titan-zeldzaamheid. Die Kaiju krijgt nu de reveal van Cosmic.
3. Een uiterlijk voor Shadow, Radioactive, Magma, Frost en Prismatic. Zonder uiterlijk blijven die mutaties uit.
4. De reveals aan de acht nieuwe events koppelen.

### FYK-17 · De eerste extra soort met vier groeifasen

Status: gebouwd op 23 december 2026 als **Mantyx**, een Insectoid. Getest in Studio op een desktop, nog niet gepubliceerd. Maten, schaalproeven en afwijkingen staan in [Mantyx](design/Kaiju-Species/MANTYX.md). Van de [Jimmy-test](design/Jimmy-Test/JIMMY-TEST.md) staat punt 10 nog open.

| Onderdeel | Inhoud |
| --- | --- |
| Taak | Eén van de negen [basismodellen](design/Kaiju-Base/BASE_MODELS.md) uitwerken tot een soort die spelers echt kunnen krijgen: ei, jong, Adult en Evolved |
| Gekozen | Insectoid. Voor een volgende soort: Mammalian, Aquatic en Botanical worden in beweging breder of hoger dan de schaalgrens en kosten dus meer werk |
| Nog te toetsen | Beeldsnelheid en HUD op een echte telefoon. Herkennen spelers Mantyx als een andere soort? |

Klaar wanneer:

- Elke fase heeft een eigen silhouet en een eigen model, gemaakt met `STAGES` en `grow` uit `tools/kaiju-base`.
- Idle, Walk en Attack werken in de drie fasen na het ei, met echte modellen in Studio.
- Schaalproeven S1 tot en met S7 zijn uitgevoerd voor het kleinste en het grootste lichaam. Uitslag: S1, S5, S6 en S7 geslaagd, S2 alleen de poort, S3 en S4 afgekeurd op een straat van 45 breed.
- De soort staat in het soortenregister met archetype, origins, elementen en kans. Bestaande Kaiju veranderen niet.
- Laden, groeien, de vier reveals en alle aanvalszones werken met de maten van deze soort zelf.
- De modellen zijn geladen voordat ze in beeld komen. Bij de eerste keer ontbraken er kort onderdelen.
- Het eerste ei van een nieuwe speler blijft Voltide, zolang de introductie daarop gebouwd is.

## Kernlus · Titans, strains en dreigingsniveaus

Speelbaar en getest met bots en simulaties, zie [kernlus](design/Core-Loop/CORE_LOOP.md) en [testverslag](design/Core-Loop/TEST-REPORT.md). Nog niet getest met echte spelers.

| Onderdeel | Nu | Volgende toets |
| --- | --- | --- |
| Titan en nieuw ei | De volgroeide Kaiju blijft als wachter en vechter | Kiezen spelers zelf voor een tweede ei? |
| Vier strains, zeven zeldzaamheden | Het element uit de stad bepaalt de strain, dreigingsniveau het geluk | Begrijpen spelers zonder uitleg waarom hun Kaiju Magma werd? |
| Dreigingsniveaus | Zonder einde, vijf wisselende regels | Welk niveau kiezen echte spelers, en stoppen ze na verlies? |
| Onderzoek | Negen lijnen, vijf zonder einde | Volgorde van aankopen. In de berekening blijft na 300 uur bijna niets liggen |
| Night Charger | Energie na een pauze, zonder straf | Terugkeer op dag 1 en dag 7 |

Daarna, in deze volgorde:

1. Vijf mensen die het spel niet kennen, op een telefoon, zonder hulp. Kijk of ze uit zichzelf een tweede ei uitbroeden.
2. Beeldsnelheid op een echte goedkope telefoon met vier volle bases en wachters.
3. Nieuwe inhoud. In simulatie zijn 24 van de 28 vakjes in het Titan Log vol na 94 uur en gaat het daarna traag. De vijf gebieden en tien soorten zijn er. Het log telt soorten nog niet apart, dus daar ligt de eerste uitbreiding.
4. Samen spelen: een gezamenlijke aanval of Titans van vrienden bekijken.

### Het laadstation

Gekozen en gebouwd op 25 december 2026, nog niet gepubliceerd, zie [het plan](design/Core-Loop/VOEREN-TRAINEN-VERDIENEN.md). Aanvallen geeft elementen, daarmee laadt de Kaiju zich op, hij groeit en kan een zwaardere stad aan. Na een aanval rust hij.

| Onderdeel | Nu | Volgende toets |
| --- | --- | --- |
| Laadstation | Open station in drie maten, leiding vanaf de pers, omzetter met drie flessen | Begrijpt een kind dat de Kaiju vanzelf laadt? |
| Elementen | Volt, Lava, Slime en een mix. Elke stad geeft vooral één element | Kiezen spelers een stad om het element? |
| Eerste gevecht | Een mech bij 100 groei, negen klappen, $100 | Willen kinderen het nog een keer? |
| Rusten | 1:00 met één Kaiju, tot 5:00 met zes of meer | Hoeveel spelers stoppen tijdens de rust? |

Daarna, in deze volgorde:

1. De bevindingen uit [Jimmy-test 2](design/Jimmy-Test/JIMMY-TEST-2.md). Bovenaan: het lange stuk tussen de Turbo Press en Adult, en een teken als de rust voorbij is. De eigenaar kiest welke.
2. Publiceren. **Alle servers moeten tegelijk herstarten,** want de save heeft een nieuwe versie. Titel, icoon en beelden op Roblox tegelijk veranderen.
3. Vijf kinderen laten spelen, zonder uitleg. De vragen staan in het plan.
4. Nucleair als vijfde richting.
5. Een tweede plek in het station.
6. Uitbreidingen voor de drie aanvallen, en een betere beloning voor Nova Prime.

## Aanvalswerelden

Dorp, stadje, kuststad, havenstad en metropool zijn de aanvalsgebieden van de game, met het leger, buit en paniek, zie [aanvalswerelden](design/Attack-Worlds/ATTACK_WORLDS.md). Ze openen na elkaar.

Daarna, in deze volgorde:

1. Beeldsnelheid van een aanval op een echte goedkope telefoon.
2. Bredere straten in Ironhaven. Lange lichamen steken daar bij het keren tot 10 studs in een gebouw dat nog staat.
3. Schild, sluitende winkels en stilvallende trein en kraan uit *Reactie en speelruimte*.
4. Een einde in beeld als de Kaiju verliest. De server stopt de aanval nu meteen.
5. Gloeiende ramen en lampen voor Willow Creek in de avond.

## P-D04 · Progressieve Research Facility

| Onderdeel | Prototype | Volgende toets |
| --- | --- | --- |
| Meegroeiende basis | Twaalf modules in trappen, afgeleid van bestaande voortgang | Welke uitbreiding spelers het meest motiveert |
| Low-poly eiland | Eigen eiland per speler volgens ART_DIRECTION.md, vier kusten | Vijfsecondentest uit hoofdstuk 28 met iemand die het spel niet kent |
| Levende archipel | Vulkaan, eilanden, verre stad, boot, drone, vogels en geluid, één keer rond alle eilanden | 30 fps op een echte telefoon |
| Verre stad | Skyline met één spits | Dezelfde torenvorm in de latere metropool |
| Aanvalsgebieden in dezelfde stijl | Vijf werelden in de game | Zie [aanvalswerelden](#aanvalswerelden) |
| Stuk tussen veld III en Evolved | Kraan bij het Loot Intake op 1.400 XP | Of deze acht minuten nog te lang voelen |
| Eerste minuut | Spawn bij het ei, eerste lading na 12 s, mech na 41 s, eerste $100 na 54 s (testscript), pijlen tot de eerste upgrade | Stille test met iemand die het spel niet kent |
| Upgrades vóór de eerste stad | Turbo Press met de $100 van de mech | Tijd tot de eerste aankoop bij echte spelers |
| Meerdere spelers (P-M01 t/m P-M04) | Vier eilanden rond één lagune, buren en hun wachters zichtbaar, vier aanvallen tegelijk, getest met vier Studio-clients en op beeld bekeken | Klein scherm en beeldsnelheid met vier volle bases. Daarna vier echte spelers op echte toestellen |
| Telefoon en controller | Gesimuleerde Galaxy A06, controllerbediening in code | Echte telefoon en echte controller |
| Meetpunten | Zeventien eerste keren via AnalyticsService, twee trechters: Onboarding en Attack | Funnel na publicatie |
| Laboratory (F105) | Negen onderzoekslijnen | Zie de tabel hierboven |

Zie [facility](design/P-D04/FACILITY.md), [vier eilanden](design/Feed-Your-Kaiju-Multiplayer/TEST-REPORT.md), [testverslag](design/P-D04/TEST-REPORT.md) en [Research Island in beweging](design/Research-Island/RESULT.md).

## P-D03.1 · Kaiju Progression & World Expansion (historisch)

| Functies | Prototype | Volgende toets |
| --- | --- | --- |
| F07, F08, F10, F45–47, F72, F101 | Levensfase, level, fysieke limiet, kracht en CAT I–II | Merkbaarheid na Evolved |
| F28, F86, F102–103 | Gebiedskeuze, Harborfields, Breakwater met generatoren en Relay | Tactische keuzes bij de labs |
| F38, F48–50, F61, F75, F77–78, F87, F98, F100, F104, F106 | Gescheiden voorraden en drie onafhankelijke veld- en perstrappen | Investeringsvolgorde en overschotten |
| F107 | Voortgang, kosten, ontbrekende materialen en nieuwe doelen | Begrip zonder uitleg |
| F108–109 | Profiel, sessiecontrole, herstel en migratie | Productietest en uitvalproef |

DEC-012 verving F99: alleen biologische grondstoffen gingen de pers in. **DEC-012 is op 25 december 2026 vervallen** door het laadstation: elementen uit aanvallen laden de Kaiju. In de pers gaan nog steeds alleen planten. F105 Research Laboratory heeft sinds P-D04 een gebouw en sinds de kernlus een functie. De labs in Breakwater zijn sloopdoelen. Zie [testverslag](design/P-D03.1/TEST-REPORT.md) en [economie](design/P-D03.1/PROGRESSION-ECONOMY.md).

## P-D02.2 · Combat, Resistance & Loot (historisch)

| Functies | Speelbaar prototype | Vervolg |
| --- | --- | --- |
| F16, F17, F79–F81, F83, F93 | Besturing, sloop, drie aanvallen en pantser | Aanvalkeuze door spelers meten |
| F24, F82, F85, F88–F92 | HP, vijf dreigingsniveaus, twee voertuigen en Guardian MK-I | Dekking en druk tijdens extractie beoordelen |
| F25–F27, F84 | Inzet met eigen Voltide, onderbreekbare extractie, basisbuit en bonus | Test vrijwillig vertrek in drie rondes |
| F49, F94–F98 | Fysieke buit van gebouwen en vijanden, nabijheid en opslag per sessie | Waarde en vindbaarheid toetsen |
| F87, F99 | Vier recepten via dezelfde machine en groei bij herinzet | Groeitempo vergelijken met veld en upgrades |

Zie het [testverslag](design/P-D02.2/TEST-REPORT.md). F86, extra gebieden en blijvende opslag staan open.

## P-D02.1 · Village Rampage (historisch)

F79, F80, F81 en F83 zijn speelbaar als prototype. F16, F17, F74 en F84 zijn deels uitgewerkt. F82, F85, F86 en F87 blijven open. Zie het [rapport en de menselijke hertest](design/P-D02.1/TEST-REPORT.md). De stad en mech uit de langere planning blijven toekomstig werk.

## P-D01.2 · Actief voeren

De uitwerking en testdekking van F59 en F66–F74 staan in het [testrapport](design/P-D01.2/TEST-REPORT.md). Deze prototypefase omvat voeren, gedrag, veld, ontdekkingen en machineverbeteringen. De spelbeleving vraagt nog een menselijke hertest.

## P0 — Eerste speelbare versie

Voorstel voor de MVP is één Kaiju, één evolutie, één stadswijk, één mech en één herhaalbare upgrade. Eiland en stad zijn twee zones binnen dezelfde Roblox-place. De speler verzamelt beloningen in de stad en maakt ze met een geslaagde extractie beschikbaar voor upgrades op het eiland.

| ID | Taak | Acceptatiecriterium | Afhankelijk van |
| --- | --- | --- | --- |
| FYK-01 | Ontwikkelomgeving · klaar | Rojo bouwt het project en synchroniseert server-, client- en gedeelde code met de geopende place. | — |
| FYK-02 | Eiland en stadswijk | Een grijsmodel bevat een eilandspawn, een broedplek, een inzetpunt, een compacte stadswijk en een vindbare extractiezone. | FYK-01 |
| FYK-03 | Hatch | Een nieuwe speler kan op het eiland een startersei openen, waarna één eigen Kaiju verschijnt. Herhaalde interactie levert geen tweede starter-Kaiju op. | FYK-02 |
| FYK-04 | Feed | De speler kan met een startvoorraad voeren. Elke succesvolle voeractie verlaagt de voorraad en verhoogt de zichtbare groeivoortgang. Bij een lege voorraad blijft de voortgang gelijk. | FYK-03 |
| FYK-05 | Evolve | Bij de groeidrempel kan de Kaiju evolueren. De nieuwe vorm is zichtbaar en geeft toegang tot Deploy. | FYK-04 |
| FYK-06 | Deploy | Deploy brengt de geëvolueerde Kaiju en speler naar de stadswijk en opent één actieve run. | FYK-02, FYK-05 |
| FYK-07 | Destroy | De Kaiju kan aangewezen gebouwen beschadigen en vernietigen. Een doel telt eenmaal mee en de voortgang richting de mech is zichtbaar. | FYK-06 |
| FYK-08 | Fight Mech | Na het vernietigingsdoel verschijnt één mech met een leesbare aanval. De speler kan hem verslaan of de run verliezen wanneer de Kaiju uitvalt. | FYK-07 |
| FYK-09 | Collect Rewards | Na winst kan de speler de beloning eenmaal oppakken. Het HUD toont de opbrengst van de actieve run. | FYK-08 |
| FYK-10 | Extract & Return | Na het oppakken van de beloning brengt de extractiezone de speler en Kaiju terug naar het eiland. De opbrengst wordt precies eenmaal bijgeschreven. Een verloren run brengt de speler terug zonder runbeloning. | FYK-02, FYK-08, FYK-09 |
| FYK-11 | Upgrade | Op het eiland kan de speler beloning uitgeven aan een upgrade. De kosten en het effect zijn zichtbaar en het nieuwe niveau werkt tijdens de volgende run. | FYK-10 |
| FYK-12 | Volledige lus testen | Een nieuwe speler doorloopt de lus, koopt een upgrade en kan opnieuw inzetten. Controleer ook een verloren run en herhaalde interacties bij Deploy, Collect Rewards en Extract. | FYK-03 t/m FYK-11 |

De server beheert per speler eigendom, groei, runstatus, beloningen en upgrades. De client toont de volgende actie en de actuele voortgang. De server controleert of een verzoek past bij de runstatus en de beschikbare middelen.

## P1 — Na de eerste speelbare versie

| ID | Taak | Acceptatiecriterium | Afhankelijk van |
| --- | --- | --- | --- |
| FYK-13 | Voortgang opslaan | De speler behoudt Kaiju, evolutie, upgrades en bijgeschreven beloningen bij opnieuw deelnemen. | FYK-12 |
| FYK-14 | Run met meerdere spelers testen | Twee gelijktijdige spelers kunnen elkaars Kaiju, runstatus en beloningen niet veranderen. Ontwerp daarna hoe spelers de stad delen. | FYK-12 |
| FYK-15 | Besturing en feedback | Hatch, Feed, aanvallen en Extract zijn uitvoerbaar op desktop en touch. UI, animatie en geluid maken een geslaagde actie en de volgende stap herkenbaar. | FYK-12 |
| FYK-16 | De lus balanceren | Speeltests geven inzicht in de tijd tot evolutie, de duur van een stadsrun en de tijd tot de eerste upgrade. Pas drempels en opbrengsten aan op basis van die tests. | FYK-12 |

## Open ontwerpvragen

- Hoe krijgt de speler na de startvoorraad meer voedsel?
- Vecht de speler als Kaiju of bestuurt de speler de Kaiju via opdrachten?
- Hoeveel verwoesting is nodig voor de mech en welke upgrade verdient een eerste run?
- Wat gebeurt er met een actieve run als de speler vertrekt?
