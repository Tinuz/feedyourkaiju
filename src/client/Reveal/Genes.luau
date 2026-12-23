-- What a rarity does to the world around the Kaiju. Each has one event of its own (Film in Kaiju/RarityConfig),
-- and it returns in all four moments of a life, each time in another role. Common has none: there the element is
-- alone on stage. The colours of the body itself belong to a mutation, see Looks.
local shared = game.ReplicatedStorage:WaitForChild("FeedYourKaijuShared")
local Art = require(shared:WaitForChild("ArtTokens")).Color
local Ease = require(script.Parent.Ease)
local v, cf, angles = Vector3.new, CFrame.new, CFrame.Angles
local ramp, window, spread, rand, out = Ease.ramp, Ease.window, Ease.spread, Ease.rand, Ease.out
local tau = math.pi * 2
local Genes = {}

local white = Color3.new(1, 1, 1)
local gold, pale, ice, violet = Color3.fromHex("FFD14B"), Color3.fromHex("FFF0B4"), Color3.fromHex("CBE9FF"), Color3.fromHex("B981FF")

-- Glowing: sparks of light leave the ground and the plants and drift up. k: how many are lit.
function Genes.fireflies(s, t, k, radius, color)
    if k <= 0 then return end
    local n = math.floor(46 * s.draw.share + 14)
    for i = 1, n do
        local a, r = i * 2.399, radius * math.sqrt((i - .5) / n)
        local u = (t * spread(i, .09, .17) + rand(i * 3)) % 1
        local at = v(math.cos(a) * r + math.sin(t * .8 + i) * 1.2, .4 + u * spread(i * 5, 5, 15), math.sin(a) * r + math.cos(t * .7 + i) * 1.2)
        local size = spread(i * 7, .16, .42) * math.sin(u * math.pi) * k
        s.draw.part("Ball", s.frame * cf(at), v(size, size, size), color or Art.Ice)
    end
end
-- Golden: the clouds break. Broad beams from high above, all leaning the same way.
function Genes.shafts(s, t, k, radius, center, color)
    if k <= 0 then return end
    local top = v(-34, 88, -30)
    for i = 1, 7 do
        local a = i * 2.399
        local foot = (center or Vector3.zero) + v(math.cos(a), 0, math.sin(a)) * radius * spread(i, .15, 1.05)
        local from = foot + top + v(math.cos(a) * 8, 0, math.sin(a) * 8)
        local wide = spread(i * 3, 2.4, 6.2)
        local mid = (from + foot) / 2
        s.draw.part("Block", s.frame * CFrame.lookAt(mid, foot) * angles(0, 0, i), v(wide, wide * .3, (from - foot).Magnitude), color or pale,
            1 - k * (.13 + .06 * math.sin(t * .9 + i * 2)), s.draw.Neon)
    end
    for i = 1, math.floor(30 * s.draw.share) + 8 do
        local u = (t * .11 + rand(i * 5)) % 1
        local a, r = i * 2.4, radius * 1.1 * rand(i * 9)
        local size = spread(i, .1, .26) * math.sin(u * math.pi) * k
        s.draw.part("Block", s.frame * cf(v(math.cos(a) * r, 24 * (1 - u), math.sin(a) * r)) * angles(t + i, t * 1.3, i), v(size, size, size), color or gold)
    end
end
-- Crystal: spires break out of the ground in a ring. age: seconds since the first one.
-- open: the direction from which the camera looks in; there the ring stays open.
function Genes.crystals(s, age, radius, tall, n, open)
    if age <= 0 then return end
    n = math.ceil((n or 16) * (.6 + .4 * s.draw.share))
    for i = 1, n do
        local a = i / n * tau + rand(i) * .3
        local r = radius * spread(i * 3, .82, 1.25)
        local up = Ease.back((age - rand(i * 7) * .22) / .34, 1.6)
        if age < rand(i * 7) * .22 or up <= .02 or math.cos(a - (open or 0)) > .55 then continue end
        local h = tall * spread(i * 11, .45, 1.15)
        local w = h * spread(i * 13, .17, .25)
        local lean = angles(0, a, 0) * angles(spread(i * 17, .12, .42), 0, 0)
        local at = s.frame * cf(math.sin(a) * r, -.4, math.cos(a) * r) * lean
        local shade = ice:Lerp(white, rand(i * 19) * .7)
        s.draw.part("Block", at * cf(0, h * .36 * up, 0) * angles(0, i, 0), v(w, h * .72 * up, w), shade, .22, s.draw.Flat, .12)
        -- A tapering tip out of two corner wedges.
        s.draw.part("Corner", at * cf(0, h * .72 * up + h * .13 * up, 0) * angles(0, i, 0), v(w, h * .28 * up, w), shade, .1, s.draw.Flat, .12)
        s.draw.part("Block", at * cf(0, h * .3 * up, 0) * angles(0, i, 0), v(w * .34, h * .7 * up, w * .34), ice, .1)
    end
end
-- Cosmic: stars come close and drift over the island.
function Genes.stars(s, t, k, radius, height)
    if k <= 0 then return end
    local n = math.floor(60 * s.draw.share) + 24
    for i = 1, n do
        local a = i * 2.399 + t * .03
        local up = rand(i * 3)
        local r = radius * math.sqrt(1 - up * up * .75) * spread(i * 5, .9, 1.25)
        local blink = .6 + .4 * math.sin(t * spread(i, 1.4, 3.4) + i)
        local size = spread(i * 7, .2, .62) * blink * math.clamp(k * 1.6 - rand(i) * .6, 0, 1)
        s.draw.part("Block", s.frame * cf(math.cos(a) * r, 6 + up * height, math.sin(a) * r) * angles(.78, a, .78), v(size, size, size), i % 4 == 0 and violet or white)
    end
end
-- Falling stars, one after the other. age: seconds since the first.
function Genes.meteors(s, age, n, center)
    for i = 1, n do
        local u = (age - (i - 1) * .27) / 1.05
        if u <= 0 or u >= 1 then continue end
        local from = (center or Vector3.zero) + v(spread(i, -60, 30), 74, spread(i * 3, -95, -50))
        local way = v(46, -34, spread(i * 5, -6, 16))
        local head = from + way * u
        s.draw.line(s.frame * (head - way.Unit * 15 * math.sin(u * math.pi)), s.frame * head, .5, i % 2 == 0 and violet or white, .15 + .6 * u)
        s.draw.part("Ball", s.frame * cf(head), v(1.1, 1.1, 1.1), white, u * .6)
    end
end

-- What that event sounds like, on top of the sound of the moment itself.
-- at: {night = when its sky opens, blow = the climax, thaw = when time runs again, hero = the last picture}
function Genes.cues(gene, at, list)
    local add = ({
        [2] = {{at.blow + .12, "Glow2", 1, 1.2}, {at.hero - .2, "Shimmer", 1, 1.25, 1.1}},
        [3] = {{at.blow + .3, "Heaven2", 1.2, 1, .9}, {at.blow + .42, "Bell", 1, .8, .7}, {at.hero + .1, "Bell2", .9, .9, 1}},
        [4] = {{at.blow + .16, "Ice", 1.3, .9}, {at.blow + .24, "Freeze", 1.4, .8}, {at.blow + .3, "Tone", 1.2, .6, 1.2}, {at.thaw, "IceBreak", 1.5, .9, .55}, {at.thaw, "BassFar", .9, 1}},
        [5] = {{at.night, "Magic", 1.2, .9, 7.6}, {at.night + .1, "Bell2", .8, 1.3, 1}, {at.hero - .4, "Fall", 1.1, 1}, {at.hero + .1, "Fall", .9, 1.2}, {at.hero + .7, "Fall", .8, .9}},
    })[gene]
    for _, cue in add or {} do table.insert(list, cue) end
    return list
end

return Genes
