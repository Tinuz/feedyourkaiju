#!/usr/bin/env python3
"""Plays the films of a species in a running playtest, frame by frame and on this screen only: hatching, growing up, evolving.
Prints every fault, and per shot where the head and the body stand in the picture (x and y from -1 to 1; outside that it is cut off).
Saves one picture per shot when a folder is given. Nothing is saved in the game: the species is only changed on this client.

  STUDIO_ID=... python3 tools/kaiju-species/films.py SPECIES LOOK STAGE [FOLDER]       STAGE 2 hatching, 3 adult, 4 evolved
  LOOK is strain and finish together: Tide/Wild, Magma/Glowing. A strain alone does not start the film.
"""
import os, sys
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "studio"))
import studio

RUN_HEAD = r'''
local client, shared = game.ReplicatedStorage.FeedYourKaijuClient, game.ReplicatedStorage.FeedYourKaijuShared
local Reveal, Bodies = require(client.Reveal), require(client.Bodies)
local p = game.Players.LocalPlayer
local plot = game.ReplicatedStorage.FacilityPlots["Plot_" .. p:GetAttribute("Slot")]
local STAGE, LOOK, KEEP = <STAGE>, "<LOOK>", <KEEP>
plot:SetAttribute("Species", "<SPECIES>")
local body = Bodies.of("<SPECIES>")
'''
RUN = r'''
-- A new form starts at its smallest size and comes from the largest size of the one before.
local errs = {}
local log = game:GetService("LogService").MessageOut:Connect(function(m, t) if t == Enum.MessageType.MessageError or m:find("^Reveal") then table.insert(errs, m:sub(1, 300)) end end)
local form, before = body.Stages[STAGE], STAGE > 2 and body.Stages[STAGE - 1]
Reveal.Freeze = 0
Reveal.play(STAGE, {look = LOOK, short = false, rarity = "Epic", height = form.Height * form.Min, before = before and before.Height * before.Max or nil, oldLook = LOOK, generation = 2})
for _ = 1, 8 do task.wait() end
local r = Reveal.now()
if not r or not r.seq then log:Disconnect() Reveal.Freeze = nil return "did not start " .. table.concat(errs, " / ") end
local seq, most, t, out = r.seq, 0, 0, {}
while t < seq.length do
    Reveal.Freeze = t
    task.wait()
    if Reveal.now() ~= r then table.insert(out, ("ENDED at %.2f"):format(t)) break end
    most = math.max(most, r.parts or 0)
    t += .11
end
table.insert(out, ("%s %s stage %d: %.1f s, %d shots, most parts %d"):format("<SPECIES>", LOOK, STAGE, seq.length, #seq.shots, most))
if Reveal.now() == r then for i, shot in seq.shots do
    Reveal.Freeze = shot.from + (shot.to - shot.from) * .6
    for _ = 1, 3 do task.wait() end
    if Reveal.now() ~= r then break end
    local at, fov = r.rig.look(r.t)
    local tan, list = math.tan(math.rad(fov / 2)), {}
    for _, joint in {"Head", "Chest", "Base"} do
        local part = seq.main and seq.main.rig:FindFirstChild(joint)
        if part then
            local q = at:PointToObjectSpace(part.Position)
            table.insert(list, q.Z >= 0 and joint .. " behind" or ("%s %.2f,%.2f"):format(joint, q.X / -q.Z / tan / 1.78, q.Y / -q.Z / tan))
        end
    end
    table.insert(out, ("  %d  %.1f-%.1f  %s"):format(i, shot.from, shot.to, table.concat(list, "  ")))
end end
log:Disconnect()
for _, e in errs do table.insert(out, "FAULT " .. e) end
-- The black cover fades in a thread of this script: ending too soon would leave it over the picture.
if not KEEP then Reveal.Freeze = nil Reveal.stop() task.wait(.6) end
return table.concat(out, "\n")
'''
HOLD = r'''
local Reveal = require(game.ReplicatedStorage.FeedYourKaijuClient.Reveal)
local r = Reveal.now()
if not r then return "over" end
local shot = r.seq.shots[%d]
if not shot then return "none" end
Reveal.Freeze = shot.from + (shot.to - shot.from) * .6
for _ = 1, 6 do task.wait() end
return "held"
'''
END = r'''
local Reveal = require(game.ReplicatedStorage.FeedYourKaijuClient.Reveal)
Reveal.Freeze = nil Reveal.stop()
task.wait(.6)
for _, g in game.Players.LocalPlayer.PlayerGui:GetChildren() do if g.Name == "Reveal" then return "a film screen stayed behind" end end
return "done"
'''

def main():
    a = sys.argv[1:]
    if len(a) < 3: print(__doc__); return
    species, look, stage, folder = a[0], a[1], int(a[2]), a[3] if len(a) > 3 else None
    code = RUN_HEAD + RUN
    for key, value in {"SPECIES": species, "LOOK": look, "STAGE": str(stage), "KEEP": "true" if folder else "false"}.items():
        code = code.replace("<" + key + ">", value)
    s = studio.Studio()
    print(s.game(code, "Client"))
    if folder:
        os.makedirs(folder, exist_ok=True)
        for i in range(1, 30):
            if "held" not in s.game(HOLD % i, "Client"): break
            s.shot(os.path.join(folder, f"{species}_{stage}_{i:02d}.jpg"), "Client")
        end = s.game(END, "Client")
        if "done" not in end: print("FAULT " + end)

main()
