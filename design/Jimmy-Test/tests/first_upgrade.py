"""First Kaiju up to Adult, on paper: what does the first upgrade do for the player?

Plays the loop of the arrows (field -> hopper -> rack -> deck) with the real distances and the rules of
FeedingConfig. Assumptions, not game rules: walking 16 studs/s in a straight line, and a pause for every tap.
Run: python first_upgrade.py
"""
import math, random, statistics

SUPPLY, COLLECT, FEED, CONSOLE = (-78, 7), (-49.5, 14), (-40.5, 14), (-64, 25)
CROPS = [(-81, -9.5), (-73, -9.5), (-65, -9.5), (-81, -17.5), (-73, -17.5), (-65, -17.5)]
RESPAWN, REACH, SPEED, FEEDING = 13, 3.9, 16, .74
XP, CREDITS, ADULT = 10, 5, 480


def play(rule, tap, load, seed):
    """rule: prices, press times and the first bite. tap: seconds per button. load: plants per trip."""
    rng = random.Random(seed)
    now, at, log = 0.0, FEED, {}
    ripe = [0.0] * 6
    hopper, rack, hands, food, done = 0, 0, 0, 0, None
    xp, rc = rule["first"], CREDITS if rule["first"] else 0
    have, waited, meals = {"Speed": False, "Storage": False}, 0.0, 0

    def press():
        return rule["turbo"] if have["Speed"] else rule["press"]

    def room():
        return (12, 10) if not have["Storage"] else (22, 20)

    def wait(seconds):
        nonlocal now, hopper, rack, done
        end = now + seconds
        while True:
            if done is None:
                if hopper and rack < room()[1]:
                    hopper -= 1
                    done = now + press()
                else:
                    break
            if done > end:
                break
            now, done, rack = done, None, rack + 1
        now = end

    def walk(to):
        nonlocal at
        wait(math.dist(at, to) / SPEED)
        at = to

    def button():
        wait(tap * rng.uniform(.8, 1.2))

    while xp < ADULT:
        for name in rule["order"]:
            if not have[name] and rc >= rule["cost"][name] and not food:
                walk(CONSOLE); button()
                have[name], rc = True, rc - rule["cost"][name]
                log[name] = now
        while hands < load and hopper + hands < room()[0]:
            slot = min(range(6), key=lambda i: max(0, ripe[i] - now) * SPEED + math.dist(at, CROPS[i]))
            spot = CROPS[slot]
            walk(spot)
            if ripe[slot] > now:
                wait(ripe[slot] - now)
            ripe[slot], hands = now + RESPAWN, hands + 1
        walk(SUPPLY); button()
        hopper, hands = hopper + hands, 0
        walk(COLLECT)
        # The arrows keep the player at the rack until the hopper is empty.
        while hopper or done is not None or rack:
            if not rack:
                left = (done or now) - now
                waited += left
                wait(left + .001)
                continue
            button()
            food, rack = min(10, rack), rack - min(10, rack)
            walk(FEED); button()
            for _ in range(food):
                wait(FEEDING)
                xp, rc, meals = xp + XP, rc + CREDITS, meals + 1
                if xp >= 100: log.setdefault("Habitat", now)
            food = 0
            if xp >= ADULT: break
            walk(COLLECT)
    log["Adult"], log["Waiting"] = now, waited / now * 100
    return log


OLD = {"press": 2.8, "turbo": 2.45, "first": 0, "cost": {"Storage": 100, "Speed": 200}, "order": ["Storage", "Speed"]}
NEW = {"press": 2.8, "turbo": 1.6, "first": 48, "cost": {"Speed": 100, "Storage": 200}, "order": ["Speed", "Storage"]}
print("seconds after the first plant trip starts, average of 40 rounds; waiting = share of the time at an empty rack")
for name, tap in {"quick hands": .4, "Jimmy": 1.1}.items():
    for load in (3, 6):
        for label, rule in {"old": OLD, "new": NEW, "new, 2.0 s": {**NEW, "turbo": 2.0}, "new, 1.3 s": {**NEW, "turbo": 1.3}}.items():
            runs = [play(rule, tap, load, seed) for seed in range(40)]
            text = "  ".join(f"{k} {statistics.mean(r[k] for r in runs):5.0f}" for k in ("Habitat", "Speed", "Storage", "Adult", "Waiting") if k in runs[0])
            print(f"{name:12} {load} plants  {label:11} {text}%")
print("one trip, from the full hopper to the last meal on the rack:")
for n in (3, 6):
    print(f"  {n} plants: {n * 2.8:.1f} s before, old Turbo {n * 2.45:.1f} s, new Turbo {n * 1.6:.1f} s")
