# Feed Your Kaiju

Je begint op een low-poly eiland met één ei, in een vulkanische archipel met een verre stad. Broed het uit en loop met je Kaiju naar het **laadstation**. Daar laadt hij zich op en groeit hij voor je ogen. Jij houdt de voorraad op peil: planten van je eigen veld en elementen uit de steden die je aanvalt.

**De kernlus is aanvallen, laden, groeien.** Met Volt, Lava, Slime of een mix bepaal je wat hij wordt. Elke stad geeft vooral één element. Een grotere Kaiju kan een zwaardere stad aan. De titel wordt "Grow Your Kaiju, Destroy Cities"; op Roblox verandert die pas met deze versie.

Een volgroeide Kaiju is het begin en niet het einde. Hij wordt een **Titan**, bewaakt je eiland en haalt materiaal voor de volgende. Jij krijgt een nieuw ei zodra je één aanval hebt gewonnen. Waarmee je laadt bepaalt zijn strain, hoe ver je komt in aanvallen bepaalt hoe zeldzaam het volgende ei is. Vier strains maal zeven zeldzaamheden vullen het Titan Log. Zie [de kernlus](design/Core-Loop/CORE_LOOP.md) en [het plan van het laadstation](design/Core-Loop/VOEREN-TRAINEN-VERDIENEN.md).

Er zijn **tien soorten Kaiju**. De eerste is altijd Voltide, daarna beslist het ei. Elk ei heeft een eigen **DNA**: zeldzaamheid, categorie, mutatie en aanleg liggen vast zodra het verschijnt. Het Kaiju-profiel laat daar per groeifase meer van zien. Zie [Kaiju DNA](design/Kaiju-DNA/KAIJU_DNA.md).

Eén server telt **vier eilanden rond één lagune**, voor vier spelers. Iedereen heeft een eigen eiland, Kaiju, voorraad en aanval en ziet de Voltides van de buren. Wie binnenkomt, krijgt de eerste vrije plek. De plek wordt niet opgeslagen, de voortgang wel.

| Handeling | Toetsenbord | Controller | Telefoon |
| --- | --- | --- | --- |
| Planten laden, element kiezen of kopen | E | X | Linkerknop |
| Eén stuk, of de tweede aankoop | F | Y | Rechterknop |
| Aanvalsgebied kiezen, in gevecht vertrekken | V | D-pad omhoog | Knop bovenin |
| Aanvallen | 1, 2, 3 | R2, X, Y | Knoppen onderin |
| Kaiju-profiel openen | K | D-pad links | Groeibalk |

De eerste lading is gratis. Bij 100 groei valt er een trainingsmech uit de lucht: negen klappen, en de $100 is precies genoeg voor de Turbo Press. Is een fase vol, dan laat je hem zelf opgroeien bij het station. Vanaf Adult opent de Attack Gate. Loop in een aanval naar buit, blijf stilstaan en vertrek. Schade of lopen onderbreekt je vertrek. Wat je hebt opgeraapt, houd je ook als je verliest. Na een aanval rust je Kaiju een minuut, langer als je er meer hebt, en laadt hij intussen door. **Bouwen kost dollars en Alloy, laden kost energie en elementen.** Mis je een element, dan ruil je twee of drie andere bij de omzetter.

Je begint in het dorp Harborfields. Zodra je sterkste Kaiju 640 kracht heeft, opent het stadje Willow Creek. Daarna volgen Palmshore, Ironhaven en de metropool Nova Prime, elk zodra je de Guardian van het vorige gebied hebt verslagen. Mensen vluchten, auto's botsen en gebouwen storten in. Sloop de cyaan generatoren om de beschermde gebouwen aan te vallen. De paarse Relay beschermt vijanden in de buurt.

Win je op je hoogste dreigingsniveau, dan opent het volgende, met een andere regel en meer buit. Er is geen laatste niveau. Na twee Workshop-upgrades opent het **Laboratory**. Daar maak je met dollars en materiaal alle Kaiju sterker, laden ze harder en rusten ze korter. De Night Charger maakt energie terwijl je weg bent. Het Titan Log vind je bij de Hatchery.

De vormgeving volgt [ART_DIRECTION.md](design/ART_DIRECTION.md) en [KAIJU_SCALE.md](design/KAIJU_SCALE.md). Lees die twee vóór elke wijziging aan wat de speler ziet.

[Kaiju DNA](design/Kaiju-DNA/KAIJU_DNA.md) · [Testverslag DNA](design/Kaiju-DNA/TEST-REPORT.md) · [Negen basismodellen](design/Kaiju-Base/BASE_MODELS.md) · [Aanvalswerelden](design/Attack-Worlds/ATTACK_WORLDS.md) · [Reveals](design/Reveals/REVEALS.md) · [Jimmy-test 1](design/Jimmy-Test/JIMMY-TEST.md) · [Jimmy-test 2, het laadstation](design/Jimmy-Test/JIMMY-TEST-2.md) · [De kernlus](design/Core-Loop/CORE_LOOP.md) · [Testverslag kernlus](design/Core-Loop/TEST-REPORT.md) · [Facility en modules](design/P-D04/FACILITY.md) · [Vier eilanden, testverslag P-M01 t/m P-M04](design/Feed-Your-Kaiju-Multiplayer/TEST-REPORT.md) · [Research Island in beweging](design/Research-Island/RESULT.md) · [Testverslag P-D04](design/P-D04/TEST-REPORT.md) · [Progressie en economie P-D03.1](design/P-D03.1/PROGRESSION-ECONOMY.md) · [Vorige versie](design/P-D03.1/TEST-REPORT.md)

De server gebruikt aparte DataStores voor Studio en live. Studio heeft API-toegang nodig. Een mislukte laadactie blokkeert de sessie om eerder opgeslagen voortgang te beschermen. De Rojo-build bevat geen wereldmodellen of profielen.

De [backlog](BACKLOG.md) volgt de spelcyclus van Kaiju Research Island naar Coastal City en terug.

## Lokaal ontwikkelen

Gebruik Rojo 7.8.0 voor de CLI en de Studio-plugin. Start de server vanuit deze projectmap.

```sh
rojo serve
```

Open de place **Feed Your Kaiju** (ID `87330118156307`) en klik in de Rojo-plugin op **Connect** met adres `localhost` en poort `34872`. Rojo accepteert voor dit project alleen deze place.

| Map | Locatie in Studio |
| --- | --- |
| `src/server` | `ServerScriptService.FeedYourKaijuServer` |
| `src/client` | `ReplicatedStorage.FeedYourKaijuClient` |
| `src/shared` | `ReplicatedStorage.FeedYourKaijuShared` |

In de place zelf staan ook de 3D-modellen (`ServerStorage.FacilityLowPoly`, `ServerStorage.FacilityArchipelago`, `ServerStorage.FacilityKit`, `ServerStorage.FacilityStation`, `ServerStorage.KaijuBases`, `ReplicatedStorage.FacilityArt`, `ReplicatedStorage.IslandArt`, `ReplicatedStorage.ArmyModels`, `ReplicatedStorage.WorldCast`, de vijf werelden in `Workspace.AttackWorlds` en tien mappen met Kaiju, zoals `ReplicatedStorage.VoltideForms`), de belichting en drie instellingen: `Players.CharacterAutoLoads` uit, `Workspace.StreamingTargetRadius` 384 en telefoons alleen liggend. De servergrootte staat op 4. Dat is een instelling van de place op Roblox, niet van het bestand. Zie [FACILITY.md](design/P-D04/FACILITY.md#in-de-studio-place).

Wijzig de scripts in deze projectmap. Bewerk de wereld en de assets in Roblox Studio. Controleer met **Play** of Output zowel `[Feed Your Kaiju] Server gestart` als `[Feed Your Kaiju] Client gestart` toont.

De negen basismodellen bouw je met `sh tools/kaiju-base/run.sh`. Hoe je de soort Mantyx bouwt, staat in [Mantyx](design/Kaiju-Species/MANTYX.md). In een Studio-playtest opent **]** het testpaneel voor DNA en basismodellen. Spelers krijgen dat paneel nooit.

Een lokale build van de Rojo-structuur maak je met `rojo build -o /tmp/feed-your-kaiju.rbxl`. Die bevat de hierboven beschreven mappen en scripts. De wereld en assets komen uit de Studio-place.
