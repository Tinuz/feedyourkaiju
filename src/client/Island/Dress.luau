-- Scenery of the four coasts and of every module on them (art pass P-V01): stones, moss, vines, palms, flower beds, the
-- lagoon, foam, reef and equipment on the machines. Purely for the eye: nothing collides, answers a ray or tells the server
-- anything. It dresses what the server built, by the name of the mesh, so a new module gets its details by itself.
--
-- A worker makes the pieces a few milliseconds a frame. After that a small share of them is checked every frame: what lies
-- too far away leaves the world, and only what is near and in view moves.
local shared = game.ReplicatedStorage.FeedYourKaijuShared
local Layout = require(shared.Layout)
local Shapes = require(shared.Shapes)
local Art = require(shared.ArtTokens).Color
local Pieces = require(script.Parent.Pieces)
local MyPlot = require(script.Parent.Parent.MyPlot)
local Now = require(script.Parent.Parent.Reveal.Now)
local v, cf, angle = Vector3.new, CFrame.new, CFrame.Angles
local function yaw(a) return angle(0, math.rad(a), 0) end
local function at(x, y, z, a) return cf(x, y, z) * yaw(a or 0) end
local function vec(s) return if typeof(s) == "Vector3" then s else Vector3.one * (s or 1) end

local WORK = .003 -- seconds a frame for making pieces
local ROUND = 22 -- frames in which every piece is looked at once
local NEAR, LIVE, SHADOW, SPRAY = 107, 135, 143, 135 -- plants sway, water moves, shadows fall and mist hangs within this distance
local RATE = 1 / 34 -- seconds between two poses
-- How far details reach, per level of the device.
local REACH = {1, .8, .55}

return function(ctx)
    local folder = Instance.new("Folder")
    folder.Name = "Scenery"
    folder.Parent = workspace
    local Dress = {}
    if not Pieces.ready() then
        warn("[Island] ReplicatedStorage.IslandArt is missing: run tools/island-art/install.py")
        function Dress.step() end
        function Dress.rest() end
        function Dress.back() end
        function Dress.destroy() folder:Destroy() end
        return Dress
    end

    local rng = Random.new(15841)
    local function roll(a, b) return rng:NextNumber(a, b) end
    local function pick(n) return rng:NextInteger(0, n - 1) end
    -- The banks of cloud are the first draws of this row, see World.
    for _ = 1, 12 do roll(0, 1) roll(0, 1) roll(0, 1) roll(0, 1) end

    local items, moving = {}, {}
    local active = {} -- parts of the server that have been dressed
    local dressed, veiled = {}, {} -- the pieces of every such part, and the parts that a film leaves out of its picture
    local began = 0
    -- Where the worker is: the frame it builds in, the part it dresses and the distance at which the pieces appear.
    local current, owner, cutoff = cf(), nil, 302

    local function put(name, frame, scale, motion, shadow, alpha)
        if os.clock() - began > WORK then
            task.wait()
            began = os.clock()
        end
        local part, offset = Pieces.make(name, scale)
        local base, pivot = current * frame, cf(offset)
        part.CFrame = base * pivot
        part.CastShadow = shadow ~= false and part.Size.Magnitude > 4.5
        part.Transparency = math.max(part.Transparency, alpha or 0)
        local e = {part = part, base = base, pivot = pivot, kind = motion, phase = roll(0, 6.28), reach = cutoff, owner = owner, shadow = part.CastShadow, range = math.huge}
        table.insert(items, e)
        if owner then
            dressed[owner] = dressed[owner] or {}
            table.insert(dressed[owner], part)
            if veiled[owner] then part.LocalTransparencyModifier = 1 end
        end
        return part, e
    end

    -- Groups of pieces ------------------------------------------------------------------------
    local function rock(x, y, z, w, h, d, turn, calm) return put("Basalt" .. pick(9), at(x, y, z, turn or roll(-30, 30) * (calm or 1)), v(w, h, d)) end
    local function garden(x, y, z, s, flowers)
        local dir = roll(0, 6.28)
        local t = cf(x, y, z) * angle(0, dir, 0)
        put(({"Taro", "Fan", "Lily" .. pick(6)})[1 + pick(3)], t, s, "sway")
        put(pick(2) == 0 and "Fern" or "Frill", t * at(-1.5 * s, 0, .62 * s, 68), s * .77, "sway", false)
        if flowers then put(({"BloomViolet", "BloomGold", "BloomPink"})[1 + pick(3)], t * at(1.34 * s, 0, s, 106), s, "sway", false) end
        put("Grass" .. pick(6), t * at(.4 * s, .02, s * 1.14, 16), s * .83, "grass", false)
    end
    local function drape(x, y, z, s, a)
        local t = at(x, y, z, a)
        put("Moss" .. pick(5), t, s)
        put("Cascade" .. pick(5), t * cf(.21 * s, 0, .84 * s), s, "vine", false)
    end
    local function mist(part, point, rate, size, life, color)
        local hook = Instance.new("Attachment")
        hook.Position = part.CFrame:PointToObjectSpace(point)
        hook.Parent = part
        local e = Instance.new("ParticleEmitter")
        e.Texture = "rbxasset://textures/particles/smoke_main.dds"
        e.Size = NumberSequence.new(size * .45, size * 1.8)
        e.Color = ColorSequence.new(color)
        e.LightInfluence = .3
        e.Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, .92), NumberSequenceKeypoint.new(.28, .65), NumberSequenceKeypoint.new(1, 1)})
        e.Speed = NumberRange.new(1, 3)
        e.SpreadAngle = Vector2.new(45, 45)
        e.Lifetime = NumberRange.new(life * .6, life)
        e.RotSpeed = NumberRange.new(-20, 25)
        e.Rate = rate
        e.Enabled = false
        e.Parent = hook
        return e
    end

    -- The waterfall of the third coast -----------------------------------------------------------
    local function falls()
        local anchor = Layout.Anchors.Falls
        -- A split lip at two heights, with a dark recess behind both curtains.
        for _, q in {
            {67, -1, -71, 18, 35.9, 14}, {76, -1, -72, 14, 34.8, 14}, {69, -.8, -65, 15, 18, 10}, {79, -.7, -66, 12, 17.1, 10}, {58, 0, -68, 12, 25, 11}, {54, -1, -61, 18, 11, 11},
            {62, -1, -64, 10, 9, 10}, {82, -1, -68, 13, 28, 12}, {88, -1, -64, 15, 19, 12}, {84, -1, -60, 11, 8, 11}, {94, -1, -65, 9, 11, 8}, {97, -2, -68, 15, 21, 13},
        } do rock(table.unpack(q)) end
        for _, q in {{57, 24, -64, 1.3, -4}, {61, 9, -59, 1.21, 6}, {83, 26, -63, 1.43, 9}, {86, 18, -58.5, 1.45, 12}, {83, 6.5, -55.4, 1.32, -8}, {54, 9, -56, 1, 16}, {76, 33.2, -65.8, 1.12, 2}, {63.5, 34, -66, 1.2, -18}} do
            drape(table.unpack(q))
            garden(q[1], q[2] - .16, q[3] - 1, q[4], true)
        end
        for i = 0, 1 do
            local frame = anchor * cf(i * 1.85, 34.42 - i * 17.14, 1.32 + i * 5.2)
            put("Veil" .. i, frame, v(.86 + .18 * i, 1, 1), nil, false, .045)
            local p, e = put("Froth" .. i, frame * cf(0, -16.7, 3.8), .9 + .15 * i, "froth", false)
            e.spray = mist(p, p.Position + v(0, .47, 0), 12, 4.6, 2.1, Art.Foam)
            for _ = 1, 10 do
                local streak, s = put("Jet", frame * cf(roll(-4.6, 4.6), 0, 3.92), v(roll(.09, .26), roll(1.05, 2.38), .08), "jet", false, .22)
                Pieces.glow(streak, Art.Ice)
                s.drop = 13.95
            end
        end
        for i = 1, 14 do
            local x = i < 8 and roll(52, 65) or roll(81, 99)
            local z = roll(-57, -51)
            local r = roll(2.4, 6)
            rock(x, -.3, z, r * 1.4, r * .65, r)
            garden(x + r * .36, -.16, z + 1.4, roll(.81, 1.41), i % 3 == 0)
        end
    end

    -- One coast, in the frame of its facility. Every mark lies outside the lanes of the player -------
    local function fringe(slot)
        current = Layout.slot(slot)
        owner = nil
        local function palm(x, y, z, s, heading)
            put("Trunk1", at(x, y, z, heading), s)
            put("Crown" .. pick(4), at(x, y, z, heading) * cf(5 * s, 12.9 * s, 0), s, "sway")
        end
        cutoff = 320
        put("Lagoon", cf(0, -4.18, 0), 1, "lagoon", false, .27)
        cutoff = 226
        if Layout.Coasts[slot] == "Falls" then falls() end
        cutoff = 222
        if Layout.Coasts[slot] == "Arch" then
            local bridge = Layout.Anchors.Arch
            for _, mark in {{-26, 15, 12}, {-16, 22, 10}, {-5, 27, 9}, {5, 29.3, 9}, {13, 27, 11}, {24, 17, 13}} do
                local p = bridge:PointToWorldSpace(v(mark[1], mark[2] + 3.3, mark[3] * .68))
                drape(p.X, p.Y, p.Z, 1.22, -58)
                if mark[1] == 5 or mark[1] == -16 then garden(p.X + 2, p.Y, p.Z - 1, 1.26, true) end
            end
            for i = -1, 1, 2 do
                for _ = 1, 7 do
                    local p = bridge:PointToWorldSpace(v(i * roll(21, 34), 0, roll(9, 17)))
                    rock(p.X, -5, p.Z, roll(6, 12), roll(4, 14), roll(6, 11))
                    put("Wash", cf(p.X, -3.96, p.Z), v(5.5, 1, 4.7), "wash", false)
                end
            end
            for j = 1, 6 do put("Tide" .. pick(4), bridge * cf(roll(-9, 9), 2.06, j * 4 - 12), .9, "tide", false) end
        end
        -- Back of the beach, beyond the lanes of the player.
        for _, q in {{-117, 5}, {-105, 28}, {-103, 46}, {-92, 50}, {-75, 51}, {-50, 49}, {-39, 52}, {-23, 49}, {-12, 48}, {26, 48}, {37, 43},
            {-111, -27}, {-105, -39}, {-95, -43}, {-79, -50}, {-70, -44}, {-54, -47}, {-39, -47}, {-27, -52},
            {23, -50}, {33, -44}, {56, -51}, {65, -48}, {86, -49}, {103, -33}, {110, -17}, {117, -21}} do
            local x, z = q[1], q[2]
            local w = roll(2.7, 6.6)
            rock(x, -.45, z, w, w * .48, w * .91)
            cutoff = 142
            garden(x + 1.6, -.18, z - 1.42, roll(.85, 1.56), pick(3) > 0)
            garden(x - 2.36, -.19, z + .27, roll(.72, 1.17), false)
            cutoff = 225
        end
        for _, q in {{-100, -49, .95, 114}, {-92, 49, 1.17, 37}, {-61, 49, .92, 155}, {-89, -46, 1.1, 82}, {-10, 50, .92, -43},
            {29, 47, 1.15, 78}, {108, -24, 1.18, 13}, {86, -52, 1.35, 10}, {31, -54, 1.2, 36}} do
            palm(q[1], -.28, q[2], q[3], q[4])
        end
        for _, q in {{-49, 57}, {-44, 57}, {-38, 56.2}, {-33, 55.8}, {-27, 55.6}, {-20, 55}, {-13, 55}, {-9, 55}, {25, 53}, {32, 52}, {38, 49}, {44, 42},
            {-119, 40}, {-124, 27}, {-125, 22}, {-125, 16}, {-126, 10}, {-124, -3}, {-124, -15}, {-124, -29}, {-128, -39}, {-124, -53}} do
            local x, z = q[1], q[2]
            local y = roll(-1.6, .68)
            rock(x, -5.75, z, roll(6.6, 11), y + 5.8, roll(6, 10))
            rock(x + roll(-4, 3), -5.8, z + 3.6, roll(3, 6), roll(1.46, 4.35), roll(4, 6))
            if y > -.7 and x > -100 then drape(x, -.62, z + 1.8, .74, 15) end
            put("Wash", cf(x, -3.92, z + 3.6), v(3.75, 1, 3.54), "wash", false)
        end
        for _, q in {{-105, -2.36, 57}, {-92, -3.39, 66}, {-65, -3.66, 69}, {-55, -1.7, 61}, {-2, -3.15, 64}, {19, -2.6, 61}, {22, -1.3, 57}, {-80, -1.4, 62.2}} do
            local x, y, z = q[1], q[2], q[3]
            local s = roll(.68, 1.31)
            put("Clast", at(x, y - 1, z, roll(0, 359)), s)
            put("Shingle", at(x - 2, y - .82, z, roll(0, 359)), s * .8)
            put("Reed", at(x + .86, y - .62, z), s * .66, "grass")
            cutoff = 115
            for _ = 1, 3 do put("Shell", at(x + roll(-3, 3), y - .07, z + roll(-1, 1), roll(0, 359)), roll(.52, 1.04)) end
            cutoff = 187
        end
        cutoff = 171
        for _, q in {{-93, 51}, {-70, 55}, {-59, 55}, {-44, 51}, {-5, 53}, {19, 52}, {26, 50}, {38, 46}} do
            put("Skirt" .. pick(3), at(q[1], -.07, q[2], roll(-23, 23)), 1.57, "grass", false)
        end
        put("Drift", at(-84, -3.25, 65, 21), 1.15)
        put("Drift", at(16, -3.15, 60, -11), .81)
        -- Reef. The school of fish (Routes.Fish) keeps six studs of water around it.
        for _, q in {{-100, 72}, {-80, 78}, {-62, 77}, {-47, 69}, {-16, 64.5}, {-6, 73.5}, {1, 72}, {8, 78}, {33, 66}, {43, 63}, {54, 56}, {89, 53}, {115, 40}, {141, 2}} do
            local x, z = q[1], q[2]
            local r = roll(3.2, 6)
            rock(x, -7, z, r * 1.35, roll(1.77, 4.66), r)
            put("Coral", at(x + 1.9, -6.56, z + 1, roll(0, 180)), roll(.82, 1.27), "sway", false)
            put("Kelp", at(x - 1.83, -5.83, z, 130), .76, "grass", false)
            put("Wash", cf(x, -3.96, z), v(r * .74, 1, r * .6), "wash", false)
        end
        -- Broken rings on the reef, small moving wavelets in open water.
        cutoff = 249
        for i = 1, 28 do
            local x, z = roll(-137, 141), roll(68, 99)
            if i % 3 == 0 then x, z = roll(109, 158), roll(-19, 66) end
            put("Glints" .. pick(4), at(x, -3.96, z, roll(-25, 25)), roll(.35, .91), "glint", false, .52)
        end
        for _ = 1, 19 do put("Glints" .. pick(4), at(roll(-171, 149), -4.77, roll(106, 180), roll(-14, 14)), roll(.83, 1.74), "glint", false, .52) end
        for _, q in {{-106, 65}, {-92, 71}, {-86, 71}, {-75, 72}, {-63, 69}, {-56, 64}, {-4, 63}, {3, 70}, {11, 78}, {17, 65}, {23, 62}} do
            put("Tide" .. pick(4), at(q[1], -3.98, q[2], roll(-16, 16)), roll(.6, 1.1), "tide", false)
        end
    end

    -- Details on one mesh of the server, by its name ------------------------------------------------
    -- Each gets: its name, its scale, a number from 0 to 3 that depends on the place, and the part itself.
    local detail = {}
    -- The new piece takes the place of the old one as long as it is shown.
    local function replace(e, part)
        e.replace, e.alpha = part, part.LocalTransparencyModifier
    end
    local function trunk(name, scale, _, part)
        local _, e = put(name == "PalmTrunk" and "Trunk0" or "Trunk1", cf(), scale)
        replace(e, part)
        cutoff = 108
        if current.Position.Y < 2 then
            put("Skirt" .. pick(3), at(.16, .01, .41, 43), scale * .92, "grass", false)
            put("Lily" .. pick(6), at(-.63, 0, .51, 135), scale * .76, "sway")
            put("Grass" .. pick(6), at(.91, .03, -.43, 18), scale * .88, "grass", false)
        end
    end
    detail.PalmTrunk, detail.PalmLeanTrunk = trunk, trunk
    local function crown(_, scale, key, part)
        local _, e = put("Crown" .. key, yaw(key * 49), scale, "crown")
        e.rel = part.CFrame:ToObjectSpace(e.base)
        replace(e, part)
    end
    detail.PalmCrown, detail.PalmLeanCrown = crown, crown
    function detail.PalmFar(_, scale, key)
        cutoff = 211
        put("Crown" .. key, at(0, 6.32 * scale.Y, 0, 50 * key), scale * .57, "sway")
    end
    -- Two toe stones, and plants draped over one lit shoulder.
    local function crag(name, _, key, part)
        local w, h, z = part.Size.X, part.Size.Y, part.Size.Z
        local bottom = math.max(0, -current.Position.Y - .08)
        -- A wide wall keeps its stones along its own face: turned freely, the one behind the Attack Gate came through the door.
        local wide = w > z * 1.6
        local calm = if wide then .15 else 1
        current = cf(part.Position) * (if wide then current.Rotation else cf()) * yaw(roll(-14, 14) * calm) * cf(0, -h * .5, 0)
        cutoff = 255
        local rise = math.min(h * .89, roll(.48, .8) * h)
        local x = roll(-w * .36, w * .36)
        rock(x, -.75, z * .29, w * roll(.6, 1.05), rise, z * .74, nil, calm)
        rock(-x + w * .21, -.78, z * .42, w * .59, rise * .55, z * .6, nil, calm)
        if name == "SeaStack" then put("Wash", cf(0, 1.3, 0), v(w * .59, 1, z * .52), "wash", false)
        elseif rise > bottom + 2 then
            local s = math.clamp(w / 9, .68, 1.91)
            drape(x, rise - 1.6, z * .45, s, 6)
            if h > 14 then
                put("Fan", at(x, rise - 1.67, z * .31, key * 62), s * .93)
                put("Moss" .. key, at(0, h * .831, 0, key * 30), v(w / 10, 1.34, z / 5.6))
                put("Lily" .. key, at(-1, h * .87, .7, 86), 1.41)
            end
        end
    end
    detail.Pinnacle, detail.SeaStack = crag, crag
    function detail.Vines(_, scale) drape(0, -.1, .38, scale.Y * 1.15, 0) end
    local function stone(_, scale, key, part)
        local y = current.Position.Y
        if y > 1 or y < -1.7 then return end
        local t = part.Size
        rock(.16, -.52, .16, t.X * 1.09, t.Y * 1.16, t.Z * 1.06, 22)
        cutoff = 109
        put("Shingle", at(t.X * .34, -.16, t.Z * .28, 63), .64 * scale)
        put("Grass" .. pick(6), at(.3, -.03, t.Z * .38, key * 12), scale * .7, "grass", false)
    end
    detail.RockA, detail.RockB, detail.RockC = stone, stone, stone
    local function plant(name, scale, key)
        if current.Position.Y >= 1 then return end
        cutoff = 103
        if name == "Tuft" then
            put("Grass" .. pick(6), at(0, .04, 0, key * 71), scale * 1.2, "grass", false)
            put("Skirt" .. pick(3), at(.71, .02, .44, key * 91), scale * .88, "grass", false)
        else
            put(key == 1 and "Fan" or "Lily" .. pick(6), at(.9, .05, .51, 123), scale * .9, "sway")
            put("Fern", at(-.95, 0, .25, 82), scale * .83, "sway", false)
            if key ~= 0 then put(key == 2 and "BloomGold" or "BloomPink", at(-.22, .04, 1.21), scale * .92, "sway", false) end
        end
    end
    for _, name in {"Agave", "BigLeaf", "Tuft", "Bush", "Fern"} do detail[name] = plant end
    local function flag()
        cutoff = 78
        put("Skirt" .. pick(3), at(.15, -.06, 2.44, 24), .59, "grass", false)
        put("Grass" .. pick(6), at(1.6, -.06, -2.06, 5), .44, "grass", false)
    end
    detail.FlagA, detail.FlagB = flag, flag
    function detail.Paving(_, scale, _, part)
        cutoff = 148
        local _, e = put("ToolPlate", cf(0, -.114, 0), scale, nil, false)
        replace(e, part)
    end
    function detail.Dock()
        for j = 1, 4 do
            for _, side in {-1, 1} do
                put("DeckRib", at(3.9 + 6 * (j - 1), -.49, 3.37 * side, side == 1 and 0 or 180), 1)
                if j % 2 == 0 then put("DockCleat", at(2.25 + 6 * (j - 1), .18, 2.77 * side), .88) end
                put("Wash", cf(j * 6, -2.77, side * 3.4), v(1.64, .8, 1.22), "wash", false)
            end
        end
    end
    function detail.Dais()
        local turn = math.atan2(Layout.FirstSpawn.X - Layout.Egg.X, Layout.FirstSpawn.Z - Layout.Egg.Z)
        for i = 0, 7 do
            local frame = angle(0, turn - math.rad(20) + i * math.pi / 4, 0)
            put("DeckRib", frame * cf(0, .23, 7.54), v(.86, .45, .74))
            if i % 2 == 1 then put("Bracket", frame * cf(0, .54, 6.9), v(.73, .41, .81)) end
        end
    end
    function detail.Hopper()
        put("Strip", at(0, 5.25, 4.32), 1.08)
        put("Intake", at(0, 2.38, 3.89), 1)
        for _, x in {-3.36, 3.36} do put("Bracket", at(x, 1.66, 3.66), 1.24) end
    end
    function detail.Press(_, _, _, part)
        put("Intake", at(0, 3.87, 4), 1.18)
        put("Strip", at(0, 6.9, 4.03), 1)
        for _, x in {-3.64, 3.64} do put("Manifold", at(x, 3.1, 4.02), .81) end
        -- The lamp on the press shows how the production goes; a neighbour's lamp stays as it is.
        local lamp, e = put("DeckRib", at(0, 5.6, 4.23), v(.52, .38, .43), "status", false)
        Pieces.glow(lamp, Art.Build)
        e.mine = part:FindFirstAncestor(ctx.plot.Name) ~= nil
    end
    function detail.Belt()
        for _, z in {-2.41, 2.41} do put("DeckRib", at(.1, 1.15, z, z > 0 and 0 or 180), .9) end
    end
    function detail.ObservatoryBase()
        put("Intake", at(-6, -1.14, 9.1), 1.26)
        put("Louver", at(1, -1.4, 9), 1.28)
        for _, x in {-8, 1} do put("Bracket", at(x, 7.5, 6.91), .86) end
        put("Cargo", at(-9.31, -3.93, 11.31, 13), 1.15)
        put("Cargo", at(-5.83, -3.94, 11.1, -5), .96)
        for i = -1, 1, 2 do garden(10 * i, -4.16, 11, 1.22, true) end
    end
    function detail.LabBase()
        for j = 0, 5 do
            local facing = yaw(j * 60 + 30)
            put("Bracket", facing * cf(0, 3.5, 10.06), v(1.21, 2.3, 1.24))
            put("DeckRib", facing * cf(0, 7.8, 10.07), 1.17)
        end
    end
    local function shed(_, _, _, part)
        local z = part.Size.Z * .48
        put("Duct", at(4, 3.8, z), 1.16)
        put("Intake", at(-3, 3, z), 1.25)
        put("Strip", at(1, 6.08, z), 1.1)
        put("Cargo", at(-4.3, .12, z + 1.1, 14), .88)
    end
    detail.Shed, detail.IntakeHouse = shed, shed
    local function gate()
        for _, x in {-21.6, 21.6} do
            put("Manifold", at(x, 17, 5), v(1.2, 5.4, 1.5))
            put("Strip", at(x, 5, 5), 1.21)
            put("Intake", at(x, 30, 5), 1.2)
        end
    end
    detail.GateOne, detail.GateTwo = gate, gate
    function detail.Bed(_, _, _, part) put("DeckRib", at(0, .35, part.Size.Z * .46), .78) end
    function detail.Falls(_, _, _, part)
        if part.Size.Y >= 15 then return end
        for i = 0, 1 do
            put("Veil" .. i, cf(i * .81, 10.69 - 5.2 * i, 1.1 + 2 * i), v(.36, .31, .48), nil, false, .14)
            put("Froth" .. i, cf(i * .81, 5.48 - 5 * i, 2.99 + 2 * i), .43, "froth", false)
        end
    end

    local tint = {Island = Art.Foam:Lerp(Art.Ceramic, .31), Shallows = Art.Ice:Lerp(Art.Paper, .63)}
    local function decorate(part)
        if not part:IsA("MeshPart") or active[part] or not part:IsDescendantOf(workspace) then return end
        local name = part.Name
        if tint[name] then part.Color = tint[name] end
        local make, shape = detail[name] or name:find("^Crag") and crag, Shapes[name]
        if not make or not shape then return end
        local scale = part.Size / v(table.unpack(shape.Size))
        -- Back from the middle of the mesh to its foot, and out of the half circle of the importer.
        current = part.CFrame * yaw(180) * cf(-v(table.unpack(shape.Center)) * scale)
        local p = current.Position
        owner, cutoff, active[part] = part, 166, true
        make(name, scale, math.floor(math.abs(p.X * 4 + p.Z * 17)) % 4, part)
    end

    -- The worker -----------------------------------------------------------------------------------
    local world = workspace:WaitForChild("Facilities")
    local queue, busy, over = {}, true, false
    local function work()
        while #queue > 0 and not over do
            local list = queue
            queue = {}
            for _, part in list do
                if over then return end
                decorate(part)
                if os.clock() - began > WORK then
                    task.wait()
                    began = os.clock()
                end
            end
        end
    end
    local function wake()
        if busy or over then return end
        busy = true
        task.defer(function()
            began = os.clock()
            work()
            busy = false
        end)
    end
    ctx.keep(world.DescendantAdded:Connect(function(part)
        if part:IsA("MeshPart") then
            table.insert(queue, part)
            wake()
        end
    end))
    -- What is upgraded, or streams out, takes its details along. The check below clears them away.
    ctx.keep(world.DescendantRemoving:Connect(function(part) active[part], dressed[part], veiled[part] = nil, nil, nil end))
    function Now.veil(part, on)
        veiled[part] = on or nil
        for _, piece in dressed[part] or {} do piece.LocalTransparencyModifier = on and 1 or 0 end
    end
    task.spawn(function()
        began = os.clock()
        for i = 1, Layout.Slots do
            if over then return end
            fringe(i)
        end
        for _, part in world:GetDescendants() do if part:IsA("MeshPart") then table.insert(queue, part) end end
        work()
        busy = false
        Dress.done = true
    end)

    -- Every frame -----------------------------------------------------------------------------------
    local cursor = 0
    local function look(eye, reach)
        for _ = 1, math.ceil(#items / ROUND) do
            if #items == 0 then return end
            cursor = cursor % #items + 1
            local e = items[cursor]
            if e.owner and not active[e.owner] then
                e.part:Destroy()
                moving[e] = nil
                items[cursor] = items[#items]
                items[#items] = nil
                continue
            end
            local range = (eye - e.base.Position).Magnitude
            local show = range < (e.kind == "lagoon" and e.reach or e.reach * reach)
            e.range = range
            if e.shown ~= show then
                e.shown = show
                if e.replace then e.replace.LocalTransparencyModifier = show and 1 or e.alpha end
                e.part.Parent = show and folder or nil
            end
            if e.shadow and show then
                local cast = range < SHADOW
                if e.part.CastShadow ~= cast then e.part.CastShadow = cast end
            end
            if e.spray then e.spray.Enabled = show and range < SPRAY end
            moving[e] = e.kind and show and (range < LIVE or e.kind == "lagoon") or nil
        end
    end

    local due, stored, flash = 0, 0, 0
    -- One small motion per kind of piece. ph: every piece starts at another moment.
    local pose = {}
    function pose.lagoon(e, t, u) return e.base * cf(.48 * u, .039 * math.sin(t * .51 + e.phase), .24 * u) end
    function pose.crown(e, t, u, calm)
        return e.owner.CFrame * e.rel * angle(.034 * u * calm, 0, .03 * calm * math.sin(e.phase + t * .85))
    end
    function pose.status(e, t, u)
        if not e.mine then return end
        local status, count = MyPlot.value("Status"), MyPlot.value("Stored") or 0
        if count > stored then flash = t + .32 end
        stored = count
        e.part.Color = if status == "Output full" then Art.Danger elseif status == "Processing" then Art.Charge else Art.Build
        e.part.Transparency = if t < flash then .05 elseif status == "Processing" then .22 + .18 * math.sin(t * 7) else .43 + .17 * u
        return nil
    end
    local function float(e, t, u)
        local s = math.sin(t * (.72 + e.phase * .056) + e.phase)
        local glint = e.kind == "glint"
        e.part.Transparency = glint and .59 + .24 * s or .37 + .23 * s
        return e.base * cf(.21 * s, .073 * u, if glint then .56 * u elseif e.kind == "tide" then s * 1.16 else s * .28)
    end
    pose.tide, pose.glint, pose.wash = float, float, float
    function pose.jet(e, t, u)
        local h = (t * .85 + e.phase) % 1 * e.drop
        e.part.Transparency = .985 - .56 * math.sin(math.pi * h / e.drop)
        return e.base * cf(.08 * u, -h - 3.5, h * h * .0038)
    end
    function pose.froth(e, t, u) return e.base * cf(u * .23, .18 * math.sin(t * 3 + e.phase), .12 * u) end
    local lean = {grass = .13, vine = .047, sway = .06}
    local function plantlife(e, t, u, calm)
        if e.range > NEAR then return end
        local a = (math.sin(.055 * e.base.X + .08 * e.base.Z + t * 1.35) + .24 * u) * calm
        return e.base * angle(.03 * u, 0, a * lean[e.kind])
    end
    pose.grass, pose.vine, pose.sway = plantlife, plantlife, plantlife

    function Dress.step(t)
        look(ctx.camera, REACH[ctx.level])
        if t < due then return end
        due = t + RATE
        for e in moving do
            if e.owner and not active[e.owner] then continue end
            local frame = pose[e.kind](e, t, math.sin(t * 1.37 + e.phase), ctx.calm)
            if frame then ctx.put(e.part, frame * e.pivot) end
        end
    end
    -- During an attack nobody sees the island.
    function Dress.rest() folder.Parent = nil end
    function Dress.back() folder.Parent = workspace end
    -- For tests: every piece, and how many of them are in the world.
    Dress.items = items
    function Dress.count()
        local shown = 0
        for _, e in items do if e.shown then shown += 1 end end
        return #items, shown
    end
    function Dress.destroy()
        over = true
        Now.veil = nil
        for _, e in items do
            if e.replace and e.replace.Parent then e.replace.LocalTransparencyModifier = e.alpha end
            e.part:Destroy()
        end
        folder:Destroy()
    end
    return Dress
end
