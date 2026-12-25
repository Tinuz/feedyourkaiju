# The attacks of the eight redesigned Kaiju for the game. A redesign came with one attack of its own; a raid asks three:
#   Attack  quick and close   (Claw Rift)
#   Slam    a blow on the ground with everything it weighs (Quake Slam)
#   Storm   opens up and lets its energy go forward (Stormbreuk)
# One attack is always the clip of the redesign, the others are made here from the same joints. The game lets the Hit of
# a clip fall on the moment the server counts the blow, so the lengths here only matter in proportion to each other.
from kaijukit import *
import avian, crustacean


def up_down(t, top=.42, hold=.5, hit=.6, rest=.88, end=1.3):
    """The two halves of a blow: raised, and struck with a sudden stop."""
    return curve(t, (0, 0), (top, 1), (hold, 1), (hit, 0)), snap(t, hold - .02, hit) * curve(t, (hit, 1), (rest, 1), (end, 0))


def pour(t, hit=.8, end=1.7):
    """Drawing in, and letting go: a body that holds itself open against its own force, and trembles."""
    draw = curve(t, (0, 0), (hit - .12, 1), (hit, 0))
    give = snap(t, hit - .14, hit) * curve(t, (hit, 1), (end - .45, .92), (end, 0))
    return draw, give, math.sin(t * 58) * give


def jolt(t, hit=.6):
    return math.sin((t - hit) * 42) * curve(t, (hit, 0), (hit + .02, 1), (hit + .24, 0))


SLAM, STORM = dict(length=1.3, hit=.6), dict(length=1.7, hit=.8)


# --- Mammalian: its own attack is already the great slam -------------------------------------------------------------
def mammal_swipe(p, t):
    back, cut = up_down(t, .3, .36, .48, .66, 1.1)
    p.move("Hips", .5 * cut, -.3 * back - .2 * cut, -.6 * back + 1.0 * cut).turn("Hips", 0, 7 * back - 7 * cut)
    p.turn("Chest", -5 * back + 6 * cut, 13 * back - 18 * cut, -6 * back + 4 * cut).turn("Neck", 0, -8 * back + 10 * cut).turn("Head", 0, -5 * back + 4 * cut, 6 * cut)
    p.turn("Jaw", 24 * curve(t, (.05, 0), (.3, 1), (.5, 1), (.9, 0)))
    off = curve(t, (0, 0), (.3, 1), (.7, 1), (1.05, 0))
    p.foot("HR", (2.4 * back - 4.4 * cut, 5.6 * off * (1 - .35 * cut), 1.0 * back + 5.2 * cut), -52 * off, 0)


def mammal_storm(p, t):
    draw, give, shake = pour(t)
    p.move("Hips", 0, -.8 * draw - .5 * give, -.9 * draw + .5 * give).turn("Hips", 3 * draw - 3 * give)
    p.turn("Chest", 6 * draw - 8 * give + .8 * shake).turn("Neck", 12 * draw - 5 * give).turn("Head", 14 * draw - 2 * give + 1.2 * shake)
    p.turn("Jaw", 4 * draw + 38 * give)


# --- Insectoid -------------------------------------------------------------------------------------------------------
def insect_slam(p, t):
    up, hit = up_down(t)
    j = jolt(t)
    p.move("Hips", 0, 1.0 * up - 1.5 * hit + .12 * j, -1.2 * up + 1.6 * hit).turn("Hips", -13 * up + 7 * hit)
    p.turn("Chest", -14 * up + 16 * hit + j).turn("Neck", 10 * up - 6 * hit).turn("Head", 9 * up - 10 * hit).both("Jaw", 0, -28 * up - 4 * hit)
    p.both("Arm", -52 * up + 26 * hit, 0, 16 * up).both("Claw", -46 * up + 16 * hit, 0, 6 * up)
    p.turn("Tail", 14 * up - 9 * hit).turn("Tail2", 16 * up - 12 * hit)


def insect_storm(p, t):
    draw, give, shake = pour(t)
    p.move("Hips", 0, -1.0 * draw + .5 * give, -1.2 * draw - .2 * give).turn("Hips", 4 * draw - 10 * give)
    p.turn("Chest", 14 * draw - 9 * give + .8 * shake).turn("Neck", 6 * draw + 4 * give).turn("Head", 8 * draw + 6 * give + shake).both("Jaw", 0, -10 * draw - 32 * give)
    p.both("Arm", 6 * draw - 24 * give, 0, -4 * draw + 34 * give).both("Claw", 12 * draw - 26 * give + shake, 0, 10 * give)
    p.turn("Tail", 10 * draw + 20 * give).turn("Tail2", 12 * draw + 24 * give)


# --- Aquatic ---------------------------------------------------------------------------------------------------------
def aquatic_slam(p, t):
    up, hit = up_down(t)
    j = jolt(t)
    front = [n for n, leg in p.body.legs.items() if leg["chain"][0].startswith("Arm")]
    p.move("Hips", 0, .3 * up - .5 * hit + .1 * j, -1.0 * up + 1.3 * hit).turn("Hips", -15 * up + 3 * hit)
    p.turn("Chest", -13 * up + 3 * hit + j).turn("Neck", 5 * up - 5 * hit).turn("Head", 8 * up - 7 * hit).turn("Jaw", 26 * up + 6 * hit)
    p.both("Fin", 0, -14 * up, -24 * up + 12 * hit).turn("Lure", 26 * up - 22 * hit)
    p.turn("Tail", 10 * up).turn("Tail2", 7 * up - 3 * hit).turn("Tail3", 5 * up - 4 * hit)
    for n in front:
        p.foot(n, (0, 5.2 * up, 1.2 * up + 1.4 * hit), -34 * up, 0)


def aquatic_storm(p, t):
    draw, give, shake = pour(t)
    p.move("Hips", 0, -.4 * draw - .2 * give, -1.3 * draw + .7 * give).turn("Hips", -2 * draw - 3 * give)
    p.turn("Chest", 1 * draw - 6 * give + .6 * shake).turn("Neck", 3 * draw - 7 * give).turn("Head", 2 * draw - 7 * give + shake).turn("Jaw", 2 + 40 * give)
    p.both("Fin", 0, -10 * draw - 12 * give, -14 * draw - 30 * give + 2 * shake).turn("Lure", 34 * draw - 18 * give)
    p.turn("Tail", 2 * draw + 4 * give, 14 * draw).turn("Tail2", 4 * draw + 7 * give, -16 * draw).turn("Tail3", 4 * draw + 9 * give, -18 * draw + 4 * shake)


# --- Avian: a leap that ends in a landing, and a scream ----------------------------------------------------------------
def bird_slam(p, t):
    up, hit = up_down(t, .4, .47, .6, .84, 1.3)
    j = jolt(t)
    p.move("Hips", 0, 5.4 * up - 1.7 * hit + .15 * j, -.6 * up + .9 * hit).turn("Hips", -12 * up + 8 * hit)
    p.turn("Chest", -8 * up + 8 * hit + j).turn("Neck", 6 * up - 6 * hit).turn("Head", 10 * up - 8 * hit).turn("Jaw", 22 * up + 14 * hit)
    for n in p.body.legs:
        p.foot(n, (0, 5.2 * up, 1.6 * up), -22 * up, 0)
    avian.wings(p, curve(t, (.02, 0), (.32, 1), (.9, 1), (1.3, 0)), 44 * up - 6 * hit, 16 * hit)
    p.turn("Tail", -14 * up + 14 * hit).turn("Tail2", -14 * up + 16 * hit)


def bird_storm(p, t):
    draw, give, shake = pour(t)
    p.move("Hips", 0, -1.0 * draw - .2 * give, -.8 * draw + .3 * give).turn("Hips", 6 * draw - 6 * give)
    p.turn("Chest", 8 * draw - 8 * give + .7 * shake).turn("Neck", 16 * draw - 4 * give).turn("Head", 12 * draw + 8 * give + 1.2 * shake).turn("Jaw", 32 * give + 2)
    avian.wings(p, curve(t, (.3, 0), (.8, 1), (1.25, 1), (1.7, 0)), 30 * give + 1.5 * shake, -10 * give)
    p.turn("Tail", 8 * draw + 8 * give).turn("Tail2", 8 * draw + 12 * give)


# --- Crustacean --------------------------------------------------------------------------------------------------------
def pinch(p, k, open_):
    s = -1 if k == "L" else 1
    axis = (crustacean.claw(s).to_3x3() @ V((1, 0, 0))).normalized() * s
    p.set("Pinch" + k, Matrix.Rotation(math.radians(-open_), 4, axis))


def crab_slam(p, t):
    up, hit = up_down(t)
    j = jolt(t)
    p.move("Hips", 0, 1.0 * up - 1.3 * hit + .12 * j, -1.1 * up + 1.2 * hit).turn("Hips", -11 * up + 5 * hit).turn("Chest", -7 * up + 5 * hit + j)
    for s, k in SIDES:
        p.turn("Arm" + k, -42 * up - 7 * hit, -12 * up * s, 12 * up * s).turn("Claw" + k, -32 * up + 3 * hit, 5 * up * s)
        pinch(p, k, 30 * up + 4)
    p.turn("Jaw", 24 * up + 8 * hit).both("Eye", -12 * up + 12 * hit).turn("Tail", -8 * up + 8 * hit).turn("Tail2", -12 * up + 12 * hit)


def crab_storm(p, t):
    draw, give, shake = pour(t)
    p.move("Hips", 0, -1.0 * draw + .6 * give, -.7 * draw - .3 * give).turn("Hips", 3 * draw - 9 * give).turn("Chest", 4 * draw - 7 * give + .8 * shake)
    for s, k in SIDES:
        p.turn("Arm" + k, 1 * draw - 15 * give, (-14 * draw + 20 * give) * s, 10 * give * s).turn("Claw" + k, 1 * draw - 16 * give + shake, (-8 * draw + 10 * give) * s)
        pinch(p, k, 6 + 34 * give)
    p.turn("Jaw", 6 + 28 * give).both("Eye", -10 * draw + 6 * give).turn("Tail", -6 * draw + 10 * give).turn("Tail2", -8 * draw + 18 * give)


# --- Botanical ---------------------------------------------------------------------------------------------------------
def plant_slam(p, t):
    up, hit = up_down(t, .38, .44)
    j = jolt(t)
    p.move("Hips", 0, .5 * up - 1.2 * hit + .1 * j, -.9 * up + 1.2 * hit).turn("Hips", -7 * up + 9 * hit)
    p.turn("Chest", -10 * up + 21 * hit + j).turn("Neck", 5 * up - 8 * hit).turn("Head", 6 * up - 12 * hit).turn("Jaw", 26 * up + 10 * hit)
    p.both("Petal", 0, 22 * up, 14 * up)
    p.both("Arm", -118 * up - 34 * hit, 0, 14 * up).both("Claw", -30 * up - 10 * hit, 0, 0).both("Hand", -18 * up + 10 * hit)


def plant_storm(p, t):
    draw, give, shake = pour(t)
    p.move("Hips", 0, -.9 * draw - .1 * give, -.6 * draw + .2 * give).turn("Hips", 3 * draw - 3 * give).turn("Chest", 11 * draw - 9 * give + .7 * shake)
    p.turn("Neck", 8 * draw - 3 * give).turn("Head", 10 * draw + 5 * give + shake).turn("Jaw", 6 + 38 * give).both("Petal", 0, -8 * draw + 30 * give, -6 * draw + 24 * give)
    p.both("Arm", -20 * draw - 14 * give, 0, -4 * draw + 52 * give).both("Claw", -34 * draw - 24 * give + shake, 0, 18 * give).both("Hand", -24 * draw - 20 * give, 0, 14 * give)


# --- Alien ---------------------------------------------------------------------------------------------------------------
def alien_slam(p, t):
    # The whole body drops between its three legs.
    up, hit = up_down(t)
    j = jolt(t)
    p.move("Hips", 0, 1.6 * up - 3.4 * hit + .15 * j, -.3 * up + .5 * hit).turn("Hips", -4 * up + 5 * hit).turn("Head", -7 * up + 9 * hit + j).turn("Eye", 8 * up)
    p.turn("Tail", 18 * up - 24 * hit).turn("Jaw", -18 * up + 14 * hit)
    p.both("Arm", -46 * up - 12 * hit, 0, 40 * up + 10 * hit).both("Claw", -34 * up + 4 * hit, 0, 12 * up).both("Hand", -20 * up + 8 * hit)
    p.both("Whip", 36 * up - 12 * hit, 0, 40 * up + 10 * hit).both("Whip2", 30 * up - 6 * hit, 0, 26 * up + 8 * hit)


def alien_storm(p, t):
    draw, give, shake = pour(t)
    p.move("Hips", 0, -1.6 * draw + .7 * give, -.6 * draw - .2 * give).turn("Hips", 5 * draw - 5 * give).turn("Head", 9 * draw - 6 * give + .8 * shake).turn("Eye", 10 * draw + 2 * give + 2 * shake)
    p.turn("Jaw", 10 * draw - 26 * give).turn("Tail", -10 * draw + 24 * give)
    p.both("Arm", 14 * draw - 26 * give, 0, -8 * draw + 54 * give).both("Claw", -10 * draw - 18 * give + shake, 0, 24 * give).both("Hand", -10 * draw - 16 * give, 0, 12 * give)
    p.both("Whip", 10 * draw - 20 * give, 0, 46 * give).both("Whip2", 12 * draw - 34 * give + 2 * shake, 0, 30 * give)


# --- Biomechanical: its own attack fires the cannons, so that is the storm -------------------------------------------------
def machine_swipe(p, t):
    back, cut = up_down(t, .3, .37, .48, .68, 1.1)
    p.move("Hips", 0, -.5 * back - .5 * cut, -.7 * back + 1.1 * cut).turn("Hips", 2 * cut, 9 * back - 10 * cut)
    p.turn("Chest", -3 * back + 9 * cut, 17 * back - 24 * cut).turn("Head", 0, -18 * back + 22 * cut).turn("Jaw", 22 * curve(t, (.05, 0), (.3, 1), (.5, 1), (.9, 0)))
    p.turn("ArmR", 26 * back - 66 * cut, 0, 24 * back - 16 * cut).turn("ClawR", -72 * back + 6 * cut).turn("ArmL", -12 * back + 22 * cut, 0, -10 * cut).turn("ClawL", -40 * back - 30 * cut)
    p.turn("Tail", 0, -12 * back + 16 * cut).turn("Tail2", 0, -14 * back + 20 * cut)


def machine_slam(p, t):
    up, hit = up_down(t, .38, .44)
    j = jolt(t)
    p.move("Hips", 0, .4 * up - 1.9 * hit + .12 * j, -.9 * up + 1.2 * hit).turn("Hips", -7 * up + 10 * hit)
    p.turn("Chest", -13 * up + 27 * hit + j).turn("Head", 8 * up - 24 * hit).turn("Jaw", 24 * up + 8 * hit).both("Cannon", 5 * up - 7 * hit)
    p.both("Arm", -126 * up - 44 * hit, 0, 10 * up).both("Claw", -36 * up - 8 * hit)
    p.turn("Tail", 12 * up - 8 * hit).turn("Tail2", 12 * up - 10 * hit)


# Name -> what each attack of the game is. A string is the clip of the redesign.
SWIPE = dict(length=1.1, hit=.48)
SETS = {
    "Mammalian": dict(Attack=(mammal_swipe, SWIPE), Slam="Attack", Storm=(mammal_storm, STORM)),
    "Insectoid": dict(Attack="Attack", Slam=(insect_slam, SLAM), Storm=(insect_storm, STORM)),
    "Aquatic": dict(Attack="Attack", Slam=(aquatic_slam, SLAM), Storm=(aquatic_storm, STORM)),
    "Avian": dict(Attack="Attack", Slam=(bird_slam, SLAM), Storm=(bird_storm, STORM)),
    "Crustacean": dict(Attack="Attack", Slam=(crab_slam, SLAM), Storm=(crab_storm, STORM)),
    "Botanical": dict(Attack="Attack", Slam=(plant_slam, SLAM), Storm=(plant_storm, STORM)),
    "Alien": dict(Attack="Attack", Slam=(alien_slam, SLAM), Storm=(alien_storm, STORM)),
    "Biomechanical": dict(Attack=(machine_swipe, SWIPE), Slam=(machine_slam, SLAM), Storm="Attack"),
}


def game_clips(name, mod, body, stage):
    """The clips of one stage as the game wants them. A Hatchling never fights: it only rests and walks."""
    own = {c.name: c for c in mod.clips(body, stage)}
    out = [own["Idle"], own["Walk"]]
    if stage == "Hatchling":
        return out
    for as_, what in SETS[name].items():
        if isinstance(what, str):
            c = own[what]
            c.name = as_
        else:
            c = Clip(as_, what[1]["length"], what[0], loop=False, hit=what[1]["hit"], every=1)
        out.append(c)
    return out
