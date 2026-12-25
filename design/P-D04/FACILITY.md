# P-D04 · Progressieve Kaiju Base

Bijgewerkt op 25 december 2026 voor het [laadstation](../Core-Loop/VOEREN-TRAINEN-VERDIENEN.md).

Grow your Kaiju. Expand your facility. Conquer bigger challenges.

De basis van de speler groeit mee met Voltide en met de aankopen van de speler. Er is geen apart facility-level. Elke module leidt zijn trap af uit voortgang die al werd opgeslagen.

De stijl is **Cinematic Stylized Low-Poly**, volgens [ART_DIRECTION.md](../ART_DIRECTION.md) en [KAIJU_SCALE.md](../KAIJU_SCALE.md). De eerdere stenen stijl met noppen is vervallen.

## Plattegrond

Alle posities zijn lokaal ten opzichte van het plot: oorsprong in het midden van de habitat, +X oost, +Z zuid. Op de wereldkaart is elk eiland een achtste of drie achtste slag gedraaid, zodat de steiger naar het midden van de lagune wijst. De windrichtingen in dit document zijn dus de lokale. Zie `src/shared/Layout.luau`.

| Plek | Module | Kleur |
| --- | --- | --- |
| Midden | Kaiju Habitat (72 × 58 studs) | groen |
| Noordwest | Plant Field | groen |
| Zuidwest | Energy Press en rek met energie | oranje, cyaan |
| West van de habitat | Charging Station, met de Kaiju tussen de palen en de omzetter ernaast | cyaan, daarna de kleur van het element |
| Zuidoosthoek van de habitat | Hatchery | violet |
| Noord | Attack Gate | geel, violet licht |
| Noordoost | Loot Intake | amber |
| Oost | Workshop | amber |
| Zuidoost | Laboratory | violet |
| Zuid | Strand, steiger en ingang | geel |
| Buitenrand | Vier gemarkeerde uitbreidingskavels | geel |

De laadroute blijft gelijk zodra de basis staat: de speler loopt alleen van het veld naar de invoer, 17 studs. De pers vult het rek en een leiding boven de grond brengt de energie naar het station.

Er zijn vier plekken rond één lagune, elk met het midden op 240 studs van het midden van de lagune. De basis is overal gelijk, alleen de kust verschilt:

| Plek | Ligging | Kust |
| --- | --- | --- |
| 1 | Noordwest | Basaltpieken (`Peaks`) |
| 2 | Noordoost | Zandbaai (`Bay`) |
| 3 | Zuidwest | Waterval (`Falls`) |
| 4 | Zuidoost | Rotsboog (`Arch`) |

Een vrije plek toont de kust met wilde begroeiing (`Wild`). De vulkaan, de verre eilanden, de stad en de oceaan bestaan één keer en worden door elke client zelf getekend. Zie [vier eilanden](../Feed-Your-Kaiju-Multiplayer/TEST-REPORT.md) en [Research Island in beweging](../Research-Island/RESULT.md).

### Het eerste beeld

Een nieuwe speler staat elf studs van het ei, met het ei rechts van het midden en de open zee erachter. Na het uitkomen blijft de eerste hatchling in het nest tot de film voorbij is. Dan loopt hij naar het station en krijgt hij daar zijn eerste lading, gratis.

Wie stilstaat, ziet het beeld met hem meedraaien en ziet zo ook het veld en de processor. Elke stap, toets, tik of stick geeft de camera direct terug. Met Reduced Motion draait het beeld niet mee. Zie `src/client/FirstLook.luau`.

## Architectuur

| Onderdeel | Bestand | Taak |
| --- | --- | --- |
| Plattegrond | `src/shared/Layout.luau` | Pads, oogstplekken, machinelijn, de vier plekken, cameraposities |
| Modules en eisen | `src/shared/FacilityConfig.luau` | Module-id's, trappen, eisen, teksten, volgende doel |
| Kleuren | `src/shared/ArtTokens.luau` | Enige bron voor kleuren van wereld en HUD, kopie uit de Art Kit |
| Plekken en verblijven | `src/server/Plots.luau` | Vier vaste plekken. Een verblijf is de tijd van één eigenaar op een plek, met een eigen nummer |
| Bouwen en vervangen | `src/server/Facility/init.luau` | Vergelijkt het plot met de voortgang en bouwt het verschil |
| Bouwtekeningen | `src/server/Facility/Modules.luau` | Eén functie per module, per trap |
| Bouwstenen | `src/server/Facility/Build.luau`, `Kit.luau` | Muren, borden, pads, botsvormen en modellen |
| Eiland | `src/server/Facility/Scenery.json` | Rotsen, planten, steiger en eerste pad, gemaakt door `compose_island.py` |
| Archipel | `src/shared/Archipelago.json` | Vulkaan, verre eilanden, stad, rif en merktekens voor golven en lava, ook uit `compose_island.py` |
| Maten van modellen | `src/shared/Meshes.luau`, `Shapes.json` | Maat en middelpunt van elk model, voor server en client |
| Levend eiland | `src/client/Island/` | Eén beheerder voor zee, wind, waterval, lava, onderzoekers, drone, boot, vogels en geluid |
| Kaiju van iedereen | `src/client/KaijuViews.luau`, `FeedingMotion.luau` | Eén Voltide per bezet eiland, weg zolang de eigenaar aanvalt |
| Eigen schermen en kratten | `src/client/Readouts.luau` | Tekst op de machines en buit in het Loot Intake, alleen op de client van de eigenaar |
| Spelersessies | `src/server/Feeding.server.luau` | Uitbroeden, oogsten, persen, laden, omzetten, opgroeien, kopen |
| Meetpunten | `src/server/Milestones.luau` | Zeventien eerste keren met speeltijd |
| Bouwmoment | `src/client/FacilityFX.luau` | Onderdelen vallen op hun plek, energiering, geluid |
| Eerste beeld | `src/client/FirstLook.luau` | Beelduitsnede bij het ei en de blik naar het station |
| Blik van Voltide | `src/client/Attention.luau` | Waar hij naar mag kijken |
| Titans, eieren en onderzoek | `src/server/Dynasty.luau`, `src/client/Titans.luau`, `Panels.luau`, `Looks.luau` | De kernlus na de eerste volgroeide Kaiju, zie [CORE_LOOP.md](../Core-Loop/CORE_LOOP.md) |
| Wegwijzer | `src/client/Guide.luau` | Pijlen langs een beloopbare route |
| HUD | `src/client/Feeding.client.luau` | Toont alleen wat nu van belang is |

De openbare status van elke plek staat in `ReplicatedStorage.FacilityPlots.Plot_n`: levensfase, XP, stemming en modules. Saldo, buit en voorraad staan in `PlayerGui.FacilityState` en bereiken alleen de eigenaar. Clientcode leest beide met `MyPlot.value(sleutel)`. Het model staat in `Workspace.Facilities.Plot_n` en streamt mee, de kust (`Coast_n`) blijft altijd staan. Sjablonen staan in `ServerStorage.FacilityModules` en worden pas gebouwd als iemand ze nodig heeft.

### Een module toevoegen

1. Voeg een regel toe aan `Config.Modules` met een vaste `Id`, trappen en eisen.
2. Schrijf een functie met dezelfde naam in `Facility/Modules.luau` en zet het draaipunt in `Modules.Anchors`.
3. Komt er een pad bij, zet die in `Layout.Pads` en noem hem bij de module.

Een met de hand gemaakt model gaat voor op de code. Zet het als `ServerStorage.FacilityModules.<Id>.T<trap>` met het draaipunt op het anker van de module.

### Botsen en camera

De modellen zelf botsen niet. Eenvoudige onzichtbare vormen (`b.collider`, `b.hull`) bepalen waar je loopt. Alles wat boven het middel van de speler uitkomt en minstens 0,8 stud breed is, is wel zichtbaar voor de camera. Staat zoiets tussen de camera en de speler, dan wordt het doorzichtig (`Invisicam`) in plaats van dat de camera naar voren springt. Dat gaat vanzelf op maat, ook voor nieuwe modellen (`hides` in `Build.luau`).

## Trappen en eisen

| Module | Trap 1 | Trap 2 | Trap 3 | Trap 4 |
| --- | --- | --- | --- | --- |
| Grounds | start | Adult | Evolved | |
| Habitat | start | Adult | Evolved | |
| Hatchery | start | Adult | Evolved | |
| Field | start | veld II | veld III | |
| Processor | start | pers II | pers III | |
| Turbo | $100 | | | |
| Storage | $200 | | | |
| Station | start | Adult, met omzetter | Evolved | |
| Gate | Adult | Evolved | | |
| Intake | eerste aanval | zes aanvallen | | |
| Workshop | eerste aanval | eerste veld- of perstrap | drie trappen samen | |
| Lab | eerste aanval en twee Workshop-upgrades | Evolved, veld III en pers III | | |

Alleen Grounds, Habitat, Hatchery, Station en Gate groeien mee met de Kaiju, tijdens de film van Adult en Evolved. Al het andere koop of verdien je. Tijdens het laden wordt er nooit gebouwd.

Vanaf 100 groei staat in het noorden een gemarkeerde kavel voor de Gate. Na de eerste aanval staat er een voor het Lab. De borden noemen alleen de voorwaarde.

De eerste aanval vraagt geen gevechtsbuit. Adult is genoeg.

Levensfase en groei in deze tabel zijn het hoogste dat de speler ooit bereikte. Een nieuw ei laat de basis dus staan, en vanaf het tweede ei blijft het Lab altijd open. De pads zijn `Hatch`, `Supply` en `Console` bij de pers, `Charge` bij het station, `Upgrade`, `Research` en `Deploy`.

## Economie

| Lus | Route |
| --- | --- |
| Energie | Veld → planten → pers → leiding → laadstation → groei |
| Elementen | Aanval → Volt, Lava of Slime → laadstation → vier keer zoveel groei en een strain |
| Bouwen | Aanval → dollars en Alloy → Workshop → beter veld en betere pers |
| Onderzoek | Dollars en Alloy → Laboratory → alle Kaiju sterker |
| Kaiju | Volgroeid → Titan Hatchery → nieuw ei, de Titan blijft |

De Turbo Press komt eerst, want die merk je meteen: de pers loopt 1,3 tot 1,75 keer zo snel (`Turbo` in `FeedingConfig`). Alle prijzen staan in [het plan](../Core-Loop/VOEREN-TRAINEN-VERDIENEN.md#wat-je-met-dollars-doet).

## Koppeling met bestaande systemen

| Systeem | Status |
| --- | --- |
| Voltide-modellen, houdingen en groei | Vorm, maat en animatie ongewijzigd. Latere soorten en genen kleuren hetzelfde model. De bewegingscode rekent nu in een frame per plot. |
| Pers en voorraad | Eén plant, één soort energie. Drie persen en de Turbo Press |
| Laden | De server geeft elke 1,1 seconde één lading. De Kaiju kijkt naar het westen |
| Gebiedskeuze (V) | Werkt nog en is ook te openen bij de Gate |
| Gevecht, verdediging, buit | Niveau 1 met dezelfde regels, daarboven dreigingsniveaus. Eén ronde per speler tegelijk |
| Aanvalsgebieden | Zelfde gebouwen zonder noppen, met de zee en lagune van het eiland eromheen |
| Profielen | Zelfde DataStores, versie 5 |

## Bouwmoment

De server controleert de aankoop, boekt af, markeert het profiel voor opslag en vervangt daarna de module. Daarna volgt een bouwmoment van ongeveer één seconde zonder dat de speler de besturing verliest. Wie terugkomt ziet de basis meteen zoals hij was.

Haakjes voor latere onthullingen:

- Server: `Facility.FacilityModuleUnlocked`, `Facility.FacilityModuleUpgraded` (speler, id, trap, naam) en `Facility.FacilityExpansionCompleted` (speler, aantal).
- Client: `FacilityFX.Built` (id, trap, naam, nieuw, model).
- Kaiju: de bestaande events `Hatched`, `Matured` en `Evolved`.
- Cameraposities: `Layout.Reveals`.

## Opslag

Er zijn optionele velden bij gekomen: `marks` (tijd van elke eerste keer), `playtime` en de velden van de kernlus (Titans, soort, gen, onderzoek, niveaus). De save heeft nu versie 5. Een oudere save wordt bij het laden omgezet, zie [Profile.luau](../../src/server/Profile.luau). Voor bestaande spelers krijgen behaalde mijlpalen tijd 0. Ze tellen zo niet mee als snelle eerste keer.

## Veiligheid

- De server kijkt alleen naar de sessie van de speler die het verzoek stuurt, op zijn eigen plot, op de juiste pad.
- Elke aankoop noemt de trap die de speler zag. Een dubbele tik koopt nooit de volgende trap.
- De vloer van de startbasis wordt nooit vervangen. Een nieuwe module staat er al voordat de oude verdwijnt.
- Wie in een nieuwe muur of machine zou staan, gaat naar de dichtstbijzijnde vrije plek.
- Wie in het water valt, komt terug bij de ingang en houdt alles vast.

## Modellen

Het laadstation, de leiding, de omzetter en de mech komen uit **Facility Station**, asset `117918575552147`, versie 1. Dat zijn 24 modellen met samen 18.206 driehoeken, gemaakt door [build_station.py](../../tools/facility-art/build_station.py). Het station en de omzetter zijn gebouwd met onderdelen uit de kits SciFi_Space en Dungeons_Realms, in de kleuren van ArtTokens. De mech is eigen werk.

De modellen van de basis komen uit **Facility Low Poly**, asset `74245763916715`, versie 3. Dat zijn 73 modellen met samen 28.115 driehoeken en één kleine palettextuur (`130228822299408`) met de kleuren uit ArtTokens. De vulkaan, de verre eilanden, het water, het rif, de palmen in twee delen en alles wat leeft komen uit **Facility Archipelago**, asset `80323955340006`, versie 2, met 50 modellen en samen 13.406 driehoeken.

- Zelf gemaakt in Blender: machines, pers, tanks, poort, lab, werkplaats, muren, planten, steiger, boot en voeding.
- Uit de kits, opnieuw ingekleurd: rotswanden en wolken (`City`) en de rotsboog (`NatureBiomes_TropicalJungle`).

| Stap | Script |
| --- | --- |
| 1. Modellen bouwen | `tools/facility-art/build_lowpoly.py` en `build_archipelago.py` (Blender, zonder venster), schrijven naar `assets/upload` |
| 2. Eiland samenstellen | `tools/facility-art/compose_island.py`, schrijft `Scenery.json`, `Archipelago.json` en `Shapes.json` |
| 3. Routes controleren | `tools/facility-art/check_routes.py`, meet de afstand van boot, drone en vogels tot elk model |
| 4. Uploaden en installeren | `tools/facility-art/install_kit.luau` in Studio |

`assets/upload` staat in `.gitignore`, omdat er bewerkte kitmodellen in zitten en de kits een licentie hebben.

Zes effen vormen komen nog uit twee eerdere uploads: ring, tankglas, tandwiel, bord en bordrand (`130522474378065`) en een koraal (`78285946388655`). De derde eerdere upload (`95983518951623`) wordt niet meer gebruikt. Ontbreekt een model, dan zet het spel een effen blok met dezelfde maat neer.

## In de Studio-place

Rojo synchroniseert alleen scripts. Dit staat in de place zelf:

- `ServerStorage.FacilityLowPoly` (73 modellen), `ServerStorage.FacilityArchipelago` (50 modellen), `ServerStorage.FacilityKit` (6 vormen) en `ReplicatedStorage.FacilityArt` (54 modellen die de client zelf tekent).
- `ServerStorage.Archive_PD03`: het oude eiland (`ResearchPlot`) en de oude `SpawnLocation`, verplaatst en niet verwijderd.
- `Players.CharacterAutoLoads` staat uit. De speler verschijnt zodra het eigen plot klaar is.
- `Workspace.StreamingTargetRadius` is 384 in plaats van 1024.
- De servergrootte van de place is 4 (was 50).
- `StarterGui.ScreenOrientation` is `LandscapeSensor` in plaats van `Sensor`. Het gevechtsscherm heeft de breedte van een liggende telefoon nodig.
- Belichting volgens de art direction:

| Instelling | Nu | Eerder |
| --- | --- | --- |
| ClockTime, GeographicLatitude | 13,6 en 38 | 14,5 en 0 |
| Brightness, ExposureCompensation | 2,7 en 0,05 | 3 en 0 |
| Ambient, OutdoorAmbient | 112,104,102 en 168,158,152 | beide 70,70,70 |
| Environment Diffuse, Specular | 0,3 en 0,1 | niet genoteerd |
| Atmosphere density, offset, haze, glare | 0,27 · 0,12 · 0,6 · 0,15 | 0,3 · 0,25 · 0 · 0 |
| Atmosphere color, decay | 177,217,229 en 117,170,214 | 199,199,199 en 106,112,125 |
| Bloom intensity, size, threshold | 0,45 · 18 · 1,9 | 1 · 24 · 2 |

## Afwijkingen van de art direction en de schaalhandleiding

| Richtlijn | Nu | Reden |
| --- | --- | --- |
| Verblijf 120 × 120 bruikbaar | 72 × 58 | De looproutes blijven zo kort als de opdracht vraagt. De grootste Voltide raakt er in 30 seconden meten niets. Een langere of bredere soort vraagt een groter verblijf. |
| Inzetpoort 40 × 50 | 26 × 28 voor Adult, 38 × 43 vanaf 715 kracht | Voltide loopt er niet doorheen, de inzet wisselt van gebied. Bij brullen reikt hij tot 47 studs. Wie er later een loopanimatie van maakt, moet de poort eerst vergroten. |
| Aanvalsgebieden in dezelfde stijl | Alleen noppen weg en zee aangepast | De art direction begint met het eiland en de voerroute. Harborfields is de volgende stap. |
| Aanval 66–76° beeldhoek | 62° | Bestaande waarde, niet gewijzigd |
| Vaste kleuren van Voltide (hoofdstuk 32) | Een soort of gen verkleurt hetzelfde model | Anders ziet niemand wat de speler heeft gemaakt. Het eerste ei en Tide houden de vaste kleuren. |
| Voltide-kleuren en ei uit het concept | Bestaande modellen | De art direction laat `VoltideForms` leidend. Het ei is daardoor smaller dan in `spawn.png`. |
