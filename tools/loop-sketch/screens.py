#!/usr/bin/env python3
# Lays a phone screen over the four scenes and puts them together as one loop.
#   python3 tools/loop-sketch/screens.py <folder with scenes> <out folder>
# Needs Google Chrome for the drawing and Roblox Studio for the font, like tools/kaiju-cards/card.py.
import os, re, sys
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(os.path.dirname(HERE), "kaiju-cards"))
import card
W, H = 1800, 832
T = {k: "#" + h for k, h in re.findall(r"(\w+) = Color3\.fromRGB\([^)]*\), -- #(\w+)", open(os.path.join(HERE, "..", "..", "src", "shared", "ArtTokens.luau"), encoding="utf-8").read())}
FACE = "".join("@font-face{font-family:M;font-weight:%d;src:url('file://%sMontserrat-%s.ttf')}" % (w, card.FONTS, n) for n, w in (("Black", 900), ("Bold", 700), ("Medium", 500)))
# A green note and not a coin: everything round and orange on the screen is food.
BILL = '<svg viewBox="0 0 60 40" style="width:66px;height:44px;flex:none"><rect x="2" y="4" width="56" height="32" rx="5" fill="%s" stroke="%s" stroke-width="3.5"/><circle cx="30" cy="20" r="10.5" fill="%s"/><circle cx="10.5" cy="20" r="3" fill="%s"/><circle cx="49.5" cy="20" r="3" fill="%s"/></svg>' % (T["Leaf"], T["Canopy"], T["Sunleaf"], T["Sunleaf"], T["Sunleaf"])
ICON = {
    "feed": '<path d="M12 10c10-8 24 0 20 12-2 6-9 8-14 5l-7 7-5-5 7-7c-4-4-4-9-1-12z" fill="%s"/>' % T["Feed"],
    "train": '<path d="M6 14h5v12H6zM29 14h5v12h-5zM11 17h18v6H11zM2 17h4v6H2zM34 17h4v6h-4z" fill="%s"/>' % T["Charge"],
    "smash": '<path d="M20 2l5 10 11-4-5 11 8 8-12 1-2 11-8-8-10 6 3-12-9-7 12-3z" fill="%s"/>' % T["Danger"],
    "upgrade": '<path d="M20 3l14 15h-8v18H14V18H6z" fill="%s"/>' % T["Build"],
    "egg": '<path d="M20 3c8 0 14 12 14 20a14 14 0 01-28 0C6 15 12 3 20 3z" fill="%s" stroke="%s" stroke-width="2.5"/><path d="M13 22l5-5 4 6 5-4" fill="none" stroke="%s" stroke-width="3"/>' % (T["Shell"], T["Charge"], T["Ice"]),
}
icon = lambda k, s=44: '<svg viewBox="0 0 40 40" style="width:%dpx;height:%dpx;flex:none">%s</svg>' % (s, s, ICON[k])
CSS = FACE + """*{margin:0;box-sizing:border-box}body{font-family:M;font-weight:700;color:%(Paper)s}
.s{position:relative;width:1800px;height:832px;overflow:hidden;border-radius:56px;background-size:cover}
.p{position:absolute;background:%(Ink)se8;border-radius:22px;padding:20px 26px}.r{display:flex;align-items:center;gap:16px}
.i{width:46px;height:46px;flex:none}.bar{height:26px;border-radius:13px;background:%(Hull)s;overflow:hidden;position:relative}.bar i{position:absolute;inset:0 auto 0 0;border-radius:13px}
.big{font-weight:900;font-size:42px}.t{font-size:30px}.m{color:%(Mist)s;font-size:28px}
.b{position:absolute;border-radius:30px;font-weight:900;color:%(Ink)s;display:flex;align-items:center;justify-content:center;gap:18px;box-shadow:0 9px 0 #0006}
.pop{position:absolute;font-weight:900;font-size:76px;-webkit-text-stroke:14px %(Ink)s;paint-order:stroke fill;white-space:nowrap}
.stick{position:absolute;left:110px;bottom:80px;width:190px;height:190px;border-radius:50%%;background:#fff2;border:5px solid #fff6}.stick:after{content:"";position:absolute;inset:50px;border-radius:50%%;background:#fff9}
""" % T


def who(size, now, name="Voltide"):
    """Always in the same corner: how big he is and how strong he is. Two bars, two actions."""
    (tall, grown), (level, trained) = size
    row = lambda key, label, value, part, tone, on: '<div class="r" style="margin-top:14px;opacity:%s">%s<div style="flex:1"><div class="r" style="justify-content:space-between"><span class="t">%s</span><span class="t">%s</span></div><div class="bar" style="margin-top:6px;%s"><i style="width:%d%%;background:%s"></i></div></div></div>' % (
        1 if on else .72, icon(key, 50), label, value, "box-shadow:0 0 0 4px #fff" if on else "", part, tone)
    return '<div class="p" style="left:44px;top:36px;width:520px"><div class="big">%s</div>%s%s</div>' % (
        name, row("feed", "SIZE", tall, grown, T["Feed"], now == "size"), row("train", "STRENGTH", level, trained, T["Charge"], now == "strength"))


def purse(n, on=False):
    return '<div class="p r" style="right:44px;top:36px;%s">%s<span class="big">$%s</span></div>' % ("box-shadow:0 0 0 5px " + T["Safe"] if on else "", BILL, n)


def nextegg(part):
    """The end of the round is in sight all the time."""
    return '<div class="p r" style="left:50%%;transform:translateX(-50%%);top:36px;padding:14px 26px">%s<div><div class="t">NEXT EGG</div><div class="bar" style="width:250px;margin-top:6px"><i style="width:%d%%;background:%s"></i></div></div></div>' % (icon("egg", 62), part, T["Lab"])


def button(text, tone, x, y, w, h, key=None, size=46):
    return '<div class="b" style="right:%dpx;bottom:%dpx;width:%dpx;height:%dpx;background:%s;font-size:%dpx">%s%s</div>' % (x, y, w, h, tone, size, icon(key, 56) if key else "", text)


pop = lambda text, x, y, tone, size=76: '<div class="pop" style="left:%dpx;top:%dpx;color:%s;font-size:%dpx">%s</div>' % (x, y, tone, size, text)
stick = '<div class="stick"></div>'
SCREENS = {
    "feed": who((("6.8 m", 34), ("Level 1", 6)), "size") + nextegg(6) + purse(0) + stick + pop("+0.2 m", 1010, 175, T["Build"], 92) + button("Feed", T["Build"], 70, 80, 400, 150, None, 62),
    "train": who((("8.1 m", 46), ("Level 3", 58)), "strength") + nextegg(12) + purse(70, True) + stick + pop("STRONGER!", 640, 690, T["Charge"], 84)
    + '<div class="p" style="right:44px;top:150px;width:400px"><div class="t">Training Mech</div><div class="bar" style="margin-top:8px"><i style="width:35%%;background:%s"></i></div></div>' % T["Danger"] + button("Punch!", T["Charge"], 70, 80, 400, 150, None, 62),
    "smash": who((("21 m", 78), ("Level 9", 66)), None) + nextegg(64) + purse(340, True) + stick + pop("+$35", 1290, 235, T["Safe"], 100)
    + button("Claw", T["Paper"], 480, 70, 180, 150, None, 42) + button("Slam", T["Charge"], 280, 70, 180, 150, None, 42) + button("Bolt", T["Lab"], 80, 70, 180, 150, None, 42),
    "upgrade": who((("8.1 m", 46), ("Level 4", 72)), None) + nextegg(16) + purse(100)
    + '<div class="p" style="right:70px;bottom:60px;width:560px;padding:30px 34px 34px"><div class="big" style="font-size:52px">Turbo Press</div><div class="t" style="margin-top:14px;color:%s">Cooks food much faster</div><div class="r" style="margin:24px 0 26px;justify-content:center">%s<span class="big" style="color:%s">&#8594;</span>%s%s%s</div><div class="r" style="background:%s;color:%s;border-radius:26px;height:124px;justify-content:center;font-weight:900;font-size:54px;box-shadow:0 9px 0 #0006">Build&nbsp; %s $100</div></div>' % (
        T["Mist"], icon("feed", 66), T["Build"], icon("feed", 66), icon("feed", 66), icon("feed", 66), T["Build"], T["Ink"], BILL),
}


def screen(name, folder):
    return '<div class="s" style="background-image:url(file://%s/%s.png)">%s</div>' % (card.web(os.path.abspath(folder)), name, SCREENS[name])


STEPS = (("feed", "1  VOEREN", "Hij wordt groter"), ("train", "2  TRAINEN", "Hij wordt sterker"), ("smash", "3  SLOPEN", "Jij krijgt buit"), ("upgrade", "4  UPGRADEN", "Je basis wordt beter"))


def loop(folder):
    """The four screens in a circle, with the egg in the middle."""
    k, w, h = .5, 900, 416
    spots, out = ((60, 150), (1140, 150), (1140, 760), (60, 760)), ""
    for (name, title, text), (x, y) in zip(STEPS, spots):
        tone = {"feed": T["Feed"], "train": T["Charge"], "smash": T["Danger"], "upgrade": T["Build"]}[name]
        out += '<div style="position:absolute;left:%dpx;top:%dpx;width:%dpx"><div class="r" style="height:76px;gap:22px"><span style="font-weight:900;font-size:44px;color:%s;white-space:pre">%s</span><span style="font-size:32px">%s</span></div><div style="width:%dpx;height:%dpx;border-radius:28px;box-shadow:0 0 0 6px %s"><div style="transform:scale(%s);transform-origin:0 0">%s</div></div></div>' % (
            x, y, w, tone, title, text, w, h, tone, k, screen(name, folder))
    arrow = lambda x, y, a: '<svg viewBox="0 0 100 100" style="position:absolute;left:%dpx;top:%dpx;width:96px;transform:rotate(%ddeg)"><path d="M8 38h46V14l40 36-40 36V62H8z" fill="#fff"/></svg>' % (x, y, a)
    out += arrow(1002, 386, 0) + arrow(1542, 654, 90) + arrow(1002, 996, 180) + arrow(462, 654, 270)
    egg = '<div style="position:absolute;left:660px;top:656px;width:780px;height:92px;border-radius:46px;background:%s;border:5px solid %s;display:flex;align-items:center;justify-content:center;gap:20px;font-weight:900;font-size:34px">%s Herhaal tot het nieuwe ei er is</div>' % (T["Ink"], T["Lab"], icon("egg", 68))
    return '<!doctype html><meta charset="utf-8"><style>%s body{width:2100px;height:1300px;background:radial-gradient(ellipse at 50%% 45%%,#24466A,%s 85%%);position:relative;overflow:hidden}</style><div style="position:absolute;top:40px;width:100%%;text-align:center;font-weight:900;font-size:52px;white-space:nowrap">Voer hem groot. Train hem sterk. Sloop de stad. Upgrade je basis.</div>%s%s' % (CSS, T["Ink"], out, egg)


def mechs(folder):
    out = "".join('<div style="position:absolute;top:640px;left:%dpx;width:%dpx;text-align:center"><div class="big" style="font-size:50px;color:%s">%s</div><div style="font-size:30px;margin-top:6px">%s</div></div>' % (x, w, T["Build"], a, b)
                  for x, w, a, b in ((70, 380, "HATCHLING", "Leren slaan"), (480, 460, "ADULT", "Leren ontwijken"), (1040, 700, "EVOLVED", "Wachten op je kans")))
    return '<!doctype html><meta charset="utf-8"><style>%s</style><div class="s" style="border-radius:0;background-image:linear-gradient(#0000 66%%,%sdd 84%%),url(file://%s/mechs.png)"><div class="big" style="position:absolute;top:44px;width:100%%;text-align:center;font-size:60px;color:%s">Elke fase een eigen trainingsmech</div>%s</div>' % (CSS, T["Ink"], card.web(os.path.abspath(folder)), T["Ink"], out)


if __name__ == "__main__":
    scenes, out = sys.argv[1:3]
    gone = [n for n in (*SCREENS, "mechs") if not os.path.exists(os.path.join(scenes, n + ".png"))]
    if gone:
        sys.exit("Error: missing scenes " + ", ".join(gone))
    os.makedirs(out, exist_ok=True)
    for i, n in enumerate(SCREENS, 1):
        card.draw('<!doctype html><meta charset="utf-8"><style>%s</style>%s' % (CSS, screen(n, scenes)), os.path.join(out, "%d-%s.png" % (i, n)), (W, H))
    card.draw(mechs(scenes), os.path.join(out, "mechs.png"), (W, H))
    card.draw(loop(scenes), os.path.join(out, "loop.png"), (2100, 1300))
