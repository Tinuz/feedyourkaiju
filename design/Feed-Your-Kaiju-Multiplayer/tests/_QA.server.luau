-- TEMPORARY test hook, never saved with the game. Lets tests on the server read the real sessions.
local Run = game:GetService("RunService")
if not Run:IsStudio() or not workspace:GetAttribute("ProgressTest") then return end
local src, shared = script.Parent, game.ReplicatedStorage.FeedYourKaijuShared
local Plots, Profile, Layout = require(src.Plots), require(src.Profile), require(shared.Layout)
local P, F = require(shared.Progression), require(shared.FeedingConfig)
local agent = Instance.new("RemoteFunction")
agent.Name = "QAAgent"
agent.Parent = game.ReplicatedStorage
local errors = {}
game:GetService("LogService").MessageOut:Connect(function(text, kind)
    if kind == Enum.MessageType.MessageError or kind == Enum.MessageType.MessageWarning then table.insert(errors, text:sub(1, 300)) end
end)
local function names(list) local n = {} for _, x in list do table.insert(n, type(x) == "string" and x or x.Name) end return table.concat(n, ",") end
local function who(name) return assert(game.Players:FindFirstChild(name), "no player " .. name) end
local api = {}
function api.session(name)
    local s = Profile.active[who(name)]
    if not s then return "no session" end
    local cargo = {}
    for _, k in F.Cargo do table.insert(cargo, k:sub(1, 2) .. s.cargo[k]) end
    return ("slot %d occ %d stage %d xp %d rc %d f%d p%d %s%s cargo %s mat[%s] in[%s] stock[%s] element %s raid %s"):format(s.place.slot, s.place.id, s.stage, s.xp, s.balance, s.field, s.tier,
        s.speed and "S" or "-", s.storage and "T" or "-", table.concat(cargo, " "), names(s.materials), names(s.input), names(s.stock), tostring(s.element), tostring(who(name):GetAttribute("Deployed") == true))
end
function api.dump()
    local out = {}
    for n, slot in Plots.slots do
        local place = slot.place
        local tiers = {}
        if place then for k, t in place.tiers do table.insert(tiers, k:sub(1, 3) .. t) end table.sort(tiers) end
        local parts = 0
        if place and place.model then for _, d in place.model:GetDescendants() do if d:IsA("BasePart") then parts += 1 end end end
        table.insert(out, ("SLOT %d %s owner %s occ %s wild %s model %d parts [%s]"):format(n, slot.state:GetAttribute("Coast"), tostring(slot.state:GetAttribute("OwnerId")), tostring(slot.state:GetAttribute("Occupancy")),
            tostring(slot.wild.Parent ~= nil), parts, table.concat(tiers, " ")))
        if place and place.player.Parent then table.insert(out, "   " .. place.player.Name .. ": " .. api.session(place.player.Name)) end
    end
    local models = {}
    for _, m in workspace.Facilities:GetChildren() do table.insert(models, m.Name) end
    table.insert(out, "Facilities: " .. table.concat(models, " "))
    return table.concat(out, "\n")
end
-- Puts a character on a pad of an island. Slot nil: the own island.
function api.at(name, pad, slot)
    local player = who(name)
    local origin = Layout.slot(slot or Plots.of(player).slot)
    local point = typeof(pad) == "Vector3" and pad or Layout.Pads[pad]
    player.Character:PivotTo(origin * CFrame.new(point + Vector3.new(0, 3.2, 0)))
    player.Character.HumanoidRootPart.AssemblyLinearVelocity = Vector3.zero
    task.wait(.25)
end
function api.fire(name, slot, ...) agent:InvokeClient(who(name), "fire", slot or Plots.of(who(name)).slot, ...) task.wait(.3) end
function api.raid(name, ...) agent:InvokeClient(who(name), "raid", ...) end
function api.heard(name) return agent:InvokeClient(who(name), "heard") end
function api.fight(name, ...) return agent:InvokeClient(who(name), "fight", ...) end
function api.escape(name, seconds, stay) return agent:InvokeClient(who(name), "escape", seconds, stay) end
function api.round(name) return agent:InvokeClient(who(name), "round") end
function api.count(name) return agent:InvokeClient(who(name), "count") end
function api.drawn(name, seconds) return agent:InvokeClient(who(name), "drawn", seconds) end
function api.camera(name) return agent:InvokeClient(who(name), "camera") end
function api.problems(name) return agent:InvokeClient(who(name), "problems") end
function api.sample(name) return agent:InvokeClient(who(name), "sample") end
function api.trace(name) return agent:InvokeClient(who(name), "trace") end
function api.forms(name) return agent:InvokeClient(who(name), "forms") end
-- What a client can read about an island: its public state, and for its owner also the private part.
function api.sees(name, slot, key) return agent:InvokeClient(who(name), "sees", slot, key) end
function api.looks(name) return agent:InvokeClient(who(name), "looks") end
function api.cams(name) return agent:InvokeClient(who(name), "cams") end
function api.leave(name) agent:InvokeClient(who(name), "leave") end
function api.look(name) return agent:InvokeClient(who(name), "look") end
function api.bot(name, xp, minutes) agent:InvokeClient(who(name), "bot", xp, minutes) end
function api.botlog(name) return agent:InvokeClient(who(name), "botlog") end
function api.use(name, pad, ...) api.at(name, pad) api.fire(name, nil, pad, ...) end
function api.errors() return table.concat(errors, "\n") end
function api.checks() return require(src._Checks) end
function api.stats(xp, stage) return P.stats(xp, stage) end
function api.active() local n = 0 for _ in Profile.active do n += 1 end return n end
local bridge = Instance.new("BindableFunction")
bridge.Name = "QA"
bridge.OnInvoke = function(name, ...) return api[name](...) end
bridge.Parent = game.ServerStorage

-- A test started with the name of a scene plays it by itself and hands the report back to Edit.
local Service = game:GetService("StudioTestService")
local scene = Service:GetTestArgs()
if type(scene) == "string" and scene ~= "mp" and scene ~= "" then
    api.entry = require(src.Facility).entry
    api.P, api.Plots, api.Profile, api.Layout, api.F = P, Plots, Profile, Layout, F
    local lines, failed, begun = {}, 0, os.clock()
    function api.say(text) -- also in the log of the test server, to follow a scene that is still running
        local line = ("%6.1f  %s"):format(os.clock() - begun, text)
        table.insert(lines, line)
        print("[Scene] " .. line)
    end
    function api.expect(ok, text) if not ok then failed += 1 end api.say((ok and "PASS  " or "FAIL  ") .. text) end
    function api.wait(seconds, fn) local limit = os.clock() + seconds repeat if fn() then return true end task.wait(.05) until os.clock() > limit return false end
    task.spawn(function()
        local ok, message = xpcall(function()
            assert(api.wait(90, function()
                local n = 0
                for _, p in game.Players:GetPlayers() do if p.Character and p:GetAttribute("Slot") and Profile.active[p] and p.Character:FindFirstChild("HumanoidRootPart") then n += 1 end end
                return n >= 4
            end), "four players did not get ready")
            task.wait(4)
            api.say("four players ready")
            require(src._Scenes)[scene](api)
        end, debug.traceback)
        if not ok then failed += 1 api.say("ERROR " .. tostring(message)) end
        api.say("SERVER LOG: " .. api.errors())
        api.say(failed == 0 and "SCENE PASSED" or failed .. " FAILED")
        Service:EndTest(table.concat(lines, "\n"))
    end)
end
