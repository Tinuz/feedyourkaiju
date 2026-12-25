# Kaiju DNA

Elke Kaiju heeft een eigen genetisch profiel. De soort is met de hand ontworpen: model, bouw en animaties. Het individu komt uit een kansberekening op de server, op het moment dat het ei verschijnt. Daarna wordt er nooit meer opnieuw geloot.

Metingen en wat wel en niet is getest: [testverslag](TEST-REPORT.md). De negen basismodellen: [BASE_MODELS.md](../Kaiju-Base/BASE_MODELS.md).

![Profiel van een nieuwe speler](shots/profile-new-player.jpg)

## Wat ligt vast en wat groeit

| Deel | Inhoud | Verandert |
| --- | --- | --- |
| Genetica | soort, herkomst, element, zeldzaamheid, potentiële categorie, mutatie, acht aanlegwaarden | nooit |
| Voortgang | XP, groeifase, bereikte categorie, strain uit voeding | tijdens het spelen |
| Presentatie | model, kleuren, reveals, profielscherm | volgt uit de twee hierboven |
| Gameplay | leven, aanval, snelheid, maat, eetlust | berekend in één bestand, `StatCalculator` |

De acht aanlegwaarden zijn lengte, massa, kracht, leven, pantser, snelheid, element en groei. Ze wijken 5 tot 10% af van normaal. Daardoor verschillen ook twee Kaiju van dezelfde soort, zeldzaamheid en categorie.

## Kansen

Mutaties zonder eigen uiterlijk doen niet mee. Hun gewicht verdwijnt uit de som en de rest telt weer op tot 100%. De brief vraagt dat, en daarom is "None" 94,09% in plaats van 90%.

| Zeldzaamheid | Kans | Mutatie | Kans in de brief | Nu in het spel |
| --- | --- | --- | --- | --- |
| Common | 45% | None | 90% | 94,09% |
| Uncommon | 30% | Golden | 3% | 3,14% |
| Rare | 15% | Crystal | 2,5% | 2,61% |
| Epic | 7% | Cosmic | 0,15% | 0,16% |
| Legendary | 2,5% | Shadow, Radioactive, Magma, Frost, Prismatic | samen 4,35% | uit, geen uiterlijk |
| Mythical | 0,45% | | | |
| Titan | 0,05% | | | |

De kans op een categorie hangt af van de zeldzaamheid en is gelijk aan de tabel uit de brief. Spelers zien de actuele kansen in het Titan Log.

**Geluk** komt uit aanvallen en de Egg Incubator en verschuift alleen de zeldzaamheid. **Beloftes:** het tweede ei is minstens Uncommon en na negen eieren zonder Epic of beter is het tiende dat zeker. **Het eerste ei** heeft een eigen profiel: altijd een Common Voltide, categorie II, zonder mutatie en nooit ondergemiddeld. Geluk of pech kan het begin dus niet zwaarder maken.

## Wat de genetica in het spel doet

- **Categorie** bepaalt hoe sterk en groot hij volgroeid is: van ×1 bij I tot ×1,5 bij V. Een hogere categorie eet ook meer.
- **Kracht en maat komen met groeien.** Een hatchling met categorie V is klein en zwak. Het verschil groeit vanaf Adult en is volledig bij 3.200 XP.
- **Zeldzaamheid** verschuift de kans op categorie en legt een ondergrens onder de aanleg. Een Common kan nog steeds alles bereiken.
- **Mutatie** is alleen uiterlijk. Er is een veld voor latere effecten, dat nu niets doet.
- **Maat** blijft binnen de grenzen van `KAIJU_SCALE.md`: factor 0,82 tot 1,03 op de grootste vorm.

## Wanneer de speler iets ziet

| Fase | Wordt zichtbaar |
| --- | --- |
| Ei | zeldzaamheid, element |
| Hatchling | soort, archetype, herkomst, mutatie |
| Adult | huidige en potentiële categorie |
| Evolved | de acht aanlegwaarden |

Verander een getal in `Discovery.At` om een moment te verschuiven. Het profiel opent met **K** of de knop op het scherm. Zeldzaamheid staat er als kleur, woord en aantal sterren, dus nooit alleen als kleur.

## Bestanden

| Bestand in `src` | Taak |
| --- | --- |
| `shared/Kaiju/RarityConfig` | zeldzaamheden, gewichten, kleuren |
| `shared/Kaiju/CategoryConfig` | vijf categorieën en hun kans per zeldzaamheid |
| `shared/Kaiju/MutationRegistry` | mutaties, gewicht, uiterlijk, aan of uit |
| `shared/Kaiju/Traits` | twaalf elementen, tien herkomsten, acht aanlegwaarden |
| `shared/Kaiju/ArchetypeRegistry` | negen lichaamsbouwen, hun basismodel en maten |
| `shared/Kaiju/SpeciesRegistry` | soorten die echt bestaan |
| `shared/Kaiju/GenerationProfiles` | soorten eieren |
| `shared/Kaiju/Generator` | rekent van een seed naar genetica, zonder bijwerkingen |
| `shared/Kaiju/StatCalculator` | rekent van genetica naar spelwaarden |
| `shared/Kaiju/Discovery` | wat de speler wanneer ziet |
| `server/Kaiju/GenerationService` | de enige plek die loot |
| `server/Kaiju/Persistence` | lezen, controleren en omzetten van saves |
| `server/Kaiju/DiscoveryService` | profiel van de eigenaar en de acht events |
| `server/Kaiju/TestPanel` | testpaneel, alleen in Studio |

**Events.** `EggAcquired`, `EggHatched`, `SpeciesDiscovered`, `RarityRevealed`, `MutationRevealed`, `Matured`, `Evolved` en `CategoryIncreased`. Een ander systeem op de server luistert zo:

```luau
local DiscoveryService = require(script.Parent.Kaiju.DiscoveryService)
DiscoveryService.Events.Matured.Event:Connect(function(player, kaijuId, info) end)
```

Een event meldt iets dat al is gebeurd. Een luisteraar kan de uitkomst niet veranderen. De eigenaar krijgt dezelfde melding op zijn scherm: een mutatie en een hogere categorie verschijnen nu als bericht.

## Inhoud toevoegen

**Soort.** Eén rij in `SpeciesRegistry` en in `RampageConfig.Forms`, plus vier modellen in `ReplicatedStorage` en een bewegingsmodule zoals `client/MantyxMotion.luau`. Zolang een model ontbreekt, doet de soort niet mee en meldt de server dat. Begin bij het [basismodel](../Kaiju-Base/BASE_MODELS.md) van het archetype.

**Mutatie.** Maak een afwerking in `client/Looks.luau`, noem die in `Lineage.Finishes`, vul `VisualProfile` in en zet `Enabled` op `true`.

**Ei.** Eén rij in `GenerationProfiles`, bijvoorbeeld een Abyssal Egg:

```luau
Abyssal = {Id = "Abyssal", Origins = {Abyssal = true}, Rarities = {Rare = true, Epic = true, Legendary = 500}},
```

Verhoog daarna `Profiles.Version`. Bestaande Kaiju houden hun eigen uitkomst.

Wijzig nooit een bestaande naam. Saves bewaren die namen.

## Opslag en veiligheid

- Een save bewaart de hele uitkomst en niet alleen de seed. Een aangepaste kanstabel raakt bestaande Kaiju dus niet.
- Elke Kaiju heeft een unieke `KaijuId` en een eigenaar. Een save met een verkeerde eigenaar of dubbele id wordt geweigerd en niet overschreven.
- De client stuurt nooit genetische waarden. Hij krijgt alleen wat hij op dat moment mag zien.
- Per speler blijven hoogstens 500 Titans apart bewaard. Daarboven geeft de zwakste dubbele zonder mutatie zijn plek op. De telling in het log blijft.

**Oude saves** (versie 3) worden bij het laden omgezet naar versie 4:

| Oud gen | Zeldzaamheid | Categorie | Uiterlijk |
| --- | --- | --- | --- |
| Wild | Common | I | gelijk |
| Glowing | Uncommon | II | gelijk |
| Golden | Rare | III | Golden |
| Crystal | Epic | IV | Crystal |
| Cosmic | Legendary | V | Cosmic |

Zo'n Kaiju houdt precies zijn oude maat, kracht en eetlust.

## Testpaneel

Druk in een Studio-playtest op **]**. Het paneel genereert een Kaiju, forceert soort, zeldzaamheid, categorie, element, herkomst of mutatie, herhaalt een seed, toont het volledige DNA en simuleert 100.000 of 1.000.000 Kaiju. Onderin kies je een basismodel met Idle, Walk of Attack, in twee maten en verschillende kleuren.

Een onmogelijke combinatie krijgt een rode melding met de reden. Niets uit het paneel komt in een save of in de economie. Buiten Studio verwijdert het serverscript zichzelf voordat de verbinding bestaat.

![Kansen in het testpaneel](shots/test-panel-odds.jpg)

## Keuzes

- **Strain hoort bij voortgang, niet bij DNA.** Voeding bepaalt nog steeds of een Voltide Tide, Rift, Magma of Aurora wordt. Zo houdt de speler invloed.
- **Het Titan Log** telt strain maal zeldzaamheid: 28 vakjes in plaats van 20.
- **Tien soorten komen uit een ei.** Voltide heeft 15,6% kans, de negen andere elk 9,4%: Mantyx, Basalgor, Scarabrax, Lanthorn, Razorok, Krakshell, Eldroot, Oculon en Cyberox. Het eerste ei is altijd Voltide. Ze zijn allemaal even sterk, want welke soort uitkomt is geluk. De acht nieuwe namen zijn werknamen.
- **Het Titan Log telt geen soorten apart.** Een Magma Mantyx en een Magma Voltide van dezelfde zeldzaamheid delen een vakje.

## Beperkingen

- De prismatische presentatie voor Titan-zeldzaamheid bestaat nog niet. Zo'n Kaiju krijgt nu de reveal van Cosmic. Het veld `Prismatic` in `RarityConfig` staat klaar en doet nog niets.
- De filmische reveals starten nog op groeifase en niet op de acht nieuwe events.
