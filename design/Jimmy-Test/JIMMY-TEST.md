# Jimmy-test · de eerste drie minuten

23 december 2026 · Studio-place versie 26

**Dit verslag gaat over het spel met voeren.** Sinds 25 december laadt de Kaiju zich op, zie [Jimmy-test 2](JIMMY-TEST-2.md).

**Stand:** punten 1 tot en met 9 zijn hersteld, zie [Hersteld](#hersteld) en [Hersteld, tweede ronde](#hersteld-tweede-ronde). Alleen punt 10 is open. Oordeel, cijfers en tijdlijn hieronder zijn van vóór het herstel en zijn niet opnieuw gescoord. Het herstel zit in de code en nog niet in de opgeslagen place.

## Oordeel

**Kans dat Jimmy weggaat: hoog. Score 60 van de 100. Zekerheid: middel.**

Het begin is sterk: binnen 2 seconden staat Jimmy voor een ei, binnen 6 seconden komt het uit, zonder pop-ups. Daarna lekt het. Na de film reageert de duimstick soms niet, wijst de camera de verkeerde kant op en hangt er een bord voor het beeld. Het werkwoord uit de titel, *Feed*, komt pas na 30 seconden.

| Venster | Cijfer | Waarom |
| --- | --- | --- |
| 0–60 s | 6 / 10 | Snelle start en een mooie film. Daarna een dode stick, een bord voor het beeld en een doel buiten beeld |
| 61–180 s | 5 / 10 | De pijlen stoppen na 82 en 95 s. De eerste upgrade voel je niet. Waarom je voert, staat alleen in tekst |

## Hoe er gespeeld is

Ik heb Jimmy nagespeeld. **Er heeft nog geen echt kind gespeeld.**

- Zeven rondes, steeds met een vers testprofiel. Zes op een gesimuleerde Galaxy A06, één op een gesimuleerde iPad.
- Touch-invoer via de Studio-simulator voor tikken, wegrennen en de duim vasthouden. Elk van die proeven is één keer gedaan.
- Voor de tijden een testscript dat alleen reageert op pijlen, doelteken en knoppen in beeld. Het wacht 1,2 s bij iets nieuws en 1,0 s voor elke tik. Een echt kind kan sneller of trager zijn.
- Na het verdwijnen van de pijlen wacht het script 3 s en herhaalt het de geleerde route. Een kind kan op dat punt ook weglopen.
- In de eerste scriptronde liep de camera door een fout in mijn script niet mee. Die tijden tellen niet mee.

**Niet gemeten:** laadtijd op een echte telefoon, fps, warmte en geheugen op een telefoon, een trage verbinding, een gepubliceerde server, controller, en Jimmy's echte gezicht. Op deze pc: 60 fps en 50 tot 130 draw calls. Dat bewijst niets voor een goedkope telefoon.

## Seconde voor seconde

![De eerste minuut](beelden/eerste-minuut.jpg)

| Tijd | Jimmy ziet | Jimmy denkt | Bewijs |
| --- | --- | --- | --- |
| 0–1,9 s | Een blauw vlak met "Walk to the glowing egg" | Laadt hij? | Recorder: poppetje na 1,9 s |
| 2,2–4,6 s | Het ei, donker en gloeiend | Wow, een ei | 2,4 s, een stap lopen stopt de film |
| 4,6 s | Ei met grote blauwe knop | Drukken! | [start](beelden/start.jpg) |
| 5,6 s | Het ei barst | **Eerste wow** | Tik op 5,5 tot 5,7 s |
| 5,7–12,4 s | Film: een kleine Voltide | Gaaf. Mag ik nu lopen? | 6,7 s vast. Skip staat er, maar deed toen niets |
| 11,7 s | Zijn eigen jas voor de helft van het beeld | Wat is dit? | [film](beelden/film-poppetje-in-beeld.jpg) |
| **12,4 s** | Een leeg nest. Voltide rent uit beeld | **En nu?** | [na de film](beelden/na-de-film.jpg) |
| 13,7–19,2 s | Rennen achter een pijl aan, 85 studs | Waarheen eigenlijk? | 5,5 s lopen |
| 19,2 s | Planten springen op zijn rug | Leuk | Goede feedback |
| **20,5 s** | Zee en een muur. De machine staat achter hem | **En nu?** | [doel achter hem](beelden/doel-achter-hem.jpg) |
| **22,5–25 s** | Reusachtig "ASS FIELD" over het scherm | Hahaha, screenshot | [bord](beelden/bord-voor-het-beeld.jpg) |
| **24,1 s** | Machine kookt, het doel ligt om de hoek | **En nu?** | Doelteken 2,5 s buiten beeld |
| 28,6 s | Grote knop "Take meal" | Drukken | |
| **30,3 s** | Een blokje vliegt naar Voltide, tekst "+10 XP" onderin | Was dat het? | [eerste keer voeren](beelden/eerste-keer-voeren.jpg) |
| 60 s | Zes tot zeven keer gevoerd, balk op 14% | Hij wordt een beetje groter | 69 van 481 XP |
| **82 en 95 s** | 100 XP: pijlen en doelteken stoppen. In één ronde met eten in zijn hand | **En nu?** | [pijlen weg](beelden/pijlen-weg.jpg) |
| 2:28 | 100 credits, pijlen komen terug | Ik kan iets kopen | |
| 2:45 | "Bulk Storage" gebouwd | En wat doet dat? | [eerste upgrade](beelden/eerste-upgrade.jpg) |

Tussen het einde van de film en seconde 60 is het doelteken 13,5 van de 47,6 seconden buiten beeld. Soms ziet hij dan nog een pijl aan de rand.

### Tegen de streeftijden

De 30 seconden tot het voeren bevatten de wachttijden van het script. Zonder enige reactietijd zou het rond 23 seconden zijn (afgeleid uit het logboek). Dat blijft te laat.

| Moment | Doel | Gemeten | |
| --- | --- | --- | --- |
| Start in de wereld, kijkend naar het doel | 0–5 s | 1,9 s | Goed |
| Werkwoord uit de titel: *Feed* | 5–10 s | 30,3 en 30,5 s | **Te laat** |
| Eerste beloning: het ei komt uit | tot 30 s | 5,6 s | Goed |
| Volgend doel dichtbij | 30–45 s | 31 s, "Bigger Habitat", 100 XP | Goed, maar alleen tekst |
| Cadeau voordat je iets vraagt | 45–60 s | Geen | Ontbreekt |
| Doel en groei duidelijk | 1–2 min | Alleen tekst en een balk | **Zwak** |
| Eerste upgrade betaalbaar | tot 5 min | 2:28, in één ronde | Goed, als hij zonder pijlen doorspeelt |

De oude tijden in het [testverslag van de kernlus](../Core-Loop/TEST-REPORT.md) (voeren op 0:23) zijn van vóór de films en gelden niet meer.

## Lastige Jimmy

| Gedrag | Wat er gebeurt | |
| --- | --- | --- |
| Duim al op de stick als de film eindigt | Van 13,0 tot 18,5 s duwen, 0 studs beweging. Pas na loslaten en opnieuw pakken loopt hij | **Fout** |
| Blijven tikken | Tikken tijdens de film doet niets. De eerste tik erna breekt de draai van de camera naar Voltide meteen af. Hij kijkt naar een leeg nest | **Fout** |
| Op de Voltide-kaart tikken | Een profielpaneel van 669 × 330 px vult het scherm | Zwak |
| Wegrennen voor het uitkomen | Pijlen en het label HATCH blijven. Staat het ei achter hem, dan rest alleen tekst | Matig |
| De zee in | Een onzichtbare muur. Hij blijft ertegenaan rennen | Matig |
| Doodgaan met planten | Na 3,5 s terug, planten bewaard, pijlen meteen in beeld | Goed |

## Jimmy-checklist

| Vraag | Uitslag |
| --- | --- |
| Wijst de wereld het eerste doel aan, zonder tekstvak? | Bij het ei ja. Na de film niet |
| Kan hij blijven bewegen in de eerste minuut? | Nee. Bij het uitkomen staat hij 6,7 s vast. Overslaan kon toen niet, nu wel |
| Direct zichtbare feedback bij elk item? | Planten en eten wel, op zijn rug. XP en credits alleen als tekst |
| Knoppen groot genoeg voor vingers? | Ja, 48 px hoog. De tekst in de kaarten is **9,8 px** op de telefoon, de eigen norm is 14. Op de iPad is het 14 |
| Te begrijpen zonder geluid? | Ja, geen enkele stap hangt van geluid af |
| Badge op de eerste taak? | Geen badge. Wel een analytics-trechter met 11 stappen, van PlayerReady tot het tweede ei. Laadtijd en einde van de film ontbreken |

**Waarom doet Jimmy dit?** "Om Voltide zo groot te maken dat hij een stad kan slopen." Dat ziet hij in de eerste drie minuten nergens. Op zijn eigen eiland staat geen volwassen Kaiju.

## Score per onderdeel

| Onderdeel | Gewicht | Score | Kern |
| --- | --- | --- | --- |
| Belofte en start | 12 | 4 / 5 | Meteen in de wereld, voor het ei |
| Werkwoord en eerste beloning | 14 | 3 / 5 | Uitkomen snel, voeren laat en klein |
| Doel en waarom | 10 | 2 / 5 | Alleen tekst |
| Leren zonder woorden | 10 | 3 / 5 | Pijlen en grote knoppen, tot 100 XP |
| Eén ding tegelijk | 8 | 4 / 5 | De HUD groeit mee |
| Pop-ups en schermdrukte | 10 | 4 / 5 | Geen pop-ups. Wel 37 tot 43 woorden in beeld na 31 s |
| Wegwijzers | 6 | 2 / 5 | Doel vaak buiten beeld, stopt midden in een taak |
| Film | 4 | 3 / 5 | Kort. Poppetje voor de camera, Skip deed niets |
| Frictie | 8 | 2 / 5 | Dode stick, bord voor het beeld, upgrade zonder effect |
| Telefoon en console | 6 | 2 / 5 | Tekst te klein, console niet getest |
| Prestaties (met gewicht van PvP) | 12 | 3 / 5 | Voorlopig: goed op pc, niet gemeten op een telefoon |

## Wat ik zou aanpassen

Gerangschikt op wat Jimmy het eerst wegjaagt.

1. **[Hoog, hersteld] De duimstick blijft dood na de film.** Jimmy denkt dat de game stuk is. Loslaten en opnieuw pakken hielp.
2. **[Hoog, hersteld] "ASS FIELD" over het hele scherm.** Bij elke rit naar de machine. Alleen de meetborden verborgen hun letters, naamborden niet. Mijn eerdere reparatie dekte dus maar een deel.
3. **[Hoog, hersteld] Na de film wijst niets de weg.** Eén tik breekt de draai van de camera af ([FirstLook.luau](../../src/client/FirstLook.luau)). *Aanpassing:* een tik telt niet meer als afbreken, alleen lopen. De film laten eindigen met de blik op het veld. Het doelteken aan de schermrand laten plakken als het doel buiten beeld is. *Werk:* middel. *Toets:* doelteken 0 s buiten beeld.
4. **[Hoog, hersteld] De pijlen stoppen midden in een taak.** Bij 100 XP vallen ze weg, ook met eten in de hand. *Aanpassing:* pijlen houden tot de eerste upgrade, daarna terug als Jimmy 5 s niets doet. *Werk:* klein.
5. **[Hoog, hersteld] Voeren komt te laat en voelt te klein.** *Aanpassing:* Voltide direct na het uitkomen laten eten. Jimmy heeft al één maaltijd in zijn hand en ziet de knop "Feed Voltide" bij het nest. Die eerste hap is groter: Voltide groeit zichtbaar en brult. *Verwacht:* voeren rond 14 s in plaats van 30 s. *Let op:* voeren komt dan vóór het verzamelen, dus de volgorde van de trechter in [Milestones.luau](../../src/server/Milestones.luau) moet mee. *Werk:* middel.
6. **[Hoog, hersteld] Jimmy ziet niet waarvoor hij het doet.** *Aanpassing:* bij het voerdek een levensgrote omtrek van de volwassen Voltide die zich vult met elke hap. *Werk:* middel.
7. **[Middel, hersteld] Het eigen poppetje staat voor de film.** Mijn eerste verklaring klopte niet: het poppetje was al verborgen, maar kwam terug op het moment dat de camera nog midden in zijn jas stond.
8. **[Middel, hersteld] Kaarttekst van 9,8 px op de telefoon.** *Aanpassing:* minder tekst, groter. Alleen naam en balk. De balk niet leeg laten beginnen. *Werk:* klein.
9. **[Middel, hersteld] De eerste upgrade voel je niet.** Bulk Storage geeft 10 extra plekken, terwijl het script er 3 van de 12 gebruikte. Dat leren de pijlen: die sturen al bij 3 planten naar de machine. *Aanpassing:* eerst Turbo Press, met een duidelijk sneller effect. Dit raakt de economie en moet worden doorgerekend. *Werk:* klein tot middel.
10. **[Laag] Afwerking.** Labels die over elkaar vallen ([beeld](beelden/borden-over-elkaar.jpg)), de knoppen "Load 1", "Take 1" en "Feed 1" later tonen, iets zichtbaars bij de onzichtbare muur, het profielpaneel niet het hele scherm laten vullen, geen blauw vlak met tekst voordat de wereld er is, een badge voor het eerste ei, en trechterstappen voor laadtijd en einde film.

**Volgorde.** 1 tot en met 9 zijn klaar. Eerst kinderen laten spelen, dan pas punt 10. De punten 3 tot en met 6, 8 en 9 zijn samen gebouwd. Verandert er straks een cijfer, dan is niet te zeggen welk punt dat deed.

## Hersteld

| Punt | Aanpassing | Voor | Na |
| --- | --- | --- | --- |
| 1. Duimstick | De film maakt de stick onzichtbaar in plaats van uit te schakelen. Het poppetje staat zolang vast ([Reveal/init.luau](../../src/client/Reveal/init.luau)) | Bijna 5 s duwen, 0 studs. Twee keer gemeten | Loopt binnen 0,1 s na de film met dezelfde duim. Twee keer gemeten |
| 2. Borden | Letters volgen hun plaat: vervaagt die, dan verdwijnen ze. Geldt voor alle borden, ook van buren ([Signs.luau](../../src/client/Signs.luau)). Het veldbord heet nu PLANT FIELD | Letters tot over het hele scherm | 180 posities bij 15 borden: letters vullen hoogstens 22% van het beeld en staan nooit los van hun plaat. In 45 s spelen ook niet |
| 7. Poppetje | Weg in de hele film. In drie shots van de Adult-film en het laatste shot van de Evolved-film blijft het staan als maat voor de grootte. Bij het terugdraaien komt het pas in beeld als de camera afstand heeft | Kader om het poppetje vulde 100% van het beeld, het poppetje zelf ongeveer de helft | Komt terug als dat kader ongeveer 20% vult |
| Skip-knop (stond niet in de lijst) | Sinds het DNA-systeem riep de knop een verkeerde naam aan. Knop, X en B deden daardoor niets | Film loopt door na een tik | Film stopt na een tik (Baby- en Adult-film) en na X (Evolved-film), daarna loopt Jimmy gewoon |

| Einde film | Terug naar het spel | Bij de machine |
| --- | --- | --- |
| ![](beelden/hersteld-film-einde.jpg) | ![](beelden/hersteld-film-terug.jpg) | ![](beelden/hersteld-bord.jpg) |

Ook getest: de film afbreken op vier momenten, twee films achter elkaar, doodgaan tijdens de film en springen tijdens de film. Besturing, camera en poppetje kwamen steeds terug. Dat afbreken ging met een testopdracht, daarom viel de kapotte knop niet op. Met een duim op de stick tijdens de Adult-film blijft het poppetje stilstaan en loopt het niet op de plaats. Het foutenlogboek was leeg in de laatste speelronde en na het herstel van Skip. De eerste minuut verloopt verder gelijk, met voeren op 30 s.

Niet getest: een echte telefoon, de iPad na het herstel, de borden met meer spelers tegelijk, en overslaan met B op een controller.

**Afwijking van de art direction:** het bord zegt PLANT FIELD, terwijl [ART_DIRECTION.md](../ART_DIRECTION.md) het gebied Biomass Field noemt. De kortere naam past bij wat Jimmy ziet, planten, en kan niet meer half afgesneden "ASS FIELD" worden.

## Hersteld, tweede ronde

Zelfde script, zelfde gesimuleerde Galaxy A06, steeds een vers profiel. Zes rondes op 23 december. De laatste is met de definitieve code. Daarvoor zijn alleen nog de pijlen dicht bij het doel aangepast.

| Moment | Voor | Na |
| --- | --- | --- |
| Eerste keer voeren | 30,3 s | **13,3 s**, laatste ronde 13,4 s |
| Na de film geen doelteken in beeld | 13,5 van de 47,6 s | **0 s**. Ligt het doel buiten beeld, dan wijst het randteken: 37 tot 47 van de 138 s, en in de laatste ronde 61 van de 161 s |
| Pijlen stoppen | Na 82 en 95 s | Pas na de eerste upgrade |
| Eerste verbouwing (Bigger Habitat) | 82 en 95 s | 62 s |
| Eerste upgrade gekocht | 2:45, Bulk Storage. Betaalbaar op 2:28 | Turbo Press: 2:20 in vier rondes, 2:32 en 2:41 in de andere twee |
| Drie planten verwerken na die upgrade | 8,4 s, geen verschil | 8,4 → 4,8 s |
| Kleinste tekst op de telefoon | 9,8 px | 14 px |

| Punt | Aanpassing |
| --- | --- |
| 3. De weg wijzen | Tikken breekt de draai van de camera niet meer af. Lopen, slepen en de rechterstick wel. Ligt het doel buiten beeld of achter een kaart, dan staat er een pijl aan die kant van het scherm ([Guide.luau](../../src/client/Guide.luau), [FirstLook.luau](../../src/client/FirstLook.luau)) |
| 4. Pijlen | Komen bij elke stap terug tot de eerste upgrade. Is het doel minder dan 9 studs lopen, dan staat alleen het teken boven het doel er nog: de pijlen flitsten daar elke seconde kort op. Bij de eerste Kaiju komen ze daarna terug na 5 s stilstaan (gemeten: 5,1 s) en blijven ze tot de volgende stap gelukt is |
| 5. Eerste hap | Voltide blijft na de film in zijn nest. Jimmy heeft één maaltijd bij zich en ziet "Feed Voltide". Die hap geeft 48 XP in plaats van 10: Voltide zwelt, brult en rent dan naar het voerdek |
| 6. Waarvoor | Naast het voerdek staat een gestalte van licht: een volwassen Voltide op levensgrote schaal. Elke hap vult hem verder, precies gelijk met de balk. Bij Adult neemt de film het over ([Promise.luau](../../src/client/Promise.luau)) |
| 8. Kaarten | Op de telefoon alleen naam en balk. De groeikaart verschijnt bij de eerste hap en begint dan op 10%. Op de iPad blijft de volledige kaart |
| 9. Eerste upgrade | Turbo Press eerst, voor 100 RC. Pers en band lopen zichtbaar sneller. Bulk Storage kost nu 200 RC. Samen nog steeds 300 RC |

| Eerste hap | Voltide groeit en brult | Waar het eten voor is |
| --- | --- | --- |
| ![](beelden/hersteld-eerste-hap.jpg) | ![](beelden/hersteld-hap-groei.jpg) | ![](beelden/hersteld-gestalte.jpg) |

| Voerdek | Doel buiten beeld | Kaarten bij een Adult |
| --- | --- | --- |
| ![](beelden/hersteld-voerdek.jpg) | ![](beelden/hersteld-randteken.jpg) | ![](beelden/hersteld-kaarten-adult.jpg) |

**Ook aangepast:** vanaf 260 XP hing het bord FEEDING DECK precies tussen de camera en Voltide. Het verborg zijn kop, later zijn buik, en altijd de gestalte van licht. Het bord staat nu naast het dek en de balk erboven is weg.

**Economie.** Doorgerekend met [first_upgrade.py](tests/first_upgrade.py) voor meerdere speelstijlen. In dat model komt de eerste upgrade op hetzelfde moment, en Adult 12 tot 17% eerder. Dat laatste komt vooral door de grotere eerste hap. Prijzen in buit, latere persen en vraatzucht zijn gelijk. Een latere Kaiju krijgt geen grote eerste hap.

**Ook getest**

- Dubbel tikken op het ei voert niet per ongeluk.
- Uitkomen met de film op Short of Off: "Feed Voltide" verschijnt meteen na de korte film, of direct zonder film. De eerste hap geeft ook dan 48 XP.
- Skip brengt Jimmy meteen bij "Feed Voltide".
- Weglopen met de maaltijd: vanaf 22 studs rent Voltide mee naar het voerdek. De grote hap blijft bewaard.
- Stoppen vóór de eerste hap en terugkomen: maaltijd en grote hap zijn er nog.
- iPad: van 330 XP tot en met de Adult-film.
- Automatische controles: 8 voor deze ronde, plus die van de basis, de kernlus en Kaiju DNA. Alles geslaagd.
- Vier spelers tegelijk: `lineage` en `bots` zijn geslaagd. In `fresh` zijn twee metingen afgekeurd: het openingsbeeld en het eerste moment na het uitkomen. Daar vergelijkt de test camera's terwijl bij sommige spelers een film loopt of net begint. De overige metingen van `fresh` slagen. Of deze twee vóór de aanpassing ook al werden afgekeurd, is niet nagegaan.
- Pijlen in de laatste ronde: 52 van de 161 s in beeld. In 83 s was het doel zo dichtbij dat het teken genoeg was, in 13 s was er geen doel (vooral de films) en in 13 s werd de route berekend.
- Snelheid op deze pc: gemiddeld 60 fps en hoogstens 199 draw calls. Dat zegt niets over een goedkope telefoon.

**Schaalproef S5 bij het voerdek**

Gedaan op de gesimuleerde telefoon, met de voercamera, omdat het bord is verplaatst en de gestalte erbij kwam. Fase, XP en maat zijn daarvoor alleen op het scherm van de tester gezet.

| Vorm | XP | Maatfactor | Bord voor Voltide | Voorste lichtpalen voor Voltide |
| --- | --- | --- | --- | --- |
| Hatchling | 0 en 479 | 0,82 | Nee | Nee |
| Hatchling | 479 | 1,03 | Nee | 2 tot 3 van de 37 delen |
| Adult | 480 | 0,82 en 1,03 | Nee | 2 van de 37 delen |
| Adult | 1.699 | 1,03 | Nee | 1 van de 37 delen |
| Evolved | 1.700 | 0,82 | Nee | Nee |
| Evolved | 3.200 en 3.500 | 1,03 | Nee | Nee |

Alle delen van Voltide zijn steeds in beeld. Bij de hatchling is ook de gestalte van licht helemaal vrij.

| Kleinste, 0 XP | Hatchling, 479 XP | Grootste, 3.200 XP |
| --- | --- | --- |
| ![](beelden/schaal-kleinste.jpg) | ![](beelden/schaal-479xp.jpg) | ![](beelden/schaal-3200xp.jpg) |

**Afwijkingen van het plan**

- De film zelf eindigt bij het nest, omdat Jimmy daar nu voert. De blik gaat na de eerste hap naar het veld.
- Kaarten en meldingen bedekken het doelteken nog heel kort, samen 1,6 s in de eerste 138 s.
- Voltide kan door de gestalte van licht heen lopen.
- De gestalte heeft de standaardmaat van een Adult (15 studs). Jimmy's eigen Adult wordt 0,82 tot 1,03 keer zo groot. Dat blijft geheim tot de film.
- De gloed van de gestalte gebruikt een negatieve transparantie op het materiaal ForceField. Roblox beschrijft dat niet, dus het kan na een update anders ogen.
- De groeibalk begint bij elke nieuwe levensfase wel leeg, want hij toont de echte verhouding.
- Op de telefoon bedekt de knop "Attack zones" de bovenkant van de kop van een Adult en een Evolved. Dat was al zo en is niet aangepast.
- Staat "minder beweging" aan, dan draait de camera niet mee en flitst de gestalte niet. Het randteken werkt dan nog wel. Dit staat in de code en is niet getest.

**Niet getest:** een echt kind, een echte telefoon (ook niet hoe de gestalte er daar uitziet), een controller en een trage verbinding. De schaalproeven S1 tot en met S4, S6 en S7 zijn niet opnieuw gedaan.

**Let op bij de cijfers:** in de trechter staat voeren nu vóór verzamelen ([Milestones.luau](../../src/server/Milestones.luau)). Vergelijk die stappen niet met metingen van een oudere versie. Loopt Jimmy eerst weg om planten te pakken, dan komt verzamelen toch eerst.

## Opnieuw draaien

De scripts staan in [tests](tests), buiten Rojo.

- [Recorder.luau](tests/Recorder.luau) schrijft mee, [Legs.luau](tests/Legs.luau) speelt. Kopieer ze tijdelijk naar `src/client` als `_JimmyRecorder.client.luau` en `_JimmyLegs.client.luau`.
- [_FilmAvatar.client.luau](tests/_FilmAvatar.client.luau) meet hoeveel beeld het poppetje in elke film vult.
- [Checks.luau](tests/Checks.luau) controleert de eerste hap, de Turbo Press en de trechter op de server. [first_upgrade.py](tests/first_upgrade.py) rekent de economie door.
- Beoordeel pijlen en doelteken op het scherm zelf of met een opname van het Studio-venster. De schermfoto-tool van Studio MCP laat ze weg.
- Zet op Workspace `ProgressTest` op een nieuwe naam. `JimmyMode` op `play` laat het script spelen, leeg laat je zelf spelen.
- Tijdlijnen: [JIMB2](tests/JIMB2.txt) (volledig tot 80 s) en [JIMB4](tests/JIMB4.txt) (selectie tot 201 s).
- Haal na afloop beide scripts en attributen weg.

## Wat een echte test nog moet uitwijzen

- Vijf kinderen van 7 tot 9, op een telefoon, zonder hulp. Let op twee dingen: voeren ze Voltide uit zichzelf, en begrijpen ze de gestalte van licht?
- Een gloednieuw account op een goedkope telefoon, met stopwatch vanaf Play.
- Het bouncecijfer in Creator Hub na publicatie. Er zijn nu geen cijfers.
