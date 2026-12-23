# Feed Your Kaiju! · Research Island in beweging

## Opdracht voor de AI-coder

Bouw de bestaande speelbare thuisbasis in Roblox Studio uit tot een levende vulkanische archipel. Implementeer de omgeving en de bewegingen, speel de volledige loop en lever bewijs. Gebruik het bijgeleverde conceptbeeld voor compositie en licht. Behoud de afmetingen, herkenbare gebouwen, functieaanduidingen, bediening en routes in de actuele place.

![Compositiereferentie vanaf de zeezijde](Research-Island-Concept.png)

Lees eerst ART_DIRECTION.md, KAIJU_SCALE.md en de instructies in de projectmap. Deze opdracht wijzigt de horizonregel van hoofdstuk 08. Losse eilanden en een verre metropool mogen zichtbaar zijn. Behoud het gevoel dat de faciliteit midden op de oceaan ligt. De archipel en de stad zijn in deze versie decor. Behoud de bestaande gebiedskeuze en toegangseisen.

## 1. Begin in de juiste versie

- Vergelijk de geopende Studio-place met de referentie. Zoek de gele hangar, het centrale verblijf, de processor links, de hatchery en kade rechts, de boog, de waterval en het bootje bij de voorste steiger. Neem eerst een overzichtsbeeld en een opname vanaf de normale spelcamera op.
- Op de geraadpleegde main-branch gebruikt Feeding.server.luau een bestaand ResearchPlot of valt terug op Facility.build(). Die terugval bouwt een eenvoudig ponton. Behoud het rijkere eiland uit de place. Controleer welk bestand of model de actuele geometrie levert. Laat de fallback het eiland nooit overschrijven. Ontbreekt het eiland lokaal, maak de nieuwe onderdelen los testbaar met ankerpunten en meld welke integratie nog openstaat.
- Leg ankers vast voor hangar, strand, steiger, waterlijn, waterval en rotsboog. Positioneer alle nieuwe onderdelen relatief aan die ankers. Bewaar handgemaakte Studio-assets volgens de bestaande projectwerkwijze. Zorg dat synchroniseren of twee keer starten geen dubbele wereld oplevert.

## 2. Ontwerp vanuit drie standpunten

**Vanaf zee, met de steiger onder in beeld.** Plaats de vulkaankrater rond 35% van de beeldbreedte, de hangar rond 50% en de stad rond 82%. Dit zijn compositierichtlijnen voor het brede overzicht. Houd de krater vrij van de HUD en de knop voor de aanvalsgebieden. Controleer ook een smaller scherm. Laat diepe blauwe zee tussen de eilandgroepen zichtbaar.

**Op ooghoogte tijdens het spelen.** De speler ziet het ei en de vrije route ernaartoe. Boven de linker klif steekt de krater uit. Op weg naar de processor ziet de speler water en een varend schip. Vanuit het verblijf zijn een bewegende palm, de werkende installatie en een deel van de waterval zichtbaar. Verplaats decor als de hangar alle beweging afschermt.

**Vanaf de rechterkade.** De rotsboog omlijst open zee. Kies één echt standpunt waar de hoogste spits van de metropool door of net boven de opening zichtbaar wordt. Leg dat beeld vast. De stad is een voorproef van een latere aanval. Herhaal de markante torenvorm uit de metropool zodra die beschikbaar is. Laat de speler erheen kijken zonder een verplicht camerashot.

## 3. Bouw diepte en een herkenbaar silhouet

| Laag | Uitwerking |
|---|---|
| Voorgrond | Maak het ondiepe rif rond de steiger zichtbaar met gebroken zandplaten, koralen, afzonderlijke rotsen en één school kleine vissen. Laat buiten het rif de bodem uit beeld verdwijnen. |
| Thuisbasis | Behoud het centrale grasveld en alle looplijnen. Groepeer varens, hangplanten, palmen en bloemen bij de voet van de kliffen. Laat bij de kade sporen van onderzoek zien met een kleine laadplek en een aanleglijn. |
| Vulkaan | Laat het bestaande linker basalt omhooglopen in een asymmetrische berg met twee ongelijke kraterranden. Maak de opening van beneden leesbaar met een lagere lip aan de zichtzijde. Laat één smalle lavastroom via een rotsgeul naar de buitenkust lopen, veilig weg van de processor. Laat de groene voet overgaan in kale donkere rots. Houd de rechter waterval koel en helder. |
| Archipel | Bouw drie losse groepen met verschillende profielen. Links ligt een laag rotseiland met rood-witte vuurtoren, iets verder een begroeid tweelingeiland en rechts een groep smalle zeepilaren. Voeg achter de speler een rustige baai met een verre rotskam toe. Houd de vaarroutes en minstens een derde van de horizon open. |
| Verre stad | Geef de stad een smalle eigen kuststrook met 3 groepen torens en 1 herkenbare spits. Begin met een skyline van 10–16% van de overzichtsbreedte. Verlaag contrast en verzadiging richting de horizon. Gebruik eenvoudige volumes die ook bij een zijwaartse beweging overtuigen. Vermijd zichtbare kaartranden, zwevende torens en een stadswand rondom het eiland. |

Gebruik dezelfde gefacetteerde low-poly stijl als de basis. Gebruik voor diep water #105896, lagune #18BBC4, schuim #D9FAF1, basalt #374760, zonzijde #71859B, schaduwgroen #166452, blad #65AC3F en afstandswaas #B1D9E5. Nieuwe lava-accenten zijn #B74128 en #FFB04D. Beperk de helderste kleur tot de kern van de stroom. Houd de kleuren en vormen van voedsel, upgrades en alarmsignalen herkenbaar.

## 4. Geef de speler iets te zien tijdens iedere wachttijd

Bouw de beweging in onderstaande volgorde. Onderstaande tijden zijn instelbare startwaarden. Varieer startmoment, richting en duur binnen een gedeelde windrichting. Verdeel de beweging over het beeld. Eén opvallende gebeurtenis tegelijk is genoeg.

| Ritme | Wat de speler ziet en hoort |
|---|---|
| Continu | Laat de zee rustig bewegen. Kleine golven bereiken het zand in losse bogen, breken tegen de rotsboog en trekken terug. De boot aan de steiger deint rond zijn aanlegpunt. Behoud de bestaande instap- en botsingspunten. |
| Continu | Laat het water langs twee terrassen omlaag stromen. Zorg voor opspattend schuim op elk raakpunt, een kring in de lagune en plaatselijk watergeruis. Beweeg de lavagloed traag bergafwaarts en laat een dunne rookpluim met de wind meedrijven. |
| 3–8 seconden | Een windvlaag beweegt groepjes palmbladeren na elkaar. De stammen blijven verankerd. De antenne zoekt langzaam een andere richting en houdt even stil. Wissel het ritme per object af. |
| 10–25 seconden | Laat een onderzoeker op de kade een kist scannen en een tweede bij het verblijf met een tablet werken. Een drone stijgt op, inspecteert en keert terug naar een laadpunt. Houd de voerroute vrij. |
| 25–55 seconden | Een kleine onderzoeksboot komt achter het vuurtoreneiland vandaan, volgt een bocht langs het rif en verdwijnt achter rotsen. Het kielzog vervaagt achter de boot. Een groepje zeevogels scheert beurtelings langs de kust. |
| 90–180 seconden | De krater gloeit kort feller, een rookwolk stijgt op en vogels vliegen op. Laat een zachte lage dreun volgen. Sla dit moment over tijdens uitbroeden, voeren, evolutie en vertrek. Behoud controle en vermijd alarmsignalen en cameratrilling. |

Gebruik lokale geluidsbronnen met geleidelijke afstandsdemping. Laat bij de steiger de branding en bij de klif de waterval overheersen. Geef de beet, bediening en belangrijke meldingen voorrang. Gebruik uitsluitend beschikbare en toegestane audio. Meld ontbrekende geluidsbronnen.

## 5. Laat de omgeving reageren op de speler

- **Uitbroeden.** Laat de onderzoeker opkijken wanneer het ei echt uitkomt. Houd het ei centraal en de eerste interactie direct beschikbaar.
- **Produceren.** Koppel band, pers en korte stoomstoot aan de werkelijke productiecyclus. Bij lege invoer of volle opslag komt de productielijn tot rust. Verplaats geen echte porties via een decoratief script.
- **Voeren.** Laat Voltide de speler met voedsel volgen met zijn blik. Gebruik de bestaande regeling van houding en bek. Wanneer Voltide vrij is, kan hij kort naar de waterkant of een passerende drone kijken. Onderbreek dit onmiddellijk bij een echte voeractie.
- **Vertrek en terugkeer.** Laat een uitvarende boot of drone de blik richting de verre stad leiden. Sla dit over als de aanval direct begint. Na terugkeer hervat het eiland rustig, zonder alle gebeurtenissen opnieuw tegelijk af te spelen.

## 6. Integreer zonder de spelregels te veranderen

Controleer in de actuele versie welke signalen beschikbaar zijn. In het bekeken prototype zijn Stage, Mood, Goal, Busy, NextAt en Stored gekoppeld aan ResearchPlot en staat Deployed op de speler. Gebruik de bestaande signalen alleen voor zover hun actuele betekenis klopt. Stem gedrag af met FeedingMotion en FeedingCamera. Laat de bestaande besturing de rig en camera beheren.

- Scheid statisch landschap, cosmetische beweging en echte gameplay. Gebruik één lokale beheerder voor omgevingsanimaties, met gedeelde tijd, instelbare intervallen en opruiming bij wisseling van gebied. Vermijd netwerkupdates per frame en losse permanente loops per palm of vis.
- Gebruik vaste routes voor decoratieve onderzoekers, boten en vogels. Schakel botsingen, aanrakingen en raycastdetectie uit voor puur cosmetische onderdelen. Houd de echte grond, watergrenzen en bestaande interacties intact.
- Geef detail dichtbij prioriteit. Verminder op afstand eerst aantallen vissen, vogels, nevel en bladbeweging. Behoud op lage kwaliteit de krater, stromende waterval, kustbeweging en het silhouet van de stad. Controleer streaming vanaf het echte spawnpunt.
- Pauzeer lokale eilandanimaties en geluiden tijdens een aanval. Herstel ze na terugkeer, respawn en opnieuw laden. Verander de wereldbelichting van de aanvalsgebieden niet.
- Meet in een vergelijkbare scène voor en na de wijziging de frametijd en het geheugengebruik. Streef op het gekozen mobiele testtoestel naar ten minste 30 fps. Noteer toestel en instellingen. Maak onderscheid tussen een test in Studio en op een fysiek toestel.

## 7. Oplevering

1. Geef een overzicht met dezelfde camerahoek als het oorspronkelijke screenshot, plus beelden vanaf spawn, processor en rechterkade. Toon de normale HUD en controleer de compositie met ei, Adult en maximaal gegroeide Voltide.
2. Maak een ononderbroken opname van 20 seconden vanaf de normale stilstaande spelcamera bij het verblijf. Binnen 3 seconden zijn minstens twee afzonderlijke bewegingen zichtbaar. Binnen 20 seconden gebeurt er iets herkenbaars op de basis. Gebruik geen camerabeweging om stilstaand decor levend te laten lijken.
3. Draai op de steiger 360 graden. Controleer op zichtbare decorgrenzen, herhaalde eilandkopieën, verdwijnende vulkaan, bootroutes over land en zwevende elementen. Controleer ook op de kleinste ondersteunde schermmaat.
4. Test grondstof verzamelen, produceren, voeren, aanvallen en terugkeren. Herhaal vertrek en terugkeer drie keer. Controleer op dubbele geluiden, drones, effecten, verbindingen of toenemend geheugengebruik. Test een volle en een lege machine.
5. Lever gewijzigde bestanden, gebruikte Studio-modellen, meetresultaten en open punten op. Markeer elke ontbrekende proef als niet uitgevoerd. Verander geen XP, kosten, drops, ontgrendelingen, Kaiju-afmetingen of camera-afstand om een compositieprobleem op te lossen.
