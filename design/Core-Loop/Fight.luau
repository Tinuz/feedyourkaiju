-- How a test player fights. Used by the raid simulator (Raids.luau, virtual clock) and by the playing bot
-- (Player.luau, real time), so both judge the balance with the same behaviour.
-- s: pos, yaw, reach, hp, max, zone, down, drops, units, started, trait. send(op, ...) is the normal client request.
local shared = game.ReplicatedStorage.FeedYourKaijuShared
local RC = require(shared.RampageConfig)
local Fight = {}

-- dodge: share of marked impact zones the player steps out of. slow: hesitation between two attacks.
Fight.Skills = {
    beginner = {dodge = .3, slow = .55, leave = .3},
    typical = {dodge = .55, slow = .25, leave = .22},
    good = {dodge = .85, slow = .06, leave = .15},
}
local flat = Vector3.new(1, 0, 1)

-- goal: "win" stays for the Guardian, "loot" leaves early with what it has.
function Fight.act(s, t, send, skill, goal)
    s.cool = s.cool or {0, 0, 0}
    s.dodges = s.dodges or {}
    -- A hit cancels extraction, so whoever shoots goes first.
    local hunted = false
    for _, unit in s.units do hunted = hunted or (unit.pos - s.pos).Magnitude < 60 end
    if s.leaving and not hunted then
        if t >= (s.again or 0) then
            s.again = t + .4
            send("Return")
        end
        return
    end
    local target, best, kind, size = nil, math.huge, nil, 0
    for _, pos in s.leaving and {} or s.drops do
        local d = (pos - s.pos).Magnitude
        if d * .6 < best then target, best, kind, size = pos, d * .6, "drop", 0 end
    end
    for i, site in s.leaving and {} or s.zone.Sites do
        local class = RC.Classes[site[1]]
        if not s.down[i] and class[1] >= 60 and (not site[4] or s.down[site[4]]) then
            local pos = Vector3.new(site[2], 0, site[3])
            local d = (pos - s.pos).Magnitude
            if d < best then target, best, kind, size = pos, d, "site", math.min(class[2], class[3]) / 2 end
        end
    end
    local near = if s.leaving then 200 elseif kind == "drop" then 20 else 50
    for _, unit in s.units do
        local d = (unit.pos - s.pos).Magnitude * (unit.kind == "Guardian" and .8 or 1)
        if d < near then target, near, kind, size = unit.pos, d, "unit", 0 end
    end
    if goal == "win" and not s.guardian and not target then
        for _, unit in s.units do target, kind = unit.pos, "unit" end
    end
    local spent = t - s.started
    local safe = goal == "win" and not s.guardian
    if s.leaving then
        if not target then return end
    elseif s.hp < s.max * skill.leave * (safe and .5 or 1.6) or spent > (goal == "win" and 170 or 85)
        or s.guardian and not next(s.drops) and spent > 60 or not target then
        s.leaving = true
        return
    end
    local to = (target - s.pos) * flat
    local distance = to.Magnitude
    local dir = distance > .1 and to.Unit or Vector3.zAxis
    -- Walks up to what it hits; large bodies stop at the wall.
    local move = kind ~= "drop" and distance - size < 9 * s.reach and Vector3.zero or dir
    for _, unit in s.units do
        if unit.state == "Aim" then
            local mark = unit.id .. "/" .. math.floor(unit.target.X * 10) .. "/" .. math.floor(unit.target.Z * 10)
            if s.dodges[mark] == nil then s.dodges[mark] = math.random() < skill.dodge end
            if s.dodges[mark] and (s.pos - unit.target).Magnitude < unit.radius + 1.5 then move = Vector3.new(-dir.Z, 0, dir.X) end
        end
    end
    send("Move", move, dir)
    if kind == "drop" or t < (s.swing or 0) or RC.forward(s.yaw):Dot(dir) < .94 then return end
    local reach = distance - size
    local index = if reach < 60 * s.reach and t > s.cool[3] and (kind == "unit" or reach > 14 * s.reach) then 3
        elseif reach < 20 * s.reach and t > s.cool[2] then 2
        elseif reach < 13 * s.reach then 1 else nil
    if index then
        send("Attack", index)
        s.swing = t + RC.Attacks[index].Duration + skill.slow
        s.cool[index] = t + RC.Attacks[index].Cool * (index == 3 and s.trait == "Tide" and .6 or 1) + .1
    end
end

return Fight
