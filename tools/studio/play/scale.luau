-- Scale tests of design/KAIJU_SCALE.md in the real worlds. Walks the streets to the building that is furthest away, turns
-- round on the way, and measures at every frame how deep a visible part stands in a building that still stands (corners of
-- the box of the part, so slightly too much), and whether the body keeps the distance that its size asks for.
local CELL, SIDE = 5, 168
local function at(i) return (i + .5) * CELL - SIDE * CELL / 2 end
local function cell(x) return math.clamp((x + SIDE * CELL / 2) // CELL, 0, SIDE - 1) end
-- Room around the body per cell, with every building up: below 0 it cannot stand there.
local function room(s)
    local arena, form = s.arena, s.form
    local free = table.create(SIDE * SIDE, 30)
    for i = 0, SIDE - 1 do for j = 0, SIDE - 1 do if not arena:Height(at(i), at(j)) then free[j * SIDE + i + 1] = -1 end end end
    for _, list in {s.sites, arena.Blocks} do
        for _, b in list do
            local solid = if list == arena.Blocks then math.min(b.hx, b.hz) > .6 else C.strength(b) >= 60
            local need = if solid then form.Radius else form.Trunk
            local far = b.reach + need + 30
            for i = cell(b.x - far), cell(b.x + far) do
                for j = cell(b.z - far), cell(b.z + far) do
                    local _, _, d = Arena.nearest(b, at(i), at(j))
                    local k = j * SIDE + i + 1
                    if d - need < free[k] then free[k] = d - need end
                end
            end
        end
    end
    return free
end
-- Cheapest walk from here to every cell; wide streets are cheaper.
local function flood(s, free)
    local cost, from, heap = {}, {}, {}
    local function put(k, c)
        table.insert(heap, {k, c})
        local n = #heap
        while n > 1 and heap[n // 2][2] > heap[n][2] do heap[n], heap[n // 2] = heap[n // 2], heap[n] n //= 2 end
    end
    local function take()
        local top = heap[1]
        heap[1] = heap[#heap]
        table.remove(heap)
        local n = 1
        while true do
            local a = n * 2
            if a > #heap then break end
            if a < #heap and heap[a + 1][2] < heap[a][2] then a += 1 end
            if heap[a][2] >= heap[n][2] then break end
            heap[n], heap[a] = heap[a], heap[n]
            n = a
        end
        return top
    end
    local first = cell(s.pos.Z) * SIDE + cell(s.pos.X) + 1
    cost[first] = 0
    put(first, 0)
    while #heap > 0 do
        local k, c = table.unpack(take())
        if c > cost[k] then continue end
        local i, j = (k - 1) % SIDE, (k - 1) // SIDE
        for _, d in {{1, 0}, {-1, 0}, {0, 1}, {0, -1}} do
            local x, z = i + d[1], j + d[2]
            if x < 0 or z < 0 or x >= SIDE or z >= SIDE then continue end
            local n = z * SIDE + x + 1
            if free[n] < .3 then continue end
            local price = c + 1 + 12 / (2 + free[n])
            if not cost[n] or price < cost[n] then cost[n], from[n] = price, k put(n, price) end
        end
    end
    return cost, from
end
local function deep(s)
    local worst, who = 0, ""
    local near = {}
    for _, list in {s.sites, s.arena.Blocks} do
        for _, b in list do
            if (b.hp or 1) > 0 and math.min(b.hx, b.hz) > .6 and (b.x - s.pos.X) ^ 2 + (b.z - s.pos.Z) ^ 2 < (b.reach + 60) ^ 2 then
                table.insert(near, {b, (s.arena:Height(b.x, b.z) or 0) + b.height})
            end
        end
    end
    for _, part in s.actor:GetDescendants() do
        if not part:IsA("MeshPart") or part.Transparency >= 1 then continue end
        local half, cf = part.Size / 2, part.CFrame - C.Origin
        for x = -1, 1, 2 do for y = -1, 1, 2 do for z = -1, 1, 2 do
            local w = cf * (half * Vector3.new(x, y, z))
            for _, n in near do
                local b = n[1]
                local dx, dz = w.X - b.x, w.Z - b.z
                local d = math.min(b.hx - math.abs(dx * b.c - dz * b.s), b.hz - math.abs(dx * b.s + dz * b.c), n[2] - w.Y)
                if d > worst then worst, who = d, part.Name .. " in " .. (b.class or "block") end
            end
        end end end
    end
    return worst, who
end
local function scale(zone, name, long)
    body(name, 4000)
    remote:FireServer("FxQuiet", 0, true)
    over = nil
    local old, t0 = B.Current, os.clock()
    remote:FireServer("Deploy", 0, zone, {threat = 1, fighter = "Current"})
    while (B.Current == old or not B.Current.world.Parent) and os.clock() - t0 < 30 do RS.Heartbeat:Wait() end
    local s = B.Current
    if s == old then return say("%s %s: no round", zone, name) end
    while s.film do RS.Heartbeat:Wait() end
    local free = room(s)
    local cost, from = flood(s, free)
    -- Targets within reach of the claw from a place it can stand on, before anything has come down.
    local reach, targets, goal, far = 0, 0, nil, -1
    for _, b in s.sites do
        targets += 1
        local best
        local span = C.Attacks[1].Range * s.form.Reach
        for i = cell(b.x - b.reach - span), cell(b.x + b.reach + span) do
            for j = cell(b.z - b.reach - span), cell(b.z + b.reach + span) do
                local k = j * SIDE + i + 1
                local _, _, d = Arena.nearest(b, at(i), at(j))
                if cost[k] and d <= span and (not best or cost[k] < cost[best]) then best = k end
            end
        end
        if best then
            reach += 1
            if cost[best] > far then goal, far = best, cost[best] end
        end
    end
    local way = {}
    while goal do table.insert(way, 1, Vector3.new(at((goal - 1) % SIDE), 0, at((goal - 1) // SIDE))) goal = from[goal] end
    local worst, who, where, turn, turned, tight, frames, bad = 0, "", nil, 0, "", 1e9, 0, 0
    local began, metres, last = os.clock(), 0, s.pos
    local function go(dir, back)
        remote:FireServer("Move", s.id, dir, dir)
        RS.PreRender:Wait()
        local d, w = deep(s)
        frames += 1
        if d > 1 then bad += 1 end
        if back then if d > turn then turn, turned = d, w end
        elseif d > worst then worst, who, where = d, w, s.pos end
        for _, b in s.sites do
            if (b.hp or 1) > 0 and C.strength(b) >= 60 then
                local _, _, near = Arena.nearest(b, s.target.X, s.target.Z)
                tight = math.min(tight, near - s.form.Radius)
            end
        end
        metres += (s.pos - last).Magnitude
        last = s.pos
    end
    local i, stuck, legs = 1, 0, 0
    while i < #way and os.clock() - began < long do
        while i < #way and ((way[i] - s.pos) * Vector3.new(1, 0, 1)).Magnitude < 9 do i += 1 end
        local d = (way[i] - s.pos) * Vector3.new(1, 0, 1)
        local before = s.pos
        go(d.Unit)
        stuck = if (s.pos - before).Magnitude < .02 then stuck + 1 else 0
        if stuck > 90 then break end
        if i // 14 > legs then
            legs = i // 14
            local start = os.clock()
            while os.clock() - start < 1.1 do go(-d.Unit, true) end
        end
    end
    say("%s %s r %.1f: %d of %d targets in reach | walked %.0f studs in %.0f s, %s | walking: deepest %.1f %s%s, turning round (%d x): %.1f %s | over 1 stud: %.0f%% of the frames | least room %.2f", zone, name, s.form.Radius, reach, targets, metres, os.clock() - began,
        if i >= #way then "arrived" elseif stuck > 90 then "STUCK at " .. tostring(s.pos) else "time up", worst, who, if where then (" at %.0f,%.0f"):format(where.X, where.Z) else "", legs, turn, turned, 100 * bad / math.max(1, frames), tight)
    remote:FireServer("Return", s.id)
    local t = os.clock()
    while not over and os.clock() - t < 7 do RS.Heartbeat:Wait() end
    remote:FireServer("FxQuiet", 0, false)
    task.wait(.6)
end
