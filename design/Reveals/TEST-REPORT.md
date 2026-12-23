# Testverslag · Vier onthullingen

23 december 2026, Studio, stand vóór het DNA-systeem. Ontwerp: [REVEALS.md](REVEALS.md). Testhulp: [_RevealQA.client.luau](tests/_RevealQA.client.luau).

**Uitslag:** de vier filmmomenten werken in het echte spel, met alle elementen en zeldzaamheden. Of ze de bedoelde emotie geven, weten we pas na een test met spelers. Het geluid is niet op het gehoor beoordeeld.

## Beelden

| Moment | Beeld |
| --- | --- |
| Discovery | [tekens](shots/ei-tekens.jpg), [held](shots/ei-held.jpg), [Crystal](shots/ei-crystal.jpg) (daarna zijn de lichtbundels verzacht) |
| Birth | [Cosmic](shots/geboorte-cosmic.jpg), [Crystal](shots/geboorte-crystal.jpg) |
| Awakening | [begin](shots/adult-begin.jpg), [held](shots/adult-held.jpg), [klap bij Cosmic](shots/adult-cosmic-klap.jpg) |
| Ascension | [Tide klap](shots/evolved-tide-klap.jpg), [Tide held](shots/evolved-tide-held.jpg), [Rift](shots/evolved-rift-verandering.jpg), [Magma Golden](shots/evolved-magma-golden-held.jpg), [Aurora Cosmic](shots/evolved-aurora-cosmic-sterrenbeeld.jpg) |
| Telefoon | [kaart](shots/kaart-telefoon.jpg), [Titan Log](shots/titan-log-telefoon.jpg) |

## Wat is getest

| Proef | Uitkomst |
| --- | --- |
| Elke camerapositie, 20 evoluties, 5 Adults, 11 eieren en geboortes | Geen fouten, kop overal in beeld waar dat hoort |
| Grootste en kleinste maat van Adult en Evolved | Kop in beeld. Bij de grootste Adult eerst niet, camera aangepast en opnieuw gemeten |
| Echte weg via de server: voeren tot Adult, tot Evolved, Titan, nieuw ei, uitkomen | Film start binnen 0,7 s, groei loopt door, één Titan en één ei, save klopt |
| Overslaan op zes momenten, met toets en muis | Licht, camera, schermen, lampen, besturing en eigen avatar terug. Daarna stukgegaan bij het DNA-systeem, hersteld op 23 december en opnieuw getest met tik en X |
| Doodgaan of opnieuw laden tijdens een film | Schoon einde, camera normaal |
| Aanval starten tijdens een film | Eerst bleef de camera vastzitten. Hersteld en opnieuw getest |
| Full, Short, Off, Softer light | Werkt en blijft bewaard |
| Minder beweging | Alle evoluties en Adult zonder fouten |
| Klein beginnerseiland | Compositie blijft staan |
| Telefoon (gesimuleerde Galaxy A06) | Kleinste tekst 14 px, Skip 112 × 48. Eerst te klein, hersteld |
| Vier spelers tegelijk | 33 controles geslaagd, buren merken niets |
| Bestaande controles facility en kernlus | 27 van 27 geslaagd |

## Snelheid

Op deze pc: gemiddeld 16,7 ms per beeld, 1% traagste 18,9 ms, uitschieter 33 ms. Zwaarste film (Aurora Cosmic) 566 onderdelen, op telefoonstand hooguit 332. Een echte telefoon is niet gemeten.

## Afwijkingen

- De opdracht noemt de Modern Studded Brick-stijl. Die is eerder geschrapt, dus de films volgen Cinematic Stylized Low-Poly uit ART_DIRECTION.md.
- De films duren langer dan de tijden in hoofdstuk 13 van ART_DIRECTION.md. De opdracht vroeg 2 tot 15 s per moment.
- Geen video-opname: de C-schijf is bijna vol. Beoordeeld met stilgezette beelden.
