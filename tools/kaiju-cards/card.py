#!/usr/bin/env python3
# Puts a card around a picture: frame, name, numbers and story. Frame and text are loose layers, so a rarity is one word.
#   python3 tools/kaiju-cards/card.py <folder with pictures> <out folder> [rarity] [stage ...]
# Needs Google Chrome for the drawing and Roblox Studio for the font (Montserrat, the one the game uses).
import base64, glob, math, os, random, re, subprocess, sys, tempfile
if os.name == "nt":
    CHROME = r"C:\Program Files\Google\Chrome\Application\chrome.exe"
    FONTS = os.path.dirname(max(glob.glob(os.path.expandvars(r"%LOCALAPPDATA%\Roblox\Versions\*\content\fonts\Montserrat-Black.ttf")), key=os.path.getmtime)) + "/"
else:
    CHROME = "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome"
    FONTS = "/Applications/RobloxStudio.app/Contents/Resources/content/fonts/"


def web(path):
    """A path the way a browser wants it after file://, also with a drive letter."""
    path = path.replace("\\", "/")
    return path if path.startswith("/") else "/" + path


FONTS = web(FONTS)
W, H = 1500, 2100
M, B = 62, 48           # empty edge around the card, width of the metal
# order, colour (RarityConfig.luau), the four tones of the metal, strength of the foil
RARITY = {
    "Common": (1, "#9CA3AF", ("#F2F6FA", "#A7B4C2", "#3D4A5A", "#CBD5DF"), .0),
    "Uncommon": (2, "#22C55E", ("#DDFFE9", "#35D06F", "#0B4A2A", "#8FF0B4"), .10),
    "Rare": (3, "#3B82F6", ("#E2EEFF", "#4C90FA", "#12306E", "#9CC4FF"), .18),
    "Epic": (4, "#A855F7", ("#F4E6FF", "#B469FA", "#3E1470", "#D9B0FF"), .26),
    "Legendary": (5, "#F59E0B", ("#FFF6D0", "#FFBE3A", "#7A3E05", "#FFE08A"), .34),
    "Mythical": (6, "#EF4444", ("#FFE3DC", "#FF5A4E", "#6B0F1A", "#FFAE9A"), .42),
    "Titan": (7, "#EC4899", ("#FFF0FA", "#FF6FC0", "#4B1A8C", "#8CF3FF"), .60),
}
# The words. Sizes and weights are those of the largest form at the end of its stage, from StatCalculator.luau.
CARDS = {
    "Hatchling": dict(n=1, size="2.5×", weight="285 t", mark="Glow Buds", tint="#0B2A33", glow="#FFC45E", crystals=.42,
                      story="It follows anything that glows. Leave a lamp on at night and you wake up with a Voltide asleep on top of it."),
    "Adult": dict(n=2, size="5×", weight="2,255 t", mark="Storm Horns", tint="#2A1440", glow="#FF8FC0", crystals=.72,
                  story="The first roar puts out every light in town. The second is for whoever switches them back on."),
    "Evolved": dict(n=3, size="8×", weight="9,000 t", mark="Storm Core", tint="#0A1238", glow="#5FE6FF", crystals=1.0, clip=(0, M + B + 8),
                    story="Sailors steer by the storm on its back. Nobody has come close enough to see what is under it."),
}
TOP = 1335              # where the panel with words starts


def poly(points):
    return " ".join("%.1f,%.1f" % p for p in points)


def outline(d, cut=92):
    """The card with cut corners, d further in than its edge."""
    a, x, y, c = M + d, W - M - d, H - M - d, cut - d * .59
    return [(a + c, a), (x - c, a), (x, a + c), (x, y - c), (x - c, y), (a + c, y), (a, y - c), (a, a + c)]


def crystal(x, y, angle, long, wide, tone):
    """One crystal of four facets that points along angle (0 is up)."""
    s, c = math.sin(math.radians(angle)), math.cos(math.radians(angle))
    p = lambda u, v: (x + u * c + v * s, y + u * s - v * c)
    tip, l, r, root, mid = p(wide * .12, long), p(-wide * .5, long * .2), p(wide * .5, long * .28), p(0, -long * .1), p(wide * .08, long * .22)
    light, base, dark, pale = tone
    return "".join('<polygon points="%s" fill="%s"/>' % (poly(q), f) for q, f in (((tip, l, mid), pale), ((tip, mid, r), base), ((l, root, mid), base), ((mid, root, r), dark))) + \
        '<polyline points="%s" fill="none" stroke="%s" stroke-width="3" opacity=".9"/>' % (poly((tip, mid, root)), light)


def cluster(x, y, angle, k, tone, seed):
    """Crystals from one root. The big one leans along angle, the small ones fan out on both sides."""
    rng, out = random.Random(seed), []
    for spread, long, wide in ((-46, .46, .8), (40, .52, .8), (-22, .74, .95), (19, .82, 1), (0, 1.15, 1.1)):
        out.append(crystal(x + spread * .5 * k, y, angle + spread + rng.uniform(-5, 5), 290 * long * k, 84 * k * wide, tone))
    return "".join(out)


def foil(seed=5, step=150):
    """A field of triangles, each with its own turn of the rainbow: foil that is cut like the Kaiju itself."""
    rng, grid, out = random.Random(seed), {}, []
    nx, ny = W // step + 2, H // step + 2
    for i in range(nx + 1):
        for j in range(ny + 1):
            grid[i, j] = ((i - .5) * step + rng.uniform(-48, 48), (j - .5) * step + rng.uniform(-48, 48))
    for i in range(nx):
        for j in range(ny):
            a, b, c, d = grid[i, j], grid[i + 1, j], grid[i + 1, j + 1], grid[i, j + 1]
            for t in ((a, b, c), (a, c, d)):
                hue = (i * 31 + j * 47 + rng.uniform(-40, 40)) % 360
                out.append('<polygon points="%s" fill="hsl(%d 95%% %d%%)" opacity="%.2f"/>' % (poly(t), hue, rng.randint(48, 72), rng.choice((.15, .35, .6, 1))))
    return "".join(out)


def seam(clip, window):
    """Where the loose Kaiju shows: over the metal and beyond, fading out just inside the window."""
    svg = '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 %d %d"><defs><filter id="f"><feGaussianBlur stdDeviation="11"/></filter><mask id="m"><rect width="100%%" height="100%%" fill="#fff"/><polygon points="%s" fill="#000" filter="url(#f)"/></mask></defs><rect x="%d" width="%d" height="%d" fill="#fff" mask="url(#m)"/></svg>' % (
        W, H, window, clip[0], W - clip[0] - clip[1], TOP - 175)
    return "data:image/svg+xml;base64," + base64.b64encode(svg.encode()).decode()


def icon(kind, x, y, s, color):
    line = 'fill="none" stroke="%s" stroke-width="%d" stroke-linejoin="round" stroke-linecap="round"' % (color, 8)
    shapes = {
        "size": '<path d="M0 -40V40M-20 -20L0 -40L20 -20M-20 20L0 40L20 20" %s/>' % line,
        "weight": '<path d="M-26 -14H26L38 40H-38Z" %s/><circle cx="0" cy="-28" r="13" %s/>' % (line, line),
        "mark": '<path d="M8 -42L-24 8H-2L-8 42L26 -10H4Z" %s/>' % line,
    }
    return '<g transform="translate(%d %d) scale(%.2f)">%s</g>' % (x, y, s, shapes[kind])


def html(stage, rarity, folder):
    c, (order, color, tone, shine) = CARDS[stage], RARITY[rarity]
    light, base, dark, pale = tone
    ice = ("#F2FFFF", "#19B9EE", "#0A4C8C", "#7DEBFF")
    k = c["crystals"]
    pic = "file://" + web(os.path.join(os.path.abspath(folder), stage.lower()))
    face = lambda n, w: "@font-face{font-family:M;font-weight:%d;src:url('file://%sMontserrat-%s.ttf')}" % (w, FONTS, n)
    inner, edge = outline(B), outline(0)
    side = outline(B + 16)
    panel = [(M + B, TOP + 74), (M + 330, TOP + 74), (M + 400, TOP), (W - M - 400, TOP), (W - M - 330, TOP + 74), (W - M - B, TOP + 74), (W - M - B, inner[3][1]), (inner[4][0], inner[4][1]), (inner[5][0], inner[5][1]), (M + B, inner[6][1])]
    # The frame grows up as well: buds on the first card, a crown of crystal on the last.
    lo, hi = H - M - 210, M + 6
    grown = [cluster(M + 20 + 32 * k, lo, -8, k * .84, ice, 1), cluster(W - M - 20 - 42 * k, lo, 8, k * .84, ice, 2)]
    if stage != "Hatchling":
        grown += [cluster(M + 24, 1290, 10, k * .8, ice, 3), cluster(W - M - 24, 1290, -10, k * .8, ice, 4)]
    if stage == "Evolved":
        grown += [cluster(M + 40, hi + 88, 62, k * .78, ice, 5), cluster(W - M - 40, hi + 88, -62, k * .78, ice, 6)]
    stars = "".join('<path transform="translate(%.1f %d) scale(1.02)" d="M0 -30L8.8 -9.3L31 -8L13.8 6.6L19.3 28.5L0 16.5L-19.3 28.5L-13.8 6.6L-31 -8L-8.8 -9.3Z" fill="url(#gold)" stroke="#0A1020" stroke-width="7" paint-order="stroke"/>'
                    % (W / 2 + (i - (order - 1) / 2) * 70, TOP + 44) for i in range(order))
    cells = ""
    for i, (kind, label, value) in enumerate((("size", "SIZE", c["size"] + " YOU"), ("weight", "WEIGHT", c["weight"]), ("mark", "FEATURE", c["mark"]))):
        x, w = M + B + 34 + (0, 372, 722)[i], (356, 334, 490)[i]
        cells += '<path d="M%d %dh%dl22 22v98l-22 22h-%dl-22 -22v-98z" fill="#06101E" fill-opacity=".72" stroke="url(#metal)" stroke-width="4"/>' % (x + 22, TOP + 194, w - 44, w - 44)
        cells += icon(kind, x + 56, TOP + 265, .9, c["glow"])
        cells += '<text x="%d" y="%d" class="label">%s</text><text x="%d" y="%d" class="value">%s</text>' % (x + 108, TOP + 244, label, x + 108, TOP + 302, value)
    prism = "conic-gradient(from 20deg at 50% 45%,#ff5fb0,#ffd45e,#7dffb0,#5fe6ff,#a77bff,#ff5fb0,#ffd45e,#7dffb0,#5fe6ff,#a77bff,#ff5fb0)"
    return """<!doctype html><meta charset="utf-8"><style>%(fonts)s
*{margin:0;box-sizing:border-box}html,body{width:%(W)dpx;height:%(H)dpx;background:transparent;overflow:hidden}
.l{position:absolute;inset:0}svg{position:absolute;inset:0;width:%(W)dpx;height:%(H)dpx}svg text{font-family:M}
.label{font-weight:700;font-size:29px;letter-spacing:3px;fill:#A9BDD2}.value{font-weight:900;font-size:47px;fill:#fff}
.story{position:absolute;left:%(sx)dpx;width:%(sw)dpx;top:%(sy)dpx;height:236px;display:flex;align-items:center;justify-content:center;text-align:center;font:700 61px/1.2 M;color:#F3F8FF;text-wrap:balance}
</style>
<div class="l" style="filter:drop-shadow(0 10px 14px #0008)"><div class="l" style="clip-path:polygon(%(edgepct)s);background:%(tint)s">
<img class="l" src="%(pic)s-beeld.png" style="width:100%%;height:100%%">
<div class="l" style="background:radial-gradient(ellipse 74%% 50%% at 50%% 34%%,transparent 62%%,#0007 122%%)"></div>
<svg style="mix-blend-mode:color-dodge;opacity:%(shine).2f;-webkit-mask-image:radial-gradient(ellipse 52%% 34%% at 50%% 32%%,#0000 40%%,#000 105%%)">%(foil)s</svg></div></div>
<svg viewBox="0 0 %(W)d %(H)d"><defs>
<linearGradient id="metal" x1="0" y1="0" x2="1" y2="1"><stop offset="0" stop-color="%(light)s"/><stop offset=".18" stop-color="%(base)s"/><stop offset=".34" stop-color="%(dark)s"/><stop offset=".5" stop-color="%(pale)s"/><stop offset=".62" stop-color="%(base)s"/><stop offset=".8" stop-color="%(dark)s"/><stop offset="1" stop-color="%(light)s"/></linearGradient>
<linearGradient id="metal2" x1="1" y1="0" x2="0" y2="1"><stop offset="0" stop-color="%(dark)s"/><stop offset=".3" stop-color="%(light)s"/><stop offset=".55" stop-color="%(base)s"/><stop offset=".8" stop-color="%(pale)s"/><stop offset="1" stop-color="%(dark)s"/></linearGradient>
<linearGradient id="gold" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#fff"/><stop offset=".5" stop-color="%(pale)s"/><stop offset="1" stop-color="%(base)s"/></linearGradient>
<linearGradient id="glass" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="%(tint)s" stop-opacity=".95"/><stop offset=".35" stop-color="#081020" stop-opacity=".93"/><stop offset="1" stop-color="%(tint)s" stop-opacity=".98"/></linearGradient>
<filter id="glow" x="-30%%" y="-30%%" width="160%%" height="160%%"><feGaussianBlur stdDeviation="14"/></filter></defs>
<path fill-rule="evenodd" fill="url(#metal)" d="M%(edge)sZ M%(inner)sZ"/>
<polygon points="%(e1)s" fill="none" stroke="%(light)s" stroke-width="5"/>
<polygon points="%(e2)s" fill="none" stroke="url(#metal2)" stroke-width="11"/>
<polygon points="%(inner2)s" fill="none" stroke="#060B18" stroke-width="13"/>
<polygon points="%(side)s" fill="none" stroke="%(glow)s" stroke-width="12" opacity=".8" filter="url(#glow)"/>
<polygon points="%(side)s" fill="none" stroke="%(glow)s" stroke-width="4"/></svg>
%(prismatic)s
<img class="l" src="%(pic)s-kaiju.png" style="width:100%%;height:100%%;-webkit-mask-image:url(&quot;%(seam)s&quot;);-webkit-mask-size:100%% 100%%;filter:drop-shadow(0 12px 12px #000a) drop-shadow(0 0 14px %(glow)s70)">
<svg viewBox="0 0 %(W)d %(H)d">
<polygon points="%(panel)s" fill="url(#glass)"/>
<polyline points="%(paneltop)s" fill="none" stroke="url(#metal)" stroke-width="13"/><polyline points="%(paneltop3)s" fill="none" stroke="url(#metal)" stroke-width="13"/>
<polyline points="%(paneltop2)s" fill="none" stroke="%(glow)s" stroke-width="3.5"/><polyline points="%(paneltop4)s" fill="none" stroke="%(glow)s" stroke-width="3.5"/>
</svg>
<svg viewBox="0 0 %(W)d %(H)d" style="filter:drop-shadow(0 0 9px #19c8ff80)">%(back)s</svg>
<svg viewBox="0 0 %(W)d %(H)d">%(cells)s
<text x="%(cx)d" y="%(foot)d" text-anchor="middle" style="font-weight:700;font-size:29px;letter-spacing:5px" fill="#A9BDD2">%(footer)s</text>
</svg>
<svg viewBox="0 0 %(W)d %(H)d"><defs><linearGradient id="letter" x1="0" y1="0" x2="0" y2="1"><stop offset=".20" stop-color="#fff"/><stop offset=".45" stop-color="%(light)s"/><stop offset=".53" stop-color="%(pale)s"/><stop offset=".545" stop-color="%(base)s"/><stop offset=".84" stop-color="%(light)s"/></linearGradient></defs>
<g transform="translate(%(cx)d %(namebase)d) skewX(-9)" text-anchor="middle" style="font-weight:900;font-size:226px;letter-spacing:13px">
<text y="20" fill="#050A18" stroke="#050A18" stroke-width="54" stroke-linejoin="round" style="filter:drop-shadow(0 18px 22px #000c)">VOLTIDE</text>
<text fill="%(dark)s" stroke="%(dark)s" stroke-width="30" stroke-linejoin="round" y="9">VOLTIDE</text>
<text fill="%(base)s" stroke="%(base)s" stroke-width="22" stroke-linejoin="round">VOLTIDE</text>
<text fill="#0A1020" stroke="#0A1020" stroke-width="9" stroke-linejoin="round">VOLTIDE</text>
<text fill="url(#letter)">VOLTIDE</text></g></svg>
<svg viewBox="0 0 %(W)d %(H)d">
<path d="M%(rl)d %(ry)dh%(rw)dl30 40l-30 40h-%(rw)dl-30 -40z" fill="#060B18" stroke="url(#metal2)" stroke-width="7"/>
<text x="%(cx)d" y="%(rt)d" text-anchor="middle" style="font-weight:900;font-size:50px;letter-spacing:12px" fill="%(pale)s">%(stage)s</text>
</svg>
<svg viewBox="0 0 %(W)d %(H)d"><g transform="translate(0 %(starshift)d)">%(stars)s</g></svg>
<div class="story">%(story)s</div>""" % dict(
        fonts=face("Black", 900) + face("Bold", 700) + face("Medium", 500), W=W, H=H, light=light, base=base, dark=dark, pale=pale, tint=c["tint"], glow=c["glow"], pic=pic, shine=shine, foil=foil(),
        edgepct=",".join("%.3f%% %.3f%%" % (x / W * 100, y / H * 100) for x, y in edge), edge="L".join("%.1f %.1f" % p for p in edge), inner="L".join("%.1f %.1f" % p for p in inner[::-1]),
        e1=poly(outline(4)), e2=poly(outline(B * .56)), inner2=poly(outline(B + 3)), side=poly(side), back="".join(grown), panel=poly(panel), paneltop=poly(panel[:3]), paneltop3=poly(panel[3:6]), paneltop2=poly([(x, y + 13) for x, y in panel[:3]]), paneltop4=poly([(x, y + 13) for x, y in panel[3:6]]),
        cells=cells, stars=stars, starshift=112, stage=stage.upper(), story=c["story"], namebase=TOP + 26, sx=M + B + 46, sw=W - 2 * (M + B + 46), sy=TOP + 352, cx=W / 2, foot=H - M - B - 30,
        footer="REPTILIAN &#160;•&#160; %d / 3 &#160;•&#160; %s" % (c["n"], rarity.upper()), rl=W / 2 - 230, rw=460, ry=TOP - 268, rt=TOP - 210,
        seam=seam(c.get("clip", (0, 0)), poly(outline(B + 34))),
        prismatic='<div class="l" style="mix-blend-mode:hue;opacity:.9;background:%s;clip-path:path(evenodd,\'M%sZ M%sZ\')"></div>' % (prism, "L".join("%.1f %.1f" % p for p in edge), "L".join("%.1f %.1f" % p for p in inner)) if rarity == "Titan" else "")


def draw(page, target, size=(W, H)):
    with tempfile.TemporaryDirectory() as d:
        f = os.path.join(d, "card.html")
        open(f, "w", encoding="utf-8").write(page)
        subprocess.run([CHROME, "--headless=new", "--user-data-dir=" + os.path.join(d, "chrome"), "--no-first-run", "--allow-file-access-from-files", "--hide-scrollbars", "--force-device-scale-factor=1",
                        "--default-background-color=00000000", "--virtual-time-budget=4000", "--window-size=%d,%d" % size, "--screenshot=" + os.path.abspath(target), "file://" + web(f)],
                       check=True, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL, timeout=90)
    print("SAVED", target)


if __name__ == "__main__":
    pics, out = sys.argv[1:3]
    rarity = sys.argv[3] if len(sys.argv) > 3 else "Legendary"
    os.makedirs(out, exist_ok=True)
    gone = [f for t in sys.argv[4:] or CARDS for f in ("%s-beeld.png" % t.lower(), "%s-kaiju.png" % t.lower()) if not os.path.exists(os.path.join(pics, f))]
    if gone or rarity not in RARITY:
        sys.exit("Error: missing %s" % (", ".join(gone) or "rarity " + rarity))
    for stage in sys.argv[4:] or CARDS:
        draw(html(stage, rarity, pics), os.path.join(out, "kaart-%s-%s.png" % (stage.lower(), rarity.lower())))
