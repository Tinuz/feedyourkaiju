# Feed Your Kaiju! · P-M01 t/m P-M04
## Opdracht voor de AI-coder

Implementeer in de bestaande Roblox-game één server met vier persoonlijke research islands rond een open lagune. Vier spelers moeten tegelijk hun eigen Voltide kunnen grootbrengen, elkaars Kaiju kunnen zien en onafhankelijk een solo-aanval kunnen spelen. Werk in de actuele Studio-place en bijbehorende Luau/Rojo-bronnen. Lever werkende wijzigingen en een kort testrapport. Begin met de bestaande spelcyclus en behoud de huidige bediening, balans, groeicurve, upgrades en opgeslagen voortgang.

**Belangrijkste speeltest** — A en B vallen tegelijkertijd dezelfde stad aan. A keert terug met buit terwijl B doorspeelt. C voert zijn Kaiju en D koopt een upgrade. Geen van de vier spelers merkt een onderbreking of ontvangt een wijziging die voor een ander bedoeld is.

**Buiten deze opdracht** — Geen co-op, teams, PvP, world events, eilandbezoeken als spelmechaniek, bestuurbare boten, handel, likes, gezamenlijke hub, nieuwe Kaiju, nieuwe gebieden of nieuwe cinematics. Behoud bestaande decoratie en beweging. Voeg geen systemen of menu’s voor later toe.

## 1. Gebruik deze drie referenties

![Overzicht van de vier eilanden en de gedeelde horizon](refs/01-Archipel.png)

**01 · Archipel.** Neem de compositie over. Eén oceaan, één verre vulkaan links, één verre skyline rechts. Houd water zichtbaar tussen de eilanden. De afgebeelde boot is decor. Het silhouet van een Kaiju moet vanaf de kade van een buureiland herkenbaar zijn.

![Vier spelersplekken van boven met steigers naar het midden](refs/02-Bovenaanzicht.png)

**02 · Bovenaanzicht.** Gebruik dit beeld voor de ligging. De bovenkant is noord. Vier gelijkwaardige eilanden met een open midden. De steigers wijzen diagonaal naar de lagune. Houd voor iedere speler dezelfde bruikbare oppervlakte, afstanden tussen stations en uitbreidingsruimte beschikbaar. Varieer uitsluitend het kustdecor met beschikbare onderdelen.

| Plek | Ligging | Herkenningspunt | Steiger wijst naar |
|---|---|---|---|
| A | Noordwest | Basaltpieken | Zuidoost |
| B | Noordoost | Zandbaai | Zuidwest |
| C | Zuidwest | Waterval | Noordoost |
| D | Zuidoost | Rotsboog | Noordwest |

![Detail van één bestaande basis met het centrale verblijf en de productiezone](refs/03-Faciliteit.png)

**03 · Faciliteit.** Gebruik de stijl, herkenbaarheid van de stations en vrije ruimte rond het verblijf. De bestaande werkende basis en haar interactiepunten zijn leidend. De verre achtergrond van dit beeld hoort eenmaal in de wereld. De dieren in de andere beelden tonen visuele variatie. Gebruik uitsluitend de bestaande Voltide-vormen en de echte profielgegevens. Elke speler kan elke plek krijgen.

## 2. Controleer de huidige bouw voordat je gaat dupliceren

- Lees de lokale projectinstructies, ART_DIRECTION.md en KAIJU_SCALE.md waar aanwezig. Controleer de actieve Studio-place, de synchronisatie met Rojo en de geïmporteerde modellen. Maak een herstelbare kopie van het werkende eiland. Bewaar bestaande handmatige wijzigingen.
- Zoek alle verwijzingen naar ResearchPlot, vaste wereldposities, globale spelersstatus, cameradoelen en globale aanvalsstatus. Controleer ook de modules voor velden, productie, beweging, loot, verdediging en vernietiging.
- In de bekeken main-branch gebruikt Feeding.server.luau één plot en één current. Facility.build() kan een eenvoudig ponton maken als de echte basis ontbreekt. Gebruik de volledige basis als sjabloon. Voorkom vier kopieën van water, horizon, achtergrond, scripts en globale events. Ontbreken de Studio-assets, werk dan met tijdelijke testankers en rapporteer exact welke visuele integratie nog openstaat.
- Meet de maximale bestaande basis inclusief uitgebreid verblijf en steiger. Plaats vier ankers rond het midden van de lagune. Gebruik lokale transforms voor stations, spawns, plants, drops, richtingen, voerworpen, camera en Kaiju. Controleer ook gedraaide eilanden. Vergroot de afstand tussen eilanden als er overlap is. Behoud de fysieke Kaiju-schaal.

## 3. Realiseer alleen deze vier onderdelen

### P-M01 · Automatisch een eigen eiland

1. Configureer vier plekken en een servercapaciteit van vier. Controleer de daadwerkelijke place-instelling. Meld wanneer die alleen handmatig kan worden ingesteld. Publiceer de game niet.
2. Reserveer bij binnenkomst op de server één vrije plek vóór het asynchrone laden van het profiel. Voorkom dubbele toewijzing bij gelijktijdige joins. Een vijfde testclient kan geen plek overnemen.
3. Koppel de sessie aan de speler, de plek en een unieke bezetting van die plek. Herstel het bestaande profiel en activeer daarna interacties. Bij laadfouten nooit lege data over voortgang schrijven. Geef een mislukte of afgebroken reservering veilig vrij.
4. Spawn bij het eigen ei of verblijf. Respawn op dezelfde plek met dezelfde sessie. Wisselen van server of plek mag niets veranderen aan de opgeslagen progressie. Sla geen permanent eilandnummer op.
5. Onbezette plekken tonen de natuurlijke kust zonder vorige eigenaar, actieve machines of Kaiju. Tijdens een aanval blijft het eiland gereserveerd. Bij vertrek rond je de eigen actieve aanval af volgens de bestaande regels, leg je de eindstatus vast en ruim je alleen de betreffende runtime op. Bescherm de volgende eigenaar tegen oude callbacks en vertraagde save-acties.

### P-M02 · Onafhankelijke productie, groei en opslag

- Maak alle veranderlijke toestand persoonlijk. Dat geldt voor het veld, planten, gedragen grondstoffen, machine-invoer, productietimers, voedsel, stapels, voerseries, XP, RC, materialen en upgrades. Behoud de huidige regels voor productie tijdens een aanval.
- Gebruik het bestaande Profile-systeem en zijn profielvergrendeling, autosave en afsluitprocedure. Behoud de bestaande sleutels en het gegevensformaat. Verwerk bij serverafsluiting alle sessies en lopende laadacties. Test met geïsoleerde Studio-data.
- Laat de server voor iedere actie de eigenaar, actieve sessie, afstand, status, voorraad en kosten controleren. Bepaal de toegestane basis vanuit de afzender. Controleer of een meegegeven object daar werkelijk bij hoort. Een speler die een ander eiland bereikt kan er niets verzamelen, activeren of uitgeven.
- De eigen HUD, prompts, voortgang, geluiden voor beloningen en camera volgen alleen de lokale speler. Zorg dat E/F, knoppen op het scherm en de bestaande upgrade- en aanvalsbediening blijven werken.

### P-M03 · Kaiju van andere spelers zien

- Toon bij elke bezette basis de juiste vorm en grootte, herkenbare idle-beweging en bestaande eet- en groeireactie. Toon een terugkerende of later aangesloten speler direct de actuele toestand. Synchroniseer de openbare toestand per eiland. Houd saldo, inventaris en privéberichten buiten de publieke presentatie.
- Splits in de client de weergave per eiland van de eenmalige eigen invoer, HUD en camera. Controleer in FeedingMotion de huidige test op LocalPlayer.Deployed. Bepaal voor elk zichtbaar dier of de eigenaar van dat dier op aanval is. Bij vertrek verdwijnt alleen diens Kaiju uit het verblijf. Bij terugkeer verschijnt hij één keer terug.
- Start bij groei van een buur geen lokale reveal, beloningsmelding of camerawissel. Behoud de bestaande Kaiju-animaties. Ruim modellen, effecten, verbindingen en renderupdates per bezetting op. Gebruik eenvoudiger animaties voor verre buren indien nodig.

### P-M04 · Gelijktijdige solo-aanvallen

- Vervang in Rampage.server.luau de globale round en lastStart door onafhankelijke sessies en wachttijden per speler. Behoud één actieve aanval per speler en een unieke ronde-ID. Verifieer afzender en ronde bij iedere actie. Laat oude berichten na terugkeer geen nieuwe ronde beïnvloeden.
- Hergebruik de bestaande solo-simulatie. Houd gebouwen, schade, vijanden, doelen, timers, drops, buit en extractie strikt per ronde. Gebruik de bestaande lokale presentatie indien mogelijk. Spelers mogen tegelijk hetzelfde gebied kiezen en verschillende verwoestingen zien. Geen globale wachtrij, serverwissel of gedeelde gevechtsarena.
- Laat alleen de deelnemer de eigen aanvalscamera, invoer en gevechtsberichten krijgen. De overige spelers blijven op hun eiland spelen. Behoud de bestaande toegangsvoorwaarden, beloningen en nederlaagregels.
- Reken elke ronde maximaal één keer af, ook bij gelijktijdige extractie, disconnect en profielafsluiting. Behoud de bestaande ticketcontrole in RaidLoot en koppel endRaid aan de juiste sessie. Buit blijft bestemd voor faciliteitsupgrades. Herstel de eigen bediening, camera en positie na terugkeer.

## 4. Bewijs dat de vier spelers onafhankelijk zijn

Gebruik in Studio één server met vier afzonderlijke clients en geïsoleerde testprofielen. Gebruik voor de aanvalstest profielen die dezelfde zone al mogen aanvallen. Wijzig hiervoor geen productievoorwaarden.

| Test | Vereist resultaat |
|---|---|
| Vier gelijktijdige joins | Vier verschillende eigenaars en spawns. Iedere HUD hoort bij de juiste speler. |
| Gelijktijdig voeren | Twee spelers voeren tegelijk. Eén groeit door naar Adult. De anderen zien dit, alleen de eigenaar krijgt de persoonlijke feedback. |
| Verkeerde eigenaar | Probeer op een vreemde basis te oogsten, op te halen, te voeren, te upgraden en een aanval te starten namens de eigenaar. Geen vreemde voorraad of voortgang verandert. |
| Gemengde sessie | Voer de belangrijkste speeltest bovenaan uit. Vernietig bij A een gebouw dat bij B intact blijft. Controleer saldo en buit vóór en na extractie. |
| Vier aanvallen | Alle vier kunnen gelijktijdig starten. Eén verliest, één vertrekt en twee spelen door. Geen dubbele loot of beëindiging van een andere ronde. |
| Hergebruik | Laat iemand vertrekken tijdens laden, produceren en aanvallen in aparte runs. Laat een ander dezelfde plek krijgen. Geen oude acties, dieren, profielen of items blijven achter. |
| Opslag | Respawn, verlaat en heropen met hetzelfde testprofiel op een andere plek. Verifieer de bestaande bewaarde waarden. Test ook een mislukte laadactie en afsluiten met vier spelers. |
| Beeld en stabiliteit | Controleer een lege en volle archipel, vier grote Voltides, de normale camera, een klein scherm en drie vertrek-terugkeercycli. Geen verdubbelde modellen, effecten of verbindingen. |

Lever een kort overzicht van gewijzigde bestanden en Studio-objecten, een werkelijk bovenaanzicht, een beeld vanaf de kade met een buur in zicht en bewijs van de gemengde sessie. Noteer per test geslaagd, mislukt of niet uitgevoerd. Markeer ontbrekende toegang of assets expliciet. Stop na P-M04.
