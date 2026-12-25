# Feed Your Kaiju

Je begint op een low-poly eiland met één ei en een onderzoekspost, in een vulkanische archipel met een verre stad. Broed het uit en voer het in zijn nest. Loop over planten om ze te verzamelen, laad ze in de processor, haal de voeding op en voer hem. Pijlen wijzen de eerste ronde. De basis bouwt zichzelf uit met wat je bereikt en koopt.

Een volgroeide Kaiju is het begin en niet het einde. Hij wordt een **Titan**, bewaakt je eiland en blijft inzetbaar in aanvallen. Jij krijgt een nieuw ei. Wat je voert bepaalt zijn strain, hoe ver je komt in aanvallen bepaalt hoe zeldzaam het volgende ei is. Vier strains maal zeven zeldzaamheden vullen het Titan Log. Zie [de kernlus](design/Core-Loop/CORE_LOOP.md).

Er zijn **tien soorten Kaiju**. De eerste is altijd Voltide, daarna beslist het ei. Elk ei heeft een eigen **DNA**: zeldzaamheid, categorie, mutatie en aanleg liggen vast zodra het verschijnt. Het Kaiju-profiel laat daar per groeifase meer van zien. Zie [Kaiju DNA](design/Kaiju-DNA/KAIJU_DNA.md).

Eén server telt **vier eilanden rond één lagune**, voor vier spelers. Iedereen heeft een eigen eiland, Kaiju, voorraad en aanval en ziet de Voltides van de buren. Wie binnenkomt, krijgt de eerste vrije plek. De plek wordt niet opgeslagen, de voortgang wel.

| Handeling | Toetsenbord | Controller | Telefoon |
| --- | --- | --- | --- |
| Stapel laden, pakken, voeren of kopen | E | X | Linkerknop |
| Eén stuk, of de tweede aankoop | F | Y | Rechterknop |
| Aanvalsgebied kiezen, in gevecht vertrekken | V | D-pad omhoog | Knop bovenin |
| Aanvallen | 1, 2, 3 | R2, X, Y | Knoppen onderin |
| Kaiju-profiel openen | K | D-pad links | Groeibalk |

Je eerste Voltide voer je meteen in zijn nest. Turbo Press en Bulk Storage betaal je bij de processor met Research Credits uit het voeren. Vanaf Adult (480 XP) opent de noordpoort en verschijnen Loot Intake en Workshop. Loop in een aanval naar buit, blijf stilstaan en vertrek. Schade of lopen onderbreekt je vertrek. Bij verlies blijft de verzamelde basisbuit behouden. In de Workshop koop je met die buit betere veld- en processortrappen. Gevechtsbuit gaat nooit de processor in.

Je begint in het dorp Harborfields. Zodra je sterkste Kaiju 715 kracht heeft, opent het stadje Willow Creek. Daarna volgen Palmshore, Ironhaven en de metropool Nova Prime, elk zodra je de Guardian van het vorige gebied hebt verslagen. Mensen vluchten, auto's botsen en gebouwen storten in. Sloop de cyaan generatoren om de beschermde gebouwen aan te vallen. De paarse Relay beschermt vijanden in de buurt.

Win je op je hoogste dreigingsniveau, dan opent het volgende, met een andere regel en meer buit. Er is geen laatste niveau. Na twee Workshop-upgrades, of met de eerste Research Module, opent het **Research Laboratory**. Daar maak je met credits en gevechtsbuit alle Kaiju sterker. Vanaf veld II en pers II kies je bij het veld welke planten er groeien. De Night Kitchen zet maaltijden klaar terwijl je weg bent. Het Titan Log vind je bij de Hatchery.

De vormgeving volgt [ART_DIRECTION.md](design/ART_DIRECTION.md) en [KAIJU_SCALE.md](design/KAIJU_SCALE.md). Lees die twee vóór elke wijziging aan wat de speler ziet.

[Kaiju DNA](design/Kaiju-DNA/KAIJU_DNA.md) · [Testverslag DNA](design/Kaiju-DNA/TEST-REPORT.md) · [Negen basismodellen](design/Kaiju-Base/BASE_MODELS.md) · [Aanvalswerelden](design/Attack-Worlds/ATTACK_WORLDS.md) · [Reveals](design/Reveals/REVEALS.md) · [Jimmy-test, eerste drie minuten](design/Jimmy-Test/JIMMY-TEST.md) · [De kernlus](design/Core-Loop/CORE_LOOP.md) · [Testverslag kernlus](design/Core-Loop/TEST-REPORT.md) · [Facility en modules](design/P-D04/FACILITY.md) · [Vier eilanden, testverslag P-M01 t/m P-M04](design/Feed-Your-Kaiju-Multiplayer/TEST-REPORT.md) · [Research Island in beweging](design/Research-Island/RESULT.md) · [Testverslag P-D04](design/P-D04/TEST-REPORT.md) · [Progressie en economie P-D03.1](design/P-D03.1/PROGRESSION-ECONOMY.md) · [Vorige versie](design/P-D03.1/TEST-REPORT.md)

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

In de place zelf staan ook de 3D-modellen (`ServerStorage.FacilityLowPoly`, `ServerStorage.FacilityArchipelago`, `ServerStorage.FacilityKit`, `ServerStorage.KaijuBases`, `ReplicatedStorage.FacilityArt`, `ReplicatedStorage.IslandArt`, `ReplicatedStorage.ArmyModels`, `ReplicatedStorage.WorldCast`, de vijf werelden in `Workspace.AttackWorlds` en tien mappen met Kaiju, zoals `ReplicatedStorage.VoltideForms`), de belichting en drie instellingen: `Players.CharacterAutoLoads` uit, `Workspace.StreamingTargetRadius` 384 en telefoons alleen liggend. De servergrootte staat op 4. Dat is een instelling van de place op Roblox, niet van het bestand. Zie [FACILITY.md](design/P-D04/FACILITY.md#in-de-studio-place).

Wijzig de scripts in deze projectmap. Bewerk de wereld en de assets in Roblox Studio. Controleer met **Play** of Output zowel `[Feed Your Kaiju] Server gestart` als `[Feed Your Kaiju] Client gestart` toont.

De negen basismodellen bouw je met `sh tools/kaiju-base/run.sh`. Hoe je de soort Mantyx bouwt, staat in [Mantyx](design/Kaiju-Species/MANTYX.md). In een Studio-playtest opent **]** het testpaneel voor DNA en basismodellen. Spelers krijgen dat paneel nooit.

Een lokale build van de Rojo-structuur maak je met `rojo build -o /tmp/feed-your-kaiju.rbxl`. Die bevat de hierboven beschreven mappen en scripts. De wereld en assets komen uit de Studio-place.
