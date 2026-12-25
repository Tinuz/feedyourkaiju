-- The bodies of the enemies: which modelled unit stands for which kind in which area, and how it moves, aims, fires, stands
-- open and goes down. Only looks. Place, state, damage and timing come from the server, see Defense.luau.
--   Army.new(zone, kind)              a unit, or nil when its model is not in the place: DefenseView then draws blocks
--   Army.face(unit, at, to, moved)    its CFrame: a mech turns whole, a hull follows its way and its turret the target
--   Army.step(unit, dt, state)        once a frame, after the server's state is known
--   Army.loosen(model)                ready to fall apart: loose anchored parts without paint
-- The models are made with tools/army (upload.py, install.py); their joints and clips are in shared/Army/<Unit>.json.
local storage = game:GetService("ReplicatedStorage")
local Content = game:GetService("ContentProvider")
local shared = storage.FeedYourKaijuShared
local Clips = require(shared.Kaiju.Clips)
local Army = {}

-- The further from home, the heavier the army. Soldiers and aircraft: Battle/Troops and Battle/Sky.
local village = {Light = "Car", Heavy = "Tank", Relay = "Relay", Guardian = "Guardian1"}
Army.Zones = {
    Village = village,
    Town = {Light = "Car", Heavy = "Launcher", Relay = "Relay", Guardian = "Guardian2"},
    Palmshore = {Light = "Car", Heavy = "Tank", Relay = "Relay", Guardian = "Guardian2"},
    Ironhaven = {Light = "Car", Heavy = "SiegeTank", Relay = "Relay", Guardian = "Guardian2"},
    NovaPrime = {Light = "Drone", Heavy = "SiegeTank", Relay = "Relay", Guardian = "Guardian3"},
}
-- What flies, and how many studs over the street.
Army.Hover = {Drone = 8.5}
Army.Names = {Guardian1 = "Guardian MK-I", Guardian2 = "Guardian MK-II", Guardian3 = "Guardian MK-III"}
-- What the player calls it in this area.
function Army.title(zone, kind) return Army.Names[(Army.Zones[zone] or village)[kind]] or kind end

local TURN = 5
local cache = {}
local function data(name)
    local row = cache[name]
    if not row then
        local raw = require(shared.Army[name])
        row = {raw = raw, clips = Clips.load(raw.Clips)}
        cache[name] = row
    end
    return row
end
function Army.preload()
    local models = storage:FindFirstChild("ArmyModels")
    if models then task.spawn(pcall, Content.PreloadAsync, Content, {models}) end
end
-- name: of a modelled unit. Also for those without a kind, such as a soldier or a helicopter.
function Army.make(name)
    local models = storage:FindFirstChild("ArmyModels")
    local source = models and models:FindFirstChild(name)
    if not source or not shared.Army:FindFirstChild(name) then return end
    local row, m = data(name), source:Clone()
    local raw = row.raw
    local unit = {Name = name, m = m, data = raw, clips = row.clips, player = Clips.player(m, row.clips), tall = raw.Size[2], label = raw.Label,
        muzzles = {}, lamps = {}, axles = {}, speed = 0, rolled = 0}
    for _, at in m.Rig:GetDescendants() do
        if at:IsA("Attachment") and at.Name:sub(1, 6) == "Muzzle" then table.insert(unit.muzzles, at) end
    end
    if #unit.muzzles == 0 then
        local at = Instance.new("Attachment")
        at.Name, at.Parent = "Muzzle", m.Rig:FindFirstChild("Core") or m.Rig.Base
        unit.muzzles[1] = at
    end
    table.sort(unit.muzzles, function(a, b) return a.Name < b.Name end)
    -- The lamps that tell what it is up to: the core and the eyes of a mech, all lamps of the others.
    local mech = m.Rig:FindFirstChild("Chest") ~= nil
    for _, plan in raw.Meshes do
        if plan.Light and (not mech or plan.Joint == "Core" or plan.Joint == "Head") then
            local lamp = m.Body[plan.Name]
            table.insert(unit.lamps, {part = lamp, color = lamp.Color})
        end
    end
    for _, joint in raw.Joints do
        if joint.Name:sub(1, 4) == "Axle" then unit.axles[joint.Name] = raw.Parts[joint.Name].Size[2] / 2 end
    end
    unit.mech, unit.turret = mech, raw.Clips.Walk == nil and m.Rig:FindFirstChild("Turret") ~= nil
    return unit
end
function Army.new(zone, kind) return Army.make((Army.Zones[zone] or village)[kind]) end

-- color: nil for its own.
function Army.tint(unit, color)
    if unit.tinted == color then return end
    unit.tinted = color
    for _, lamp in unit.lamps do lamp.part.Color = color or lamp.color end
end

local function angle(way) return math.atan2(-way.X, -way.Z) end
local function around(a) return math.atan2(math.sin(a), math.cos(a)) end
local function toward(from, to, most) return from + math.clamp(around(to - from), -most, most) end
-- at: where it stands, to: what it looks at, way: how far it went since the last frame, dt: seconds, aiming: it is about to fire
function Army.face(unit, at, to, way, dt, aiming)
    local look = (to - at) * Vector3.new(1, 0, 1)
    look = if look.Magnitude > .1 then angle(look) else unit.yaw or 0
    local goal = look
    if not unit.mech then
        way *= Vector3.new(1, 0, 1)
        if way.Magnitude > dt * 2 then
            -- A driver backs away from danger instead of turning his tail to it.
            goal = angle(way)
            unit.back = math.abs(around(goal - look)) > 2
            if unit.back then goal += math.pi end
        elseif unit.turret or not aiming then goal = unit.yaw or look end
    end
    unit.yaw = if unit.yaw then toward(unit.yaw, goal, TURN * dt) else look
    unit.swing = if unit.turret then toward(unit.swing or 0, around(look - unit.yaw), TURN * 1.4 * dt) else 0
    return CFrame.new(at) * CFrame.Angles(0, unit.yaw, 0)
end

-- state: Aim, Recover or anything else. left: seconds until it fires. moved: studs it went in dt.
function Army.step(unit, dt, state, left, punching, moved)
    local player, clips = unit.player, unit.clips
    unit.speed += (moved / math.max(dt, .001) - unit.speed) * math.min(1, dt * 7)
    local now = player.Clip and player.Clip.Name
    local function go(name, fade)
        if now == name then return end
        player:play(name, fade or .2)
        now = name
    end
    if state ~= unit.state then
        unit.state = state
        if state == "Aim" then
            local name = if unit.mech then (if punching then "Punch" else "Shot") else "Attack"
            if clips[name] then
                -- Its blow falls when the server says so, however late the message came.
                player:play(name, .15)
                now = name
                player.Time, player.Rate = math.max(0, clips[name].Hit - left), 1
                unit.act = name
            end
        end
    end
    if unit.act and (player.Time >= player.Clip.Length or state ~= "Aim" and state ~= "Recover") then unit.act = nil end
    if not unit.act then
        if unit.mech then
            if state == "Recover" then
                go("Stagger", .3)
                player.Rate = 1
            elseif unit.speed > 1 then
                local walk, run = clips.Walk.Speed, clips.Run.Speed
                local name = if math.abs(unit.speed - walk) < math.abs(unit.speed - run) then "Walk" else "Run"
                go(name, .25)
                player.Rate = math.clamp(unit.speed / clips[name].Speed, .5, 1.7)
            else
                go("Idle", .3)
                player.Rate = 1
            end
        elseif clips.Idle then go("Idle", .3)
        elseif now then player.Clip = nil end
    end
    if player.Clip then player:step(dt)
    else for _, motor in player.Motors do motor.Transform = CFrame.identity end end
    -- What no clip knows: wheels that roll and a turret that follows its target.
    unit.rolled += if unit.back then -moved else moved
    for name, radius in unit.axles do
        local motor = player.Motors[name]
        motor.Transform *= CFrame.Angles(unit.rolled / radius % (math.pi * 2), 0, 0)
    end
    if unit.turret then
        local motor = player.Motors.Turret
        motor.Transform = CFrame.Angles(0, unit.swing or 0, 0) * motor.Transform
    end
end

function Army.loosen(m)
    local place = m:GetPivot()
    for _, mesh in m.Body:GetChildren() do
        for _, x in mesh:GetChildren() do if x:IsA("WeldConstraint") then x:Destroy() end end
        mesh.Anchored, mesh.TextureID = true, ""
    end
    m.Rig:Destroy()
    m.WorldPivot = place
end

return Army
