-- How a test player fights. Used by the raid simulator (Raids.luau, virtual clock) and by the playing bot
-- (Player.luau, real time), so both judge the balance with the same behaviour.
-- s: pos, yaw, reach, body, hp, max, key, down, drops, units, started, trait. body: half the width of the Kaiju. send(op, ...) is the normal client request.
local shared = game.ReplicatedStorage.FeedYourKaijuShared
local RC = require(shared.RampageConfig)
local Arena = require(shared.AttackWorlds.Arena)
local Fight = {}

-- dodge: share of marked impact zones the player steps out of. slow: hesitation between two attacks.
Fight.Skills = {
    beginner = {dodge = .3, slow = .55, leave = .3},
    typical = {dodge = .55, slow = .25, leave = .22},
    good = {dodge = .85, slow = .06, leave = .15},
}
local flat = Vector3.new(1, 0, 1)

-- The streets around the player: how many cells away every place lies, and from which cell it is reached. Buildings
-- that still stand and everything without a floor are in the way.
local CELL, SIDE = 6, 51
local function streets(s)
    local arena = s.arena
    local x0, z0 = s.pos.X - CELL * SIDE / 2, s.pos.Z - CELL * SIDE / 2
    local shut, touch = table.create(SIDE * SIDE, false), {}
    local function mark(b, id)
        local r = s.body + CELL
        for i = math.max(0, (b.x - b.reach - r - x0) // CELL), math.min(SIDE - 1, (b.x + b.reach + r - x0) // CELL) do
            for j = math.max(0, (b.z - b.reach - r - z0) // CELL), math.min(SIDE - 1, (b.z + b.reach + r - z0) // CELL) do
                local _, _, d = Arena.nearest(b, x0 + (i + .5) * CELL, z0 + (j + .5) * CELL)
                local k = j * SIDE + i + 1
                if d < s.body then shut[k] = true elseif id and d < r then
                    touch[k] = touch[k] or {}
                    table.insert(touch[k], id)
                end
            end
        end
    end
    for _, b in arena.Blocks do mark(b) end
    for i, b in arena.Sites do if not s.down[i] then mark(b, i) end end
    local far, from, list, n = table.create(SIDE * SIDE, -1), {}, {}, 1
    local mid = SIDE // 2
    list[1] = mid * SIDE + mid + 1
    far[list[1]] = 0
    local site, reached
    while list[n] do
        local at = list[n]
        n += 1
        for _, id in touch[at] or {} do
            local guard = arena.Sites[id].guard
            if not reached and not (guard and not s.down[guard]) then site, reached = id, at end
        end
        if reached then break end
        local i, j = (at - 1) % SIDE, (at - 1) // SIDE
        for _, step in {{1, 0}, {-1, 0}, {0, 1}, {0, -1}} do
            local a, b = i + step[1], j + step[2]
            local k = b * SIDE + a + 1
            if a >= 0 and b >= 0 and a < SIDE and b < SIDE and far[k] < 0 and not shut[k] and arena:Height(x0 + (a + .5) * CELL, z0 + (b + .5) * CELL) then
                far[k], from[k] = far[at] + 1, at
                table.insert(list, k)
            end
        end
    end
    if not reached then return nil end
    local way = {}
    while from[reached] do
        table.insert(way, 1, Vector3.new(x0 + ((reached - 1) % SIDE + .5) * CELL, 0, z0 + ((reached - 1) // SIDE + .5) * CELL))
        reached = from[reached]
    end
    return site, way
end

-- goal: "win" stays for the Guardian, "loot" leaves early with what it has.
function Fight.act(s, t, send, skill, goal)
    s.cool = s.cool or {0, 0, 0}
    s.dodges = s.dodges or {}
    s.arena = s.arena or Arena.of(s.key)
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
    local target, best, kind, size, walk = nil, math.huge, nil, 0, nil
    -- Loot that lies behind something that still stands is given up after four seconds.
    s.tried = s.tried or {}
    local chosen
    for id, pos in s.leaving and {} or s.drops do
        local d = (pos - s.pos).Magnitude
        if (s.tried[id] or 0) < 60 and d * .6 < best then target, best, kind, chosen = pos, d * .6, "drop", id end
    end
    if not s.leaving then
        -- The nearest building through the streets. It looks around twice a second.
        if not s.site or s.down[s.site] or t >= (s.look or 0) then
            s.look = t + .5
            s.site, s.way = streets(s)
        end
        if s.site then
            local x, z, d = Arena.nearest(s.arena.Sites[s.site], s.pos.X, s.pos.Z)
            if d < best then target, best, kind = Vector3.new(x, 0, z), d, "site" end
            while s.way[1] and (s.way[1] - s.pos).Magnitude < 5 do table.remove(s.way, 1) end
            if kind == "site" and d > 9 * s.reach and s.way[1] then walk = s.way[1] end
        end
    end
    local near = if s.leaving then 200 elseif kind == "drop" then 20 else 50
    for _, unit in s.units do
        local d = (unit.pos - s.pos).Magnitude * (unit.kind == "Guardian" and .8 or 1)
        if d < near then target, near, kind, walk = unit.pos, d, "unit", nil end
    end
    if goal == "win" and not s.guardian and not target then
        for _, unit in s.units do target, kind = unit.pos, "unit" end
    end
    if kind == "drop" then s.tried[chosen] = (s.tried[chosen] or 0) + 1 end
    local spent = t - s.started
    local safe = goal == "win" and not s.guardian
    if s.leaving then
        if not target then return end
    elseif s.hp < s.max * skill.leave * (safe and .5 or 1.6) or spent > (goal == "win" and 170 or 85)
        or s.guardian and kind ~= "drop" and spent > 60 or not target then
        s.leaving = true
        return
    end
    local to = (target - s.pos) * flat
    local distance = to.Magnitude
    local dir = distance > .1 and to.Unit or Vector3.zAxis
    -- Walks up to what it hits; large bodies stop at the wall.
    local move = if walk then ((walk - s.pos) * flat).Unit elseif kind ~= "drop" and distance - size < 9 * s.reach then Vector3.zero else dir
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
