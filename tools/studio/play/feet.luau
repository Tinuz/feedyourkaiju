-- Do the feet of the Kaiju slide in the running game? For play.py: feet(zone, "Voltide 1 1", seconds). Walks straight on, then
-- aims elsewhere than it goes, then attacks while it walks, and measures how fast a foot that stands moves over the ground.
-- Needs the limbs of the species in Motion/<species>/Body (Voltide has them).
local function feet(zone, name, long)
    body(name, 4000)
    remote:FireServer("FxQuiet", 0, true)
    over = nil
    local old, t0 = B.Current, os.clock()
    remote:FireServer("Deploy", 0, zone, {threat = 1, fighter = "Current"})
    while (B.Current == old or not B.Current.world.Parent) and os.clock() - t0 < 30 do RS.Heartbeat:Wait() end
    local s = B.Current
    if s == old then return say("%s %s: no round", zone, name) end
    while s.film do RS.Heartbeat:Wait() end
    local species, form = name:match("(%a+) (%d)")
    local limbs = require(shared.Kaiju.Motion[species].Body)[({"Adult", "Evolved"})[tonumber(form)]].Limbs
    local scale, flat = s.form.Scale, Vector3.new(1, 0, 1)
    local tips = {}
    for n, limb in limbs do
        local at, tip = Vector3.new(table.unpack(limb.At[#limb.At])), Vector3.new(table.unpack(limb.Tip))
        tips[n] = {Part = s.actor.Rig[limb.Chain[#limb.Chain]], Off = (tip - at) * scale, Rest = (if limb.Chain[3] then tip.Y else 0) * scale}
    end
    -- One part of the walk. aim: how far it looks away from where it goes, in degrees. hit: attacks as well.
    -- Up and down the road it starts on, so nothing stands in its way.
    local road, turnabout = s.arena.Yaw, false
    local function part(label, seconds, aim, hit)
        local began, steps, frames, off, before, n = os.clock(), 0, 0, {}, {}, 0
        local first, metres, last = s.pos, 0, s.pos
        local heading, turn, amount, least = road + (if turnabout then math.pi else 0), 0, 0, 1
        turnabout = not turnabout
        local facing = s.yaw
        while os.clock() - began < seconds do
            -- A turn when something blocks the road.
            local dir = CFrame.Angles(0, -(heading + turn), 0) * -Vector3.zAxis
            local look = CFrame.Angles(0, -(heading + turn + math.rad(aim)), 0) * -Vector3.zAxis
            remote:FireServer("Move", s.id, dir, look)
            if hit and n % 50 == 10 then remote:FireServer("Attack", s.id, n // 50 % 4 + 1) end
            local dt = RS.PreRender:Wait()
            n += 1
            local speed = ((s.pos - last) * flat).Magnitude / math.max(dt, .001)
            metres += speed * dt
            last = s.pos
            if n > 70 then amount += s.walk least = math.min(least, s.walk) end
            if n > 70 and speed < 1 then turn += dt * 2.5 end
            -- While the body turns, a planted foot has to turn with it: that is another question.
            local turning = n < 70 or math.abs(s.yaw - facing) > .2 * dt
            facing = s.yaw
            for i, tip in tips do
                local p = (tip.Part.CFrame * CFrame.new(tip.Off)).Position
                local up = p.Y - s.actor:GetPivot().Y
                local stands = up - tip.Rest < .03 * tip.Rest + .05 * scale
                local b = before[i]
                -- Only at full speed and well inside a step: the first and last frames it is on its way down or up.
                if stands and not turning and b and b.Since > 3 and speed > s.form.Speed * .4 then
                    table.insert(off, ((p - b.At) * flat).Magnitude / dt)
                end
                if stands and not b then steps += 1 end
                before[i] = if stands then {At = p, Since = (if b then b.Since else 0) + 1} else nil
            end
            frames += 1
        end
        table.sort(off)
        local pick = function(q) return off[math.max(1, math.ceil(#off * q))] or -1 end
        say("  %-26s %.0f studs, %d steps, foot on the ground moves: half of the time under %.2f, 90%% under %.2f studs/s (%d samples, %.0f fps), walks for %.2f, at least %.2f", label, metres, steps, pick(.5), pick(.9), #off, frames / (os.clock() - began), amount / math.max(1, n - 70), least)
    end
    say("%s %s, speed %.0f studs/s", zone, name, s.form.Speed)
    part("straight on", long, 0)
    part("looks 45 degrees aside", long, 45)
    part("looks 90 degrees aside", long, 90)
    part("walks back", long, 180)
    part("attacks while it walks", long, 0, true)
    -- The server refuses to go home during an attack, so ask until it says yes.
    local t = os.clock()
    while not over and os.clock() - t < 14 do remote:FireServer("Return", s.id) task.wait(.5) end
    if not over then say("  it did not get home") end
    remote:FireServer("FxQuiet", 0, false)
    task.wait(.6)
end

-- The same at home: home(stage, xp, seconds). stage: 2 Hatchling, 3 Adult, 4 Evolved. Only this client is told that the Kaiju has
-- grown and where it goes, so the save stays as it is; the egg of a new save is needed, or the server gives orders as well.
local function home(stage, xp, long)
    local plot
    for _, x in game:GetDescendants() do
        if x:GetAttribute("OwnerId") == p.UserId then plot = x break end
    end
    if not plot then return say("home: no plot") end
    local was = plot:GetAttributes()
    if was.Stage ~= 1 then return say("home: this save has no egg") end
    plot:SetAttribute("Nest", false) plot:SetAttribute("Busy", false)
    plot:SetAttribute("XP", xp) plot:SetAttribute("Goal", Vector3.zero) plot:SetAttribute("Mood", "Roaming")
    plot:SetAttribute("Stage", stage)
    task.wait(if stage == 2 then 7 else 2.5)
    local actor
    for _, a in workspace.Kaiju:GetChildren() do if a:FindFirstChild("Rig") and a.Rig:FindFirstChild("Hips") then actor = a end end
    if not actor then return say("home: no Kaiju with legs") end
    local form = ({[2] = "Hatchling", [3] = "Adult", [4] = "Evolved"})[stage]
    local limbs, scale, flat = require(shared.Kaiju.Motion[actor.Name].Body)[form].Limbs, actor:GetScale(), Vector3.new(1, 0, 1)
    local range = require(shared.FeedingConfig).Behaviour[stage].Range
    for _, trip in {{"to the left", -1, 0}, {"to the right", 1, 0}, {"to the left again", -1, 0}, {"away from the deck", 0, -1}, {"back to the deck", 0, 0}} do
        plot:SetAttribute("Goal", Vector3.new(trip[2] * range, 0, trip[3] * range))
        local off, before, last, began, metres, steps, look = {}, {}, nil, os.clock(), 0, 0, nil
        while os.clock() - began < long do
            local dt = RS.PreRender:Wait()
            local at = actor:GetPivot()
            local speed = if last then ((at.Position - last) * flat).Magnitude / dt else 0
            local facing = math.atan2(at.LookVector.X, at.LookVector.Z)
            local turning = look and math.abs(math.sin(facing - look)) > .2 * dt
            last, look = at.Position, facing
            metres += speed * dt
            for i, limb in limbs do
                local a, tip = Vector3.new(table.unpack(limb.At[#limb.At])), Vector3.new(table.unpack(limb.Tip))
                local q = (actor.Rig[limb.Chain[#limb.Chain]].CFrame * CFrame.new((tip - a) * scale)).Position
                local rest = (if limb.Chain[3] then tip.Y else 0) * scale
                local stands = q.Y - at.Position.Y - rest < .03 * rest + .05 * scale
                local b = before[i]
                if stands and b and b.Since > 3 and speed > .5 and not turning and os.clock() - began > .8 then table.insert(off, ((q - b.At) * flat).Magnitude / dt) end
                if stands and not b then steps += 1 end
                before[i] = if stands then {At = q, Since = (if b then b.Since else 0) + 1} else nil
            end
        end
        table.sort(off)
        local pick = function(k) return off[math.max(1, math.ceil(#off * k))] or -1 end
        say("  home %-9s %-20s %.1f studs, %d steps, foot on the ground moves: half of the time under %.2f, 90%% under %.2f studs/s (%d samples)", form, trip[1], metres, steps, pick(.5), pick(.9), #off)
    end
    for _, k in {"Goal", "Mood", "XP", "Nest", "Busy", "Stage"} do plot:SetAttribute(k, was[k]) end
end
