# P-D01 · Voltide voeren

## Zelf spelen

Open de Studio-place **Feed Your Kaiju** en kies **Play**. Loop naar de turquoise cirkel en druk **E** om het ei uit te broeden. Loop naar geel voor de voorraad, terug naar turquoise om te voeren en naar blauw voor de upgrade. **E** doet één actie, **F** pakt of voert een stapel. De knoppen op het scherm zijn ook aanklikbaar. Blijf tijdens een reeks bij het verblijf. Als je wegloopt maakt Voltide de huidige hap af.

De eerste speler beheert het perceel. Voortgang geldt voor de sessie en blijft bij een respawn behouden. De modellen staan in `ReplicatedStorage.VoltideForms` van de Studio-place. De Rojo-build alleen bevat geen geïmporteerde meshes.

## Metingen uit Studio

Eén speler in Play. Het uitbroeden, ophalen en voeren zijn met gesimuleerde toetsen getest. Voor herhaalde rondes liep het personage via Humanoid.MoveTo en gebruikte de testclient dezelfde serververzoeken als de knoppen. De test gaf geen voer, XP of credits cadeau. De testbesturing zit niet in de spelcode.

| Test met startwaarden | Waarneming |
| --- | --- |
| Start | Ei op de sokkel, productie op stand-by. Na E verscheen de hatchling van 6,2 studs. |
| Eerste ronde | Twee fysieke porties boven de avatar, twee worpen. Bij de eerste beet 10 XP en 5 RC, na twee 20 XP en 10 RC. Binnen 30 seconden na uitbroeden. |
| Negatieve controles | Ophalen vanaf het voerplatform leverde niets op. De aankoop met 10 RC op het blauwe platform veranderde tier en saldo niet. |
| Opslag | Bij 10 porties stond NextAt op nul. Na ophalen droeg de avatar alle 10 porties en begon de productie opnieuw. |
| Speciaal voer | Eén reeks van 10 porties bracht de stand van 440 XP en 70 RC naar 560 XP en 130 RC. Dat komt overeen met 9 gewone en 1 overcharged portie. |
| Volwassen | Na circa 2 minuten vanaf uitbroeden passeerde Voltide 200 XP tijdens een reeks. Bij 210 XP was de hoogte 15,3 studs. Na de reeks 220 XP en 110 RC. |
| Upgrade | Na circa 2 min 43 s bij 340 XP veranderde het saldo van 170 naar 20 RC. Twee lichtgevende tanks, 20 plaatsen, circa 3 seconden tussen porties. Een te vroeg verzoek onderweg naar het station werd niet verwerkt. |
| Evolved | Na circa 5 min 10 s bereikte Voltide bij de laatste hap van een stapel 800 XP en werd 29,1 studs hoog. Een nieuwe reeks eindigde op 900 XP en 300 RC. |

De beelden van [speciaal voer](design/P-D01/bigpd.png) en [de gevoerde eindvorm](design/P-D01/eatingevo.png) tonen de oorspronkelijke testwaarden.

## Bijgestelde balans

Alle waarden staan in [FeedingConfig](src/shared/FeedingConfig.luau). Het eerste experiment maakte de eerste twee mijlpalen te snel bereikbaar. De productie vertragen zou ook de eerste hap uitstellen. Daarom blijven het tempo, de porties, de draaglimiet en de kans van 5% gelijk.

| Mijlpaal | Eerste test | Nieuwe instelling | Raming vanaf uitbroeden |
| --- | ---: | ---: | --- |
| Adult | 200 XP | 400 XP | 40 porties × 5 s ≈ 3 min 20 s |
| Upgrade | 150 RC | 300 RC | 60 porties × 5 s ≈ 5 min |
| Evolved | 800 XP | 1700 XP | 600 XP bij aankoop, daarna gemiddeld 100 porties × 3 s ≈ 10 min totaal |

Dit zijn productietijden bij continu gebruik, zonder pauzes voor een volle bak, lopen of de laatste worpen. Zonder speciale porties zijn na de upgrade 110 gewone porties genoeg. De laatste vorm groeit tot circa 40,6 studs bij 3200 XP. Verder voeren blijft XP en RC opleveren. De fysieke groei stopt daar.

Na de wijziging is in een nieuwe Studio-sessie het ei uitgebroed en [een portie gegooid](design/P-D01/pdfinal.png). De eerste beet gaf 10 XP en 5 RC. In Luau zijn de fasegrenzen en alle hoogtes van 0 tot 4000 XP in stappen van 10 gecontroleerd. De hoogte steeg tot 40,567 studs en bleef daarna gelijk. De volledige speelduur met deze nieuwe instellingen is nog niet gemeten.

## Techniek en grenzen

- De server beheert eigenaar, afstand, voorraad, stapel, voertempo, groeifase en saldo. Alleen een geldige worp verbruikt een portie. Credits lopen via één functie in [Feeding.server.luau](src/server/Feeding.server.luau).
- De server geeft bij elke overgang een BindableEvent af onder het script Feeding. Hatched, Matured en Evolved geven speler, perceel en cumulatieve XP door.
- De client gebruikt de bestaande VoltideMotion-rusthouding en stuurt kop, nek, borst en kaak aan met Motor6D. De worp volgt de bewegende kop. Het doel in de bek is een schatting per lichaamslengte. Netwerkvertraging kan het zichtbare traject inkorten.
- Het model is een lokale weergave van de gerepliceerde progressie. Het verblijf heeft vaste botsingsgrenzen. Poten en staart hebben geen afzonderlijke gameplaybotsingen. De hoogte is de nominale rigmaat, geen meting van de bewegende hoorns.
- Geen menselijke gebruikerstest, mobiele apparaattest, meerpersoonstest of langdurige belastingtest. De vorige gevechtsdemo is als bronmateriaal behouden en start niet in deze lus.

## Spelgevoel en volgende test

De bewegende pers, de band en het vullen van de bak maken de productie afleesbaar. De stapel toont de hoeveelheid, maar kan bij tien porties het zicht op de kleine kaiju blokkeren. De schuine voercamera scheidt de avatar van de bek. De kop draait mee, de kaak opent en de worp verdwijnt tijdens de beet. Of de hap overtuigt en spelers zich aan Voltide hechten moet een speler beoordelen.

De afstand tussen geel en turquoise is ongeveer 12 studs, minder dan een seconde lopen op standaardsnelheid. Een volle starterbak kost 50 seconden. Wachten lijkt een groter risico dan lopen. Een reeks van tien duurt ruim acht seconden. Meet bij vijf nieuwe spelers wanneer ze voor het eerst F gebruiken, hoe lang ze stilstaan en of ze uit zichzelf teruglopen tijdens een reeks.

De volwassen vorm verandert het silhouet en de tweede machine is goed herkenbaar. De gele, oplichtende portie levert driemaal zoveel op. Vraag spelers zonder uitleg wat ze zagen veranderen en of ze de speciale portie herkenden. Laat ze na tien minuten zelf beslissen of ze doorgaan. Na de laatste vorm blijft groei als doel over en missen credits een tweede besteding. Test eerst of grotere afmetingen op zichzelf voldoende motiveren voordat er meer systemen bijkomen.
