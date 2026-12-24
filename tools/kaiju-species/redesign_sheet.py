# The review sheet of the eight redesigns: python3 tools/kaiju-species/redesign_sheet.py
# Writes design/Kaiju-Redesign/HERONTWERP.md with the sizes that redesign_build.py measured. Run it after a model changed.
# The words live here, so change them here. It stops when somebody has filled in a score in the sheet.
import json, os, re, sys
os.chdir(os.path.join(os.path.dirname(os.path.abspath(__file__)), "../.."))
OUT = "design/Kaiju-Redesign/HERONTWERP.md"
if os.path.exists(OUT):
    old = open(OUT, encoding="utf-8").read()
    row = [l for l in old.split("\n") if re.match(r"\| \[\w+\]\(#", l)]
    if any(l.split("|")[4].strip() for l in row):
        sys.exit("STOP: there are scores in " + OUT + ". Copy them first, or they are lost.")
INFO = [
 ("Mammalian", 6, "Een levende vulkaan: basaltzuilen groeien uit zijn rug.", "Beerachtige pup met ronde oren", "Zwaar op de vuisten, met ramshoorns", "Schouders boven de kop, rokende zuilen, dubbele hoorns", [
  ("Veel bredere schouders", "De schouders zijn het breedste punt. De kop zit er laag tussen."),
  ("Zwaardere boven- en onderarmen", "Aparte spierbundels. De onderarm zit in een manchet van basalt en is dikker dan de bovenarm."),
  ("Meer geïntegreerd pantser", "Steenplaten volgen schouder, onderarm en rug, met gloed in de naden."),
  ("Minder menselijk gezicht", "Lange snuit met slagtanden en kleine, diepe ogen onder een zware wenkbrauw."),
  ("Donkerdere vacht", "Donkerbruin en zwart. De lichte manen zijn weg."),
  ("Krachtigere, gebogen hoorns", "Ramshoorns die uit één steenplaat op de schedel draaien. Evolved heeft er vier.")]),
 ("Insectoid", 5, "Geweikaken die van opzij dichtslaan.", "Vuurvliegje met zes stompe pootjes", "Stormram met zeisen en een buik vol zuur", "Koningin die steigert met open dekschilden", [
  ("Dikkere, gelede poten", "Dij, knie, scheen, pols en klauw zijn elk te zien. De poten zijn ruim dikker dan bij het oude model."),
  ("Zwaar gelaagd exoskelet", "Hoepels van schild die over elkaar schuiven, met licht onder de randen."),
  ("Grotere thorax en achterlijf", "Het achterlijf is nu het grootste deel van het lichaam, met zuurblazen opzij."),
  ("Herkenbare kaken", "Twee getande geweikaken op eigen gewrichten, met kleine monddelen erachter."),
  ("Minder humanoïde gezicht", "Een wig met schild. De ogen zijn groepjes facetten zonder pupil."),
  ("Duidelijke aanvallende ledematen", "Twee getande zeisen, die in de aanval hoog boven de kop uitkomen.")]),
 ("Aquatic", 4, "Een lantaarn boven een muil vol naalden.", "Salamander met kieuwpluimen", "Lage, gestroomlijnde jager", "Diepzeemonster met open zeilen", [
  ("Langere, gestroomlijnde bouw", "De Adult is drie keer zo lang als hoog, met de kop laag vooraan."),
  ("Zware roofdierkaken", "Wigvormige schedel met diepe onderkaak en ongelijke tanden."),
  ("Grotere gespierde staart", "Dikke staartwortel met spier aan beide kanten en een verticale vin."),
  ("Natuurlijke vinnen en kieuwen", "Vliezen tussen stralen die uit de rug komen. Kieuwspleten in de nek."),
  ("Diepzee-bioluminescentie", "Rijen kleine lampen langs flank en kaak, lantaarn en vinpunten."),
  ("Minder zichtbare glimlach", "Ongelijke tanden die buiten de lip steken, geen nette rij meer.")]),
 ("Avian", 3, "Vleugels van messen.", "Pluizig kuiken met slagpennen in de dop", "Roofvogel met gevouwen klingen", "Prehistorische luchtrover die laag gebukt staat, met de vleugels als twee zeilen boven zijn rug", [
  ("Veel grotere spanwijdte", "{span_a} studs bij de Adult en {span_e} bij de grootste Evolved. De grens is 80."),
  ("Krachtige roofvogelsnavel", "Hoge haaksnavel van been, los van de schedelplaat."),
  ("Langere, gepantserde vleugels", "Platen langs de voorrand en drie klauwen op de pols."),
  ("Grote grijptalons", "Grote tenen met haken en een loop in maliën."),
  ("Minder menselijke houding", "Romp voorover, lange nek en kop vooruit, staart als tegengewicht. Bij Evolved hangt de kop onder de schouders."),
  ("Prehistorische luchtrover", "Kam naar achteren zoals bij een pteranodon. De rode hanenkam is weg.")]),
 ("Crustacean", 4, "Twee scharen die niet gelijk zijn: een breker en een knipper.", "Rond schild met ogen die eronderuit kijken", "Laag fort met een vizier", "Citadel met torens van gloeiend koraal", [
  ("Verwijder de cartoonachtige ogen", "Weg bij Adult en Evolved. Alleen het jong heeft nog grote ogen."),
  ("Kleinere sensoren in de kop", "Een rij kleine lichten in een spleet onder de schildrand."),
  ("Massievere scharen", "Elke schaar is groter dan de kop, met kiezen of zaagtanden."),
  ("Meerdere overlappende lagen", "Hoepels over het schild, drie platen per schaar, lagen op de schouder."),
  ("Duidelijke pootgewrichten", "Zelfde pootbouw als Insectoid: dij, knie, scheen, pols en klauw."),
  ("Volumineuze schouderplaten", "Platen in lagen boven elkaar, met hoorns erop.")]),
 ("Botanical", 4, "Een scheve boom die uit één schouder groeit.", "Zaadje met een dop en twee blaadjes", "Kromme stronk op wortelbogen", "Wandelend woud met een kroon, half door de bliksem gespleten", [
  ("Wortels als ledematen", "Bogen van wortel met een tweede wortel eromheen, die bij de grond uitwaaieren."),
  ("Gelaagde boomschors", "Lange, ongelijke platen met donkere spleten ertussen."),
  ("Diepe energiebron in de borst", "Een barnstenen hart achter opengebarsten hout. Bij Evolved ook van voren goed te zien."),
  ("Geïntegreerde takken", "De tak begint als verdikking in de schouder. Op de kop staan alleen nog korte, gebroken takken."),
  ("Asymmetrische groei", "Van voren gezien links een knuppel en de grote boom, rechts splinterklauwen en een dode stam. De romp is krom."),
  ("Eeuwenoud natuurwezen", "Mos, een baard van blad en bij Evolved een rok van losgerukte wortels.")]),
 ("Alien", 4, "Een gat in de kop: een ring met tanden waarin een oog zweeft.", "Druppel op drie poten met één groot oog", "Gebroken ring boven een muil in de borst", "Gesloten ring met platen die eromheen zweven", [
  ("Niet-aardse anatomie", "Drie poten, geen nek, de muil in de borst en het oog los in een ring."),
  ("Complexere hoofdstructuur", "Ring van botplaten met tanden naar binnen, een gespleten ster en kleine ogen eronder."),
  ("Zwaardere organische ledematen", "Drie zuilen met spierrollen, knieschijf en platte voet."),
  ("Asymmetrie", "Van voren gezien links een grijpklauw en rechts een kling. Links staan ook meer kleine ogen."),
  ("Geïntegreerde energievelden", "Lichtbogen houden de zwevende platen vast. Naden van licht in ring en poten."),
  ("Meer verschil met Insectoid", "Ander silhouet, drie zuilen tegenover zes gelede poten, bleek bot tegenover paars schild.")]),
 ("Biomechanical", 5, "Een gezicht dat half bot en half staal is.", "Pup met een te grote helm, één levend oog en één lens", "Spierkabels onder platen, kanonnen op de schouders", "Belegeringsmachine met open reactor, geheven kanonnen, een waaier van uitlaten en een grijpstaart boven de rug", [
  ("Spieren tussen de platen", "Gedraaide spierbundels in arm, been, buik, nek en staart, overal zichtbaar tussen het staal."),
  ("Geïntegreerde mechanische gewrichten", "Naven in knie, enkel en elleboog. Zuigers liggen langs de spier."),
  ("Zichtbare energiekanalen", "Blauwe aders langs arm, been en borst naar de reactor."),
  ("Minder losse onderdelen", "De kanonnen groeien met een spier uit de schouder. Bij Evolved wijzen ze omhoog, zodat het gezicht vrij is, en zakken ze voor het schot."),
  ("Zwaardere bepantsering", "Lagen op schouder, dij, rug en staart. Bij Evolved staan twee borstdeuren open."),
  ("Fusie van organisme en techniek", "Van voren gezien rechts een schedel met een roofdieroog en een hoorn, links platen, drie lenzen en een kling.")]),
]
D = {n: json.load(open(f"design/Kaiju-Redesign/{n}/{n}.json")) for n, *_ in INFO}
full = lambda n, s: D[n][s]["Scale"][1] * (1.03 if s == "Evolved" else 1)
nl = lambda v, d=1: f"{v:.{d}f}".replace(".", ",")
span = {k: nl(D["Avian"][s]["Measures"]["Clips"]["Attack"]["Width"] * full("Avian", s)) for k, s in (("span_a", "Adult"), ("span_e", "Evolved"))}
o = []
w = o.append
w("# Herontwerp van acht archetypen\n")
w("Antwoord op de art direction review (totaal 4,5/10, streefcijfer 8/10). Elk archetype heeft nu drie eigen lichamen, met [Voltide](../Voltide/HERONTWERP.md) als voorbeeld. Reptilian staat er niet bij, omdat Voltide dat archetype invult.\n")
w("**Status:** klaar om te beoordelen in Blender. Niet in het spel. De 3D artist heeft deze versies nog niet beoordeeld.\n")
w("## De hele groep\n")
w("Van links naar rechts: Voltide, Mammalian, Insectoid. Daaronder Aquatic, Avian, Crustacean. Daaronder Botanical, Alien, Biomechanical. Alles staat op gelijke hoogte.\n")
w("**Hatchling: die wil ik verzorgen**\n\n![Negen jongen](overzicht-hatchling.jpg)\n")
w("**Adult: die wil ik besturen**\n\n![Negen volwassen Kaiju's](overzicht-adult.jpg)\n")
w("**Evolved: dat is mijn Kaiju**\n\n![Negen Evolved](overzicht-evolved.jpg)\n")
w("In volledig zwart: [Adult](overzicht-silhouet-adult.jpg) en [Evolved](overzicht-silhouet-evolved.jpg).\n")
w("## Cijfers\n")
w("De laatste kolom is voor de 3D artist.\n")
w("| Archetype | Oud | Kenmerk | Nieuw cijfer |\n| --- | --- | --- | --- |")
for n, old, mark, *_ in INFO:
    w(f"| [{n}](#{n.lower()}) | {old} | {mark} | |")
w("\n## Vragen aan de 3D artist\n")
w("1. Welke soort haalt de 8 nog niet, en ligt dat aan silhouet, gezicht, materiaal of evolutie?\n2. Mag de Adult van Aquatic zo laag blijven? Hij leest als jager, maar maakt in een straat minder indruk dan de andere.\n3. Verschillen Adult en Evolved genoeg bij Alien en Botanical? Bij Alien sluit de ring zich, maar de poten lijken op elkaar. Botanical staat rechterop met een open hart, op dezelfde wortels.\n")
for n, old, mark, ha, ad, ev, pts in INFO:
    p = f"{n}/beelden"
    w(f"## {n}\n")
    w(f"![{n}, oud naast nieuw]({p}/oud-naast-nieuw.jpg)\n")
    w("Per rij: Hatchling, Adult, Evolved. Per hoek staat links het oude en rechts het nieuwe model.\n")
    w(f"- **Hatchling:** {ha}.\n- **Adult:** {ad}.\n- **Evolved:** {ev}.\n")
    w("| Punt uit de review | Wat er nu staat |\n| --- | --- |")
    for a, c in pts:
        w(f"| {a} | {c.format(**span)} |")
    w(f"\n[Blender-bestand]({n}/{n}.blend) · rondom: [Hatchling]({p}/rondom-hatchling.jpg), [Adult]({p}/rondom-adult.jpg), [Evolved]({p}/rondom-evolved.jpg) · bewegingen: [Hatchling]({p}/bewegingen-hatchling.jpg), [Adult]({p}/bewegingen-adult.jpg), [Evolved]({p}/bewegingen-evolved.jpg) · [gezichten]({p}/gezichten.jpg) · [spelcamera]({p}/spelcamera.jpg) · [stad]({p}/stad.jpg) · [silhouetten]({p}/silhouetten.jpg) · [kleurvarianten]({p}/kleurvarianten.jpg)\n")
w("In elk Blender-bestand staan de drie fases naast elkaar. Druk op de spatiebalk voor rust, lopen en aanval.\n")
w("## Maten en gewicht\n")
w("Maten in studs bij de grootste schaal in het spel, in rust. De grenzen voor Adult en Evolved zijn 42 hoog, 30 breed en 60 lang. Een Hatchling komt niet in de stad. *Draaicirkel* is de grootste afstand van het draaipunt tot de rand van het lichaam in rust.\n")
w("| Soort | Fase | Hoogte | Breedte | Lengte | Draaicirkel | Meshes | Driehoeken |\n| --- | --- | --- | --- | --- | --- | --- | --- |")
for n, *_ in INFO:
    for s in ("Hatchling", "Adult", "Evolved"):
        r = D[n][s]["Measures"]
        f = full(n, s)
        w("| %s | %s | %s | %s | %d | %s |" % (n, s, " | ".join(nl(v * f) for v in r["Rest"]), nl(r["Clips"]["Idle"]["Turn"] * f), r["Parts"], f"{r['Triangles']:,}".replace(",", ".")))
far = [n for n, *_ in INFO if D[n]["Evolved"]["Measures"]["Clips"]["Idle"]["Turn"] * full(n, "Evolved") > 22.5]
near = [n for n, *_ in INFO if n not in far]
w("\nGecontroleerd in Blender, voor alle 24 lichamen: rustmaten, voeten die blijven staan, geen lichaamsdeel door de grond, animaties die sluiten, spanwijdte, en of het bewaarde bestand en het exportbestand kloppen met de onderdelenlijst.\n")
w("## Afwijkingen en beperkingen\n")
meshes = [D[n][s]["Measures"]["Parts"] for n in D for s in ("Adult", "Evolved")]
tris = [D[n][s]["Measures"]["Triangles"] for n in D for s in ("Adult", "Evolved")]
w(f"- **Zwaarder om te tekenen:** Adult en Evolved hebben {min(meshes)} tot {max(meshes)} losse meshes en {nl(min(tris)/1000, 0)}.000 tot {nl(max(tris)/1000, 0)}.000 driehoeken. De basismodellen hadden 39 tot 61 meshes en 1.200 tot 2.100 driehoeken. Dat is niet gemeten op een telefoon. Botanical is het zwaarst.")
w(f"- **Keren in smalle straten:** bij de grootste Evolved van {', '.join(far[:-1])} en {far[-1]} is de draaicirkel groter dan de 22,5 studs die een straat van 45 breed aan elke kant heeft. Keren lukt daar waarschijnlijk niet. Bij Insectoid, Aquatic en Crustacean geldt dat ook voor de Adult. Dit is berekend, niet getest. {', '.join(near[:-1])} en {near[-1]} passen in rust wel, waarvan {' en '.join(n for n in near if D[n]['Evolved']['Measures']['Clips']['Idle']['Turn'] * full(n, 'Evolved') > 21.5)} maar net.")
w(f"- **Ruimte bij aanvallen:** in een aanval komen sommige soorten boven de 42 hoog of 30 breed. De grenzen gelden voor de rusthouding, maar straten en camera moeten dit aankunnen. De gespreide vleugels van Avian ({span['span_a']} en {span['span_e']} studs) zijn breder dan een straat van 45 en raken daar de gevels. Ook de armzwaai van Botanical Evolved ({nl(D['Botanical']['Evolved']['Measures']['Clips']['Attack']['Width'] * full('Botanical', 'Evolved'))}) past daar net niet in.")
w("- **Kleuren in het spel:** `src/client/Looks.luau` schildert elk lichaam over. Zonder aanpassing daar zijn deze kleuren in het spel niet te zien. Zie de kleurvarianten.")
w("- **Camera:** de aanvalscamera van het spel rekent alleen met de hoogte. Lage, lange soorten (Aquatic, Crustacean, Insectoid) komen daardoor te dichtbij.")
w("- **Schaal per soort:** Adult begint en eindigt niet bij elke soort op dezelfde factor. Dat houdt elk lichaam binnen de grenzen zonder het tijdens het spelen te verkleinen.")
w("- **Bewegingen:** rust, lopen en aanval komen van de basismodellen en zijn per lichaam bijgesteld. Voeren, reveals en andere aanvallen bestaan nog niet.")
w("- **Ongewijzigd:** de oude basismodellen, alles in `src` en Mantyx. Mantyx heeft dus nog de oude stijl.\n")
w("## Nog te doen na goedkeuring\n")
w("1. Per soort een ei, een profiel en eigen aanvallen maken, zoals bij Mantyx.\n2. Installeren in Studio en bekijken met de echte belichting en camera.\n3. Schaalproeven S1 tot en met S7 uit [KAIJU_SCALE.md](../KAIJU_SCALE.md) doen.\n4. De snelheid meten op een goedkope telefoon.\n")
w("De modellen staan in `tools/kaiju-species/<naam>kaiju.py`. `redesign_all.sh` bouwt alle bestanden en beelden opnieuw, `redesign_sheet.py` dit blad.")
open(OUT, "w", encoding="utf-8").write("\n".join(o) + "\n")
print("SHEET", OUT)
