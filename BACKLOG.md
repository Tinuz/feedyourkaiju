# Feed Your Kaiju — Backlog

## Spelverloop uit het schema

**Kaiju Research Island** · Hatch → Feed → Evolve → Deploy  
**Coastal City** · Destroy → Fight Mech → Collect Rewards → Extract  
**Kaiju Research Island** · Return → Upgrade → volgende inzet

## P-D03.1 · Kaiju Progression & World Expansion

| Functies | Prototype | Volgende toets |
| --- | --- | --- |
| F07, F08, F10, F45–47, F72, F101 | Levensfase, level, fysieke limiet, kracht en CAT I–II | Merkbaarheid na Evolved |
| F28, F86, F102–103 | Gebiedskeuze, Harborfields, Breakwater met generatoren en Relay | Tactische keuzes bij de labs |
| F38, F48–50, F61, F75, F77–78, F87, F98, F100, F104, F106 | Gescheiden voorraden en drie onafhankelijke veld- en perstrappen | Investeringsvolgorde en overschotten |
| F107 | Voortgang, kosten, ontbrekende materialen en nieuwe doelen | Begrip zonder uitleg |
| F108–109 | Profiel, sessiecontrole, herstel en migratie | Productietest en uitvalproef |

DEC-012 vervangt F99. Alleen biologische grondstoffen gaan de pers in. F105 Research Laboratory blijft uitgesteld tot P-D03.2. De labs in Breakwater zijn sloopdoelen. Zie [testverslag](design/P-D03.1/TEST-REPORT.md) en [economie](design/P-D03.1/PROGRESSION-ECONOMY.md).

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
