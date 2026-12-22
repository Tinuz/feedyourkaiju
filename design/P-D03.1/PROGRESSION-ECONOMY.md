# P-D03.1 · Progressie en economie

Alle balanswaarden zijn voorlopig. Zie [FeedingConfig](../../src/shared/FeedingConfig.luau), [Progression](../../src/shared/Progression.luau), [Zones](../../src/shared/Zones.luau) en [DefenseConfig](../../src/shared/DefenseConfig.luau).

## Afhankelijkheden

```mermaid
flowchart TD
    A[Ei uitbroeden] --> B[Organic veld I en pers I]
    B --> C[Voer en groei]
    C --> D[Adult bij 480 XP]
    D --> V[Harborfields]
    V --> E[Alloy en Cells]
    E --> F[Veld II]
    E --> G[Pers II]
    F --> H[Enhanced Nutrition]
    G --> H
    D --> I[Evolved bij 1700 XP]
    H -. versnelt .-> I
    I --> J[CAT II bij 715 kracht]
    J --> T[Breakwater]
    T --> K[Modules en Cells]
    K --> L[Pers III]
    V --> M[Core plus Alloy en Cells]
    M --> N[Veld III]
    F --> N
    G --> L
    L --> O[Thermal Nutrition]
    N --> O
    O --> P[Hogere levels]
```

**Controle op verplichte lussen.** Na uitbroeden zijn veld en pers I direct beschikbaar. 48 basisporties bereiken Adult en 240 bereiken CAT II zonder upgrades. Met intacte basisrecepten kan de speler van links naar rechts door de graaf. De gegarandeerde beloningen van Harborfields volstaan over meerdere rondes voor beide tweede trappen en veld III. Modules komen pas uit Breakwater en zijn uitsluitend vereist voor pers III. Geen toegangseis voor Breakwater hangt van die pers af. Alle drie de recepten werken wanneer veld en pers minimaal dezelfde vereiste trap hebben.

## Biologische keten

| Trap | Veld en vaste plekken | Verdeling overige plekken | Hergroei | Pers, invoer / uitvoer | Portie | XP / RC |
| --- | --- | --- | --- | --- | --- | --- |
| I | 6 Organic | 100% Organic | 13 s | 2,8 s, 12 / 10 | Basic | 10 / 5 |
| II | 8, één Organic | 20% Organic, 80% Mutated | 9 s | 1,95 s, 17 / 15 | Enhanced uit Mutated | 26 / 10 |
| III | 10, één Organic en één Mutated | 5% Organic, 20% Mutated, 75% Thermal | 7 s | 1,55 s, 22 / 20 | Thermal uit Thermal | 48 / 16 |

Bij veldverbetering verschijnt eerst de nieuwe soort. De eerste vaste plek levert bij hergroei weer Organic. Twee plaatsen in de rugzak blijven beschikbaar voor verwerkbare planten als de pers achterloopt. De invoer slaat te geavanceerde planten over. Elke productie verbruikt één plant. Met voldoende aanvoer zijn theoretisch 21,4 / 30,8 / 38,7 porties per minuut haalbaar vóór extra versnelling, exclusief frametijd en lopen. Het veld levert op I maximaal 27,7 planten per minuut bij onmiddellijk oogsten. De pers begrenst dan het tempo. Op hogere trappen worden lopen, oogsten, voorraadbeheer en voeren belangrijker.

## Gevechtsmaterialen en investeringen

| Onderdeel | Kosten | Effect |
| --- | --- | --- |
| Veld II | 1 Alloy | Mutated |
| Pers II | 3 Alloy en 1 Cell | Enhanced |
| Veld III | 5 Alloy, 2 Cells en 1 Core | Thermal-planten |
| Pers III | 3 Cells en 1 Module | Thermal-voer |
| Snelheid | 2 Cells | 0,35 s korter per portie |
| Opslag | 4 Alloy | 10 extra invoer- en uitvoerplaatsen |

RC blijft als historische teller behouden. De blauwe koopplek rekent uitsluitend af met materialen. Een speler die eerst opslag kiest, kan altijd terug naar Harborfields. Bij een nederlaag blijft opgepakte buit behouden. Succesvolle extractie geeft alleen op Alloy een afgeronde toeslag van 0 / 10 / 25 / 50 / 100 procent bij respons 1–5. De tijdelijke respons wordt per aanval opnieuw berekend.

| Gebied | Alloy Scrap | Energy Cell | Research Module | Mech Core |
| --- | --- | --- | --- | --- |
| Harborfields | Barn en Mill, Cottage 4%, Shop 6%. De eerste Cottage garandeert Alloy als er nog geen drop is geweest. | Tower, Hall, Heavy, Light 30% | Geen | Guardian |
| Breakwater | Car, Flats 75%, Shop 50% | Grid, Tower, Heavy, Light 55% | Lab, Spire, Relay | Guardian |

Zonder genoemd percentage is de drop gegarandeerd bij vernietiging. Fysiek ophalen blijft nodig. Eén volledige Town-ronde kan pers III financieren. De twee generatoren en twee watertorens leveren al vier Cells. Een Relay kan een Module geven zonder dat een lab valt. Daardoor kan een speler tussen gevecht en sloop kiezen.

## Kracht en toegang

Voor level L geldt n = L − 1. De cumulatieve XP-drempel is 60n + 6n(n − 1). Er is geen levelplafond. De server leidt het bereikte level rechtstreeks uit de totale XP af, ook bij meerdere drempels. Gebruik f = n / (n + 25). Voltide heeft soortfactor 1. Levensfase en level bepalen de volgende waarden.

| Waarde | Adult / Evolved basis | Factor |
| --- | --- | --- |
| HP | 210 / 325 | 0,80 + f, afgerond |
| Fysieke schade | 1 / 1,65 | 0,76 + f |
| Stormbreuk | 1 / 1,85 | 0,74 + 1,12f |
| Weerstand | beide | 0,24f |

Kracht is de afgeronde som van HP gedeeld door (1 − weerstand), 80 maal fysieke schadefactor en 65 maal Stormbreukfactor. Vóór Adult is inzet geblokkeerd. CAT I opent Harborfields bij Adult. Vanaf 715 kracht volgt CAT II. Bij 2160 XP is de kracht 709 en bij 2400 XP circa 720. De vorm verandert op 1700 XP. Tot 3200 XP groeit Evolved door tot schaal 1,13. Bereik, straal en snelheid volgen de begrensde vorm. Verdere XP verbeteren gevechtswaarden met afnemende meeropbrengst.

De eerste ontwerpdoelen waren Adult binnen 5–10 minuten, Evolved binnen 15–25 en Town binnen 25–45. Alleen de perstijd voor 240 basisporties is 11,2 minuten. Met ideale aanvoer van Mutated na Adult zijn nog 74 Enhanced-porties nodig tot 2400 XP, circa 144 s perstijd boven op de eerste fase en de aanval. Dit zijn ondergrenzen bij continu gebruik, geen wachttimers.

## Gemeten voortgang en risico's

De [Studio-route](TEST-REPORT.md) kwam na 151 s bij Adult. Met één volledige dorpsaanval en twee investeringen volgden Evolved en CAT II na ongeveer 388 en 464 actieve seconden vanaf het ei. De eerste thermische pers was betaalbaar na de eerste Town-ronde. De aanval zelf gaf geen XP. De gemeten voeding leverde ongeveer 191, 594 en 1004 XP per minuut in oplopende volgorde van trap, met resterende voorraad tussen de metingen.

De dorpsroute leverde inclusief bonus 10 Alloy, 7 Cells en een Core. Na beide tweede trappen bleef 6 / 6 / 1 over. De Town-route gaf 30 Alloy, 11 Cells, 8 Modules en een Core. Zelfs na de twee derde trappen bleef 31 Alloy, 12 Cells, 7 Modules en één Core over. De voorlopige prijs van één Module maakt verdere Modules direct minder aantrekkelijk. Ook is Town een betere bron van Alloy per gemeten minuut. Het dorp blijft toegankelijk en eenvoudiger. Of spelers daarvoor vrijwillig terugkomen moet worden onderzocht.

Een vroege extractie na de eerste Cottage kan snel de eerste veldverbetering opleveren. De hogere trappen vereisen meerdere materialen. De server valideert afstand tot de koopplek, eigenaar, trap, prijs en saldo zonder te wachten tussen afschrijving en aankoop. Dezelfde koopvraag met de oude trap wordt verworpen. Buit heeft een ronde-ID, fysieke nabijheid en een eenmalige serverafrekening. Bij netwerkuitval kan de laatste niet-opgeslagen verandering verloren gaan. Het werkelijke tempo hangt af van veldkeuze, slagingskans, langere gevechten en zoekgedrag. Vergelijk met menselijke tijden voordat kosten worden verhoogd.
