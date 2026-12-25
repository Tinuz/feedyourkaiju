"""The playing bot of design/Core-Loop in a running playtest. Use a test save: workspace attribute ProgressTest.

  python tools/studio/bot.py start [BotMinutes=12 BotLaps=1 BotSkill=typical BotRest=330 BotSeeds=Thermal,Mix]
  python tools/studio/bot.py log          what it did so far; ends with DONE once it has stopped
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from studio import ROOT, Studio, quote  # noqa: E402

DIR = os.path.join(ROOT, "design", "Core-Loop")


def main(a):
    s = Studio()
    if a[:1] == ["log"]:
        print(s.lua('local p=game.Players.LocalPlayer return (p:GetAttribute("BotLog") or "no bot")..(if p:GetAttribute("BotDone") then "\\nDONE" else "")', "Client"))
        return
    if a[:1] != ["start"]:
        raise SystemExit(__doc__)
    if not s.lua('return workspace:GetAttribute("ProgressTest") or ""', "Client").strip().strip('"'):
        raise SystemExit("Set ProgressTest first: this bot spends what the save holds.")
    lines = ['local p=game.Players.LocalPlayer p:SetAttribute("BotDone",nil) p:SetAttribute("BotLog","")']
    for pair in a[1:]:
        key, value = pair.split("=", 1)
        if not key.startswith("Bot"):
            raise SystemExit("unknown setting " + key)
        number = value.replace(".", "", 1).isdigit()
        lines.append("p:SetAttribute(%s,%s)" % (quote(key), value if number else quote(value)))
    for name, kind, file in (("_Fight", "ModuleScript", "Fight.luau"), ("_Bot", "LocalScript", "Player.luau")):
        source = open(os.path.join(DIR, file), encoding="utf-8").read()
        lines.append("do local o=p.PlayerScripts:FindFirstChild(%s) if o then o:Destroy() end local m=Instance.new(%s) m.Name=%s m.Source=%s m.Parent=p.PlayerScripts end"
                     % (quote(name), quote(kind), quote(name), quote(source)))
    s.lua("\n".join(lines) + '\nreturn "started"', "Client")
    print("started")


if __name__ == "__main__":
    main(sys.argv[1:])
