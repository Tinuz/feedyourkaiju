-- One local manager for everything that moves around the facility. Three layers stay apart:
--   World          the shared horizon, drawn once per client
--   Dress          stones, plants, foam and equipment on what the server built
--   Nature, Cast   cosmetic motion, one step per frame with one shared clock and one wind
--   gameplay       lives on the server; this code only reads its signals and never writes them
-- The clock stands still while the player fights, so the island goes on where it was.
local Run = game:GetService("RunService")
local Gui = game:GetService("GuiService")
local Input = game:GetService("UserInputService")
local player = game.Players.LocalPlayer
local shared = game.ReplicatedStorage:WaitForChild("FeedYourKaijuShared")
local Layout = require(shared:WaitForChild("Layout"))
local MyPlot = require(script.Parent.MyPlot)
local Attention = require(script.Parent.Attention)
local Now = require(script.Parent.Reveal.Now)
local World = require(script.World)
local Nature = require(script.Nature)
local Cast = require(script.Cast)
local Dress = require(script.Dress)
local Sound = require(script.Sound)

-- Seconds between two moments, {shortest, longest}. Starting values; change them freely.
local Pace = {
    Gust = {3, 8},
    Drone = {10, 25},
    Skiff = {25, 55},
    Gulls = {25, 55},
    Crater = {90, 180},
    Glance = {12, 26},
}
-- The first moments after arriving, so nobody waits long for a sign of life.
local First = {Gust = {1, 2}, Drone = {7, 12}, Skiff = {14, 22}, Gulls = {28, 40}, Crater = {90, 180}, Glance = {15, 20}}
-- One wind for the whole archipelago, in world coordinates. Every plot feels it from its own side.
local WORLDWIND = Vector3.new(.707, 0, -.707)
local GUST_SPEED, GAP = 45, 4

local started
return function(plot, kaiju)
    if started then return started end
    game.ReplicatedStorage:WaitForChild("FacilityArt", 10)
    local origin = plot:GetAttribute("Origin")
    local folder, refs = World.build(origin)
    local rng = Random.new()
    local parts, frames, n = {}, {}, 0
    local connections = {}
    local gusts = {}
    local WIND = origin:VectorToObjectSpace(WORLDWIND)
    local ctx = {
        plot = plot, origin = origin, folder = folder, refs = refs, rng = rng, Wind = WIND, WorldWind = WORLDWIND, coast = plot:GetAttribute("Coast"),
        t = 0, tide = 0, pulse = 0, level = 1, calm = 1, eye = Vector3.zero, camera = Vector3.zero, look = Vector3.zAxis, view = Vector3.zAxis,
    }
    function ctx.keep(connection) table.insert(connections, connection) end
    function ctx.modules() return MyPlot.folder(plot, "Modules") end
    -- Queue a plot-local position for this frame.
    function ctx.set(part, at)
        n += 1
        parts[n], frames[n] = part, origin * at
    end
    -- The same for something that belongs to the shared world.
    function ctx.put(part, at)
        n += 1
        parts[n], frames[n] = part, at
    end
    -- Strength of the wind at a plot-local point: gusts travel over the island with the wind.
    function ctx.gust(point)
        local sum = 0
        for _, g in gusts do
            local u = (ctx.t - g.start - (point:Dot(WIND) + 170) / GUST_SPEED) / g.long
            if u > 0 and u < 1 then sum += g.power * math.sin(math.pi * u ^ .7) end
        end
        return math.min(sum, 1.2)
    end
    -- Plot-local position of the player's Kaiju, or nil.
    function ctx.kaiju()
        local _, at = kaiju()
        return at and origin:PointToObjectSpace(at)
    end

    local nature, cast, dress = Nature(ctx), Cast(ctx), Dress(ctx)
    local sound = Sound(ctx)

    local due = {}
    local function plan(name, range) due[name] = ctx.t + rng:NextNumber(range[1], range[2]) end
    for name, range in First do plan(name, range) end
    -- Hatching, the mech and evolution own the screen: no crater, no new visitors, softer sound.
    local quiet = 0
    ctx.keep(plot:GetAttributeChangedSignal("Stage"):Connect(function()
        quiet = ctx.t + 12
        if plot:GetAttribute("Stage") == 2 then cast.hatched() end
    end))
    local function busy() return plot:GetAttribute("Duel") ~= nil or ctx.t < quiet end
    local function leaving()
        local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
        if not root or (plot:GetAttribute("Stage") or 1) < 3 then return false end
        return (origin:PointToObjectSpace(root.Position) - Layout.Pads.Deploy).Magnitude < 15
    end

    -- Starts at most one new moment at a time, with room between two of them.
    local free, flare, waved = 0, nil, false
    local function direct(t)
        if t > due.Gust then
            table.insert(gusts, {start = t, long = rng:NextNumber(1.6, 3), power = rng:NextNumber(.55, 1)})
            if t - gusts[1].start > 14 then table.remove(gusts, 1) end
            plan("Gust", Pace.Gust)
        end
        local going = leaving()
        if going and not waved and not busy() and cast.launch("City") then waved = true end
        if not going then waved = false end
        if flare then
            -- Glow first, then smoke and birds, the low sound last.
            local u = t - flare.start
            ctx.pulse = math.clamp(u / 1.6, 0, 1) * (1 - math.clamp((u - 2.6) / 5, 0, 1)) * ctx.calm
            if u > 1.1 and not flare.birds then flare.birds = true if ctx.level < 3 then cast.gulls(true) end end
            if u > 1.9 and not flare.sound then flare.sound = true sound.rumble() end
            if u > 8 then flare, ctx.pulse = nil, 0 plan("Crater", Pace.Crater) end
        end
        if t < free or busy() or going then return end
        if t > due.Crater then
            if cast.flying() or cast.gliding() then return end
            flare = {start = t}
            due.Crater, free = math.huge, t + 9
        elseif t > due.Drone and not cast.flying() then
            cast.launch(rng:NextNumber() < .5 and "Falls" or "Quay")
            due.Drone, free = math.huge, t + GAP
        elseif t > due.Skiff and not cast.sailing() then
            cast.sail()
            due.Skiff, free = math.huge, t + GAP
        elseif t > due.Gulls and not cast.gliding() then
            if ctx.level < 3 then cast.gulls() end
            due.Gulls, free = math.huge, t + GAP
        end
        -- The pause counts from the end of a moment.
        if due.Drone == math.huge and not cast.flying() then plan("Drone", Pace.Drone) end
        if due.Skiff == math.huge and not cast.sailing() then plan("Skiff", Pace.Skiff) end
        if due.Gulls == math.huge and not cast.gliding() then plan("Gulls", Pace.Gulls) end
    end

    -- Voltide may glance at the drone or the water while nobody feeds him.
    local glance
    Attention.Plot = plot
    local function attend(t)
        if t > due.Glance then
            local boat = ctx.sailor and origin:PointToObjectSpace(ctx.sailor)
            local view = ctx.drone or boat and boat.Magnitude < 330 and boat or Vector3.new(rng:NextNumber(-60, 20), 0, 110)
            glance = {point = view, ends = t + rng:NextNumber(2.2, 3.6), drone = ctx.drone ~= nil}
            plan("Glance", Pace.Glance)
        end
        if glance and (t > glance.ends or busy()) then glance = nil end
        Attention.Point = glance and origin:PointToWorldSpace(glance.drone and ctx.drone or glance.point) or nil
    end

    -- Detail follows the device: touch starts one step lower, and a device that cannot keep up gives
    -- up fish, birds, crests and far leaves first. Crater, falls, coast and city always stay.
    local best = Input.TouchEnabled and not Input.MouseEnabled and 2 or 1
    local slow, fast, checked, retries = 0, 0, 0, 1
    ctx.level = best
    local function adapt(dt)
        local quality = UserSettings():GetService("UserGameSettings").SavedQualityLevel.Value
        if quality > 0 then ctx.level = if quality <= 3 then 3 elseif quality <= 6 then 2 else 1 return end
        checked += dt
        if dt > 1 / 28 then slow += dt elseif dt < 1 / 50 then fast += dt end
        if checked < 6 then return end
        if slow > 3 then ctx.level = math.min(3, ctx.level + 1)
        elseif fast > 5.9 and ctx.level > best and retries > 0 then
            -- One second chance, so the detail never flickers on and off.
            retries -= 1
            ctx.level -= 1
        end
        slow, fast, checked = 0, 0, 0
    end

    local function rest()
        folder.Parent = nil
        dress.rest()
        sound.pause()
        cast.land()
        Attention.Point = nil
    end
    local away = false
    ctx.keep(Run.PreRender:Connect(function(dt)
        local deployed = player:GetAttribute("Deployed") == true
        if deployed ~= away then
            away = deployed
            if away then rest() else
                folder.Parent = workspace
                dress.back()
                sound.resume()
                quiet = ctx.t + 3
            end
        end
        if away then return end
        debug.profilebegin("Island")
        dt = math.min(dt, .1)
        adapt(dt)
        ctx.t += dt
        local t = ctx.t
        local camera = workspace.CurrentCamera.CFrame
        ctx.camera, ctx.view = camera.Position, camera.LookVector
        ctx.eye, ctx.look = origin:PointToObjectSpace(camera.Position), origin:VectorToObjectSpace(camera.LookVector)
        ctx.calm = Gui.ReducedMotionEnabled and .35 or 1
        ctx.tide = .14 * math.sin(t * .55)
        n = 0
        direct(t)
        nature(t, dt)
        cast.step(t, dt)
        dress.step(t)
        attend(t)
        for i = #parts, n + 1, -1 do parts[i], frames[i] = nil, nil end
        if n > 0 then workspace:BulkMoveTo(parts, frames, Enum.BulkMoveMode.FireCFrameChanged) end
        sound.step(dt, if Now.Plot == plot then Now.Hush elseif busy() then .4 else 1)
        debug.profileend()
    end))

    started = {ctx = ctx, cast = cast, dress = dress, due = due}
    -- A reveal may ask the island to answer: a blast of wind, birds that flee, the crater that lights up.
    function started.react(what)
        if what == "Gust" then table.insert(gusts, {start = ctx.t - 3.4, long = 2.2, power = 1.2})
        elseif what == "Gulls" then if ctx.level < 3 and not cast.gliding() then cast.gulls(true) end
        elseif what == "Crater" and not flare then flare = {start = ctx.t, birds = true, sound = true} end
    end
    -- Leaves nothing behind: used when the client is torn down and by tests.
    function started.destroy()
        for _, connection in connections do connection:Disconnect() end
        dress.destroy()
        folder:Destroy()
        Attention.Plot, Attention.Point, started = nil, nil, nil
    end
    return started
end
