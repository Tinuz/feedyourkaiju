-- What must also go well: losing, dying and leaving while the world loads. Every time the player has to be home with a
-- working camera, no world left behind and able to attack again.  play.py @edges
local bad = 0
local running
remote.OnClientEvent:Connect(function(op, id) if op == "Pose" then running = id end end)
local function alive()
    local h = p.Character and p.Character:FindFirstChildOfClass("Humanoid")
    return h and h.Health > 0 and p.Character:FindFirstChild("HumanoidRootPart")
end
local function home(what, want)
    local t = os.clock()
    while (not over or workspace:FindFirstChild("Raid") or not alive()) and os.clock() - t < 14 do RS.Heartbeat:Wait() end
    task.wait(1.5)
    local cam = workspace.CurrentCamera
    local root = p.Character and p.Character:FindFirstChild("HumanoidRootPart")
    local rows = {
        {"ended as " .. want, over == want}, {"camera follows the player", cam.CameraType == Enum.CameraType.Custom},
        {"no world left", workspace:FindFirstChild("Raid") == nil}, {"not deployed", not p:GetAttribute("Deployed")},
        {"alive and can walk", alive() and not root.Anchored}, {"gravity", math.abs(workspace.Gravity - 196.2) < 1},
        {"light of the island", math.abs(game.Lighting.ClockTime - 15.3) < .1},
    }
    local missed = {}
    for _, row in rows do if not row[2] then table.insert(missed, row[1]) end end
    if #missed > 0 then bad += 1 end
    say("%s  %s: %s%s", #missed == 0 and "PASS" or "FAIL", what, tostring(over), #missed > 0 and "   wrong: " .. table.concat(missed, ", ") or "")
end
local function deploy(zone)
    over = nil
    local old = B.Current
    remote:FireServer("Deploy", 0, zone, {threat = 1, fighter = "Current"})
    return function()
        local t = os.clock()
        while (B.Current == old or not B.Current.world.Parent) and os.clock() - t < 25 do RS.Heartbeat:Wait() end
        return B.Current ~= old and B.Current
    end
end
-- 1. Loses: a weak body that stands still.
body("Voltide 1 .8", 6)
foes("Light,Heavy")
local s = deploy("Village")()
home("beaten by the army", "Defeated")
foes(nil)
-- 2. The character dies in the middle of a round.
body("Voltide 2 1", 4000)
s = deploy("Town")()
task.wait(3)
p.Character.Humanoid.Health = 0
home("character dies in a round", "Defeated")
-- 3. The character dies while the world still loads.
local wait = deploy("Ironhaven")
task.wait(.12)
p.Character.Humanoid.Health = 0
home("character dies while loading", "Defeated")
-- 4. Attacks again at once.
s = deploy("NovaPrime")()
if s then
    -- The server takes no orders before the client has reported the world: wait for its first message.
    local t = os.clock()
    while (running ~= s.id or s.film) and os.clock() - t < 25 do RS.Heartbeat:Wait() end
    remote:FireServer("FxQuiet", 0, true)
    task.wait(1)
    remote:FireServer("Return", s.id)
end
home("attacks again and goes home", "Extracted")
remote:FireServer("FxQuiet", 0, false)
body(nil)
say(bad == 0 and "ALL PASS" or bad .. " FAILED")
