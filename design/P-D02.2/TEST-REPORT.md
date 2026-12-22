# P-D02.2 · Harborfields

## Spelerskaart

Voer Voltide tot Adult. Druk V en verken Harborfields. Beweeg met WASD, richt met de rechtermuisknop en gebruik 1, 2 of 3. Loop naar buit. Sta stil en druk V om terug te keren. Gebruik in de faciliteit E voor één voorwerp of F voor een stapel.

## Wat er speelt

Dezelfde dertig objecten, schademodellen, aanvalstijden en geïmporteerde vormen uit P-D02.1 blijven in gebruik. De server berekent inzet uit de eigen XP en fase. Adult begint bij 480 XP, Evolved bij 1700. Een nieuwe inzet herstelt alle HP en bouwt Harborfields opnieuw op. Testvormen en gratis resets zijn verwijderd om het verband tussen voeren en vechten meetbaar te maken.

| Vijand | HP | Snelheid | Bereik | Waarschuwing | Straal | Schade | Herstel |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| Light | 42 | 17 | 31 | 1,05 s | 5 | 11 | 2,2 s |
| Heavy | 116 | 9 | 37 | 1,85 s | 10 | 26 | 3,3 s |
| Guardian MK-I | 340 | 11 | 31 | 1,8 s | 10 | 30 | 2,7 s |
| Guardian dichtbij | idem | idem | <14 | 0,98 s | 8 | 22 | 2,7 s |

De vijand kiest een punt bij het richten. Verlaat de rode cirkel of gebruik intacte dekking. Tijdens herstel geeft een groene kern 55% extra schade aan. De klauw kiest één vijand vóór het gebouw, de grondslag kan een groep raken en Stormbreuk doet tegen Heavy 122% van de elektrische basisaanval. Tegen voertuigen heeft de grondslag een lagere schadefactor. Er is nog geen reden uit menselijk spel om een extra ontwijkknop toe te voegen.

De score telt 4 per gesloopt object, 9 per verslagen vijand en 0,42 per seconde tot maximaal 44 tijdpunten. Alleen wachten kan niveau 3 niet bereiken. De drempels zijn 0, 12, 45, 88 en 143. Maximaal 0, 2, 3, 4 en 5 vijanden tegelijk. Elke golf wordt één keer toegevoegd met minimaal 3,8 s tussen aankomsten. De Guardian heeft voorrang in de wachtrij.

| Bron | Buit | Recept | XP |
| --- | --- | --- | ---: |
| Schuur, molen, soms winkel of huis | Concentrated Biomass | Concentrated Nutrition | 30 |
| Watertoren, Heavy, 30% van Light | Energy Cell | Charged Nutrition | 60 |
| Gemeentehuis | Experimental Biomass | Experimental Nutrition | 120 |
| Guardian MK-I | Mech Core | Titan Nutrition | 250 |

De eerste cottage garandeert biomassa als er nog geen buit is verschenen. Een voorwerp is na 0,65 s oppakbaar binnen de lichaamsstraal plus vijf studs. De lokale modellen volgen de posities en verwijderingen van de server. Bij verlies blijft de verzamelde basisbuit behouden. Extractie duurt 3,2 s na herstel en stopt bij bewegen of schade. Alleen Bio krijgt een afgeronde bonus bij factoren 1 / 1,10 / 1,25 / 1,50 / 2. Kleine partijen kunnen daardoor nul extra geven.

Groene INPUT laadt eerst Core, Lab, Cell en Bio uit de sessievoorraad, daarna planten uit de rugzak. Alles doorloopt dezelfde wachtrij, pers, band, opslag, draaglimiet en voeranimatie. Het veld blijft nodig tot Adult. De basisvoeding levert 10 of 20 XP. Een industrieel apparaat verwerkt ook buit sneller. Een Core geeft ruim een vijfde van de 1220 XP tussen Adult en Evolved, wat de waarde van veldwerk later kan verminderen.

## Verificatie in Studio

Een automatische Play-client gebruikte de gewone interacties van de [veldroute](../P-D01.2/StudioRoute.luau) met als stopgrens 480 XP. Adult werd bereikt na 128,10 s. De lopende voerbeurt eindigde op 510 XP. Daarna wisselden [aanvallen](Route.luau) en [verwerken](Process.luau) elkaar af zonder XP of vormen toe te kennen. De route kent posities, vuurt via dezelfde RemoteEvent als de speler en gebruikt zijwaartse beweging bij een waarschuwing. In de eerste ronde probeert hij na de eerste buit herhaaldelijk te vertrekken. In de derde blijft hij bewust staan.

| Ronde | XP / HP start | Eerste sloop / buit / opgepakt / vijand (s) | Aanvallen 1 / 2 / 3 | Sloop / kills | Schade | Duur en resultaat |
| --- | --- | --- | --- | --- | ---: | --- |
| [Kort](early.json) | 510 / 180 | 0,63 / 2,67 / 3,40 / 2,73 | 1 / 1 / 1 | 3 / 0 | 99 | 22,93 s, extractie |
| [Volledig](full.json) | 670 / 188 | 0,62 / 2,67 / 3,42 / 2,77 | 32 / 27 / 18 | 30 / 9 | 37 | 107,00 s, extractie |
| [Stilstand](defeat.json) | 1520 / 225 | 0,55 / 0,55 / 1,42 / 0,55 | 0 / 1 / 0 | 4 / 0 | 225 | 37,60 s, verlies |

Schade in het laatste logboek bedraagt 231 vóór begrenzing op resterende HP. Bij terugkeer bleef 1520 XP staan, Bio steeg van 18 naar 19, de camera was Custom, de avatar was vrij en het dorp verdwenen. Twee extracties op drie pogingen zijn het gevolg van de scenario's. Het is geen schatting van menselijk succes.

In de lange ronde vielen de niveauwissels op 2,77 / 11,30 / 28,65 / 45,05 s. De Guardian viel op 55,61 s, na 10,57 s. Twaalf vijandelijke aanvallen deden geen schade. De eerste buit, tegenstand en Guardian kwamen veel eerder dan de richttijden. Na de laatste vijand was er nog bijna een minuut zonder druk. Test met mensen of een latere laatste golf meer spanning geeft. De route kiest vaker de klauw dan de grondslag, maar de beslisregels bepalen mede die uitkomst.

[Extractiepoging](danger22.png) · [Heavy](combat9.png) · [Guardian](guardian23.png) · [Terugkeer](end22.png)


### Productie en balans

1. [Eerste lading](food1.json) gaf 30 XP uit één Bio en 130 uit reeds aanwezig veldvoer. Na 2,21 s kwam het eerste gevechtsvoer uit de pers.
2. [Tweede lading](food2.json) gaf 850 XP uit één Core, één Lab en acht Cells. Tien stuks waren na 22,19 s geproduceerd. Het laatste voer was binnen 28,81 s inclusief lopen en voeren verwerkt.
3. [Derde lading](food3.json) gaf nog 360 XP uit twee Cells en acht Bio uit de gecombineerde voorraad. Evolved was bereikbaar door te voeren. [Herinzet via V](evolved22.png) gaf bij 1880 XP 299 HP. De eerste Adult had 180 HP. De groeifactor voor elektrische schade steeg van 0,73 naar 1,57.

De eerste en derde ronde gaven elk één Bio op straat, verzameld en bijgeschreven. In ronde twee zijn alle 16 drops opgepakt. Negen Bio, vijf Cells, een Lab en een Core werden toen met bonus 18, 10, 1 en 1. De potentiële 1510 XP overstegen het volledige Adult-traject. Daarom geldt in de uiteindelijke versie de vermenigvuldiger alleen voor Bio en zijn de willekeurige kansen voor Cottage, Shop en Light van 12/15/55 naar 4/6/30 procent gegaan. De gegarandeerde beloningen blijven. De eerste drie meetbestanden beschrijven de eerdere balans.

De [losse servertest](Checks.luau) controleert ontwijken en geraakt worden, zichtlijn vóór en na instorting, beide Guardian-aanvallen, herstel, doden, afstand tot buit, dubbel oppakken en dubbel afrekenen. De [machinetest](Recipes.luau) produceerde op een kopie alle vier recepten in 8,93 s met de snelheidsupgrade. Voer deze controles op de server in een verse Play-sessie uit. In Edit bleef een oude configuratie in de modulecache zitten.

### Hertest en prestaties

Voor de [aparte Evolved-hertest](evolved.json) zijn in een nieuwe Play-sessie alleen de tijdelijke fase- en XP-attributen op de eerder bereikte 1880 XP ingesteld. Dit is een gevechtstest. De drie voorafgaande cycli bewezen de groei via voeren. De laatste interfacecontrole gebruikte dezelfde methode op 480 XP, onderbrak de eerste extractie door beweging en keerde bij de tweede terug. De Rojo-build slaagde en Studio is in Edit opgeslagen.

Evolved haalde 30 doelen en 9 tegenstanders in 63,30 s met 22 schade. Eerste sloop en buit vielen op 0,53 s, eerste pickup op 1,42 s. Niveaus 2–5 begonnen op 0,55 / 6,45 / 18,23 / 32,58 s. De Guardian was actief van 33,60 tot 42,36 s. De aanvalverdeling was 10 / 17 / 11. Alle 14 drops werden verzameld. De teruggekeerde voorraad bevatte 14 Bio inclusief 7 bonus, 5 Cells, 1 Lab en 1 Core. Potentieel 1090 XP. Ook nu kan een bijna perfecte ronde dus nog veel groei geven. Na afloop waren wereld en markeringen weg, de avatar vrij en de camera weer Custom.

[Light en richting](final1.png) · [Gecombineerde aanval](final6.png) · [Guardian en buit](final7.png) · [Laatste resultatenvenster](overlay23.png)

| Ronde | Frames | Gem. fps | >33,34 ms | Max. vijanden | Max. puin | Piek MB |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| Kort | 1369 | 59,7 | 5 | 2 | 31 | 3992 |
| Volledig | 6414 | 59,9 | 13 | 3 | 40 | 4059 |
| Stilstand | 2255 | 60,0 | 1 | 2 | 31 | 3940 |
| Evolved | 3792 | 59,9 | 9 | 2 | 40 | 3935 |

RenderStepped-frames gedeeld door de rondeduur, geheugensample elke dertig frames via Stats voor de hele Studio-client. Geen geïsoleerde geheugenprofilering. De populatiegrens van vijf is niet bereikt.

## Grenzen en vervolg

De voorraad leeft op de server per speler in deze sessie. Verlaten sluit de ronde af en wist de voortgang bij een volgend bezoek. Er is geen duurzame opslag, herstel na uitval of gedeelde gevechtsruimte. De client stuurt beweging, richting en het aanvalsslot. De server beheert schade, cooldowns, buit en afrekening per ronde. Een oud ronde-ID kan geen nieuwe buit claimen.

De modellen gebruiken kopieën van het bestaande met Resurface gemaakte Studs-blok. De plugin is niet opnieuw bediend. De rode vlakken en lichtaccenten zijn glad. Voertuigen en de mech bewegen als één model. Ze kunnen Voltide overlappen. Het zoeken naar een omweg is begrensd en smalle doorgangen kunnen tijdelijk blokkeren. Bij drukke gevechten kunnen schermlabels samenvallen of achter de HUD verdwijnen. Er is geen langdurige test op telefoon, onder vertraging of met meerdere spelers. Nieuwe gebieden, campagnes, extra soorten, eindanimaties en definitief geluid zijn uitgesteld.

Test eerst of de speler bewust dekking zoekt en weet dat bewegen of schade de extractie onderbreekt. Vergelijk daarna de huidige wachttijd en waarde van de bonus met de momenten waarop spelers vrijwillig vertrekken. Controleer vooral of na een succesvolle ronde veldwerk aantrekkelijk blijft en hoe vaak spelers de capaciteit van de machine uitbreiden.

## Menselijke speeltest

Er zijn geen menselijke uitslagen voor deze versie. Geef alleen de spelerskaart en bied ruimte voor drie volledige cycli van aanval, verwerking en voeren. Stop als de speler wil ophouden en noteer tijd en aanleiding. Leg per ronde vast of de speler bij aankomst van vijanden van aanpak verandert, voorrang geeft aan één vijand of gebouw, naar buit beweegt, een specifieke grondstof zoekt, risico neemt, vrijwillig vertrekt, buit verwerkt en zelf weer vertrekt.

| Ronde | Gedrag en tijdstip | Vertrek of verlies | Verwerking en herinzet |
| --- | --- | --- | --- |
| 1 | | | |
| 2 | | | |
| 3 | | | |

Vraag na afloop om een score van 1 (helemaal oneens) tot 5 (helemaal eens).

| Uitspraak | Score | Observatie |
| --- | --- | --- |
| 1. Ik bestuur Voltide graag | | |
| 2. Aanvallen voelen krachtig | | |
| 3. Gebouwen slopen geeft voldoening | | |
| 4. Tegenstand maakt het spannend | | |
| 5. Vijanden gedragen zich interessant | | |
| 6. Ik begrijp inkomende aanvallen | | |
| 7. Ik kan schade door vaardigheid vermijden | | |
| 8. De aanvallen hebben elk een eigen nut | | |
| 9. Nieuwe buit ontdekken is spannend | | |
| 10. Buit oppakken geeft voldoening | | |
| 11. Ik begrijp wat buit waard is | | |
| 12. Voor betere buit vecht ik graag door | | |
| 13. Het moment van vertrek kiezen is interessant | | |
| 14. Terugkeren voelt lonend | | |
| 15. Buit verwerken is de moeite waard | | |
| 16. Bijzonder voer geven voelt zinvol | | |
| 17. Ik merk dat Voltide sterker wordt | | |
| 18. Ik wil opnieuw aanvallen | | |
| 19. Ik wil Guardian MK-I verslaan | | |
| 20. Ik wil grotere gebieden ontdekken | | |

## Bestanden en dekking

- Nieuw in de broncode zijn `src/shared/DefenseConfig.luau`, `src/server/Defense.luau`, `src/server/RaidLoot.luau` en `src/client/DefenseView.luau`.
- Aangepast onder `src/shared` zijn Biomass en FeedingConfig. Onder `src/server` zijn Rampage.server en Processor aangepast. Onder `src/client` gaat het om Rampage.client, RampageHUD, Breakage, Feeding.client en FeedingMotion. Alle modules gebruiken Luau.
- README.md en BACKLOG.md beschrijven de bediening en koppelen F16, F17, F24–F27, F49, F79–F85 en F87–F99 aan de implementatie.
- In deze map staan de controles, meetroutes, logboeken en Studio-opnamen. De scripts hier staan buiten de Rojo-boom.
