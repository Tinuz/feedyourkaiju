-- Sound of a reveal. Recordings from the Creator Store by Pro Sound Effects and APM. The sequence gives a list
-- of cues in story time; a cue that a skip jumps over is never played.
local Content = game:GetService("ContentProvider")
local Score = {}

-- {asset, volume, speed}. Volume is the level at which it sits right against the others.
local bank = {
    Heart = {9119872797, .9, 1}, HeartLow = {9119874551, .9, .8},
    Crack1 = {9113959343, .55, 1}, Crack2 = {9113959332, .6, 1}, Crack3 = {9113959737, .6, 1}, Shell = {9120490790, .7, 1},
    Chirp1 = {9118862378, .4, 1.5}, Chirp2 = {9118861395, .4, 1.45}, Baby = {820661880, .5, 1.35}, Spark = {9116276051, .35, 1.4},
    Tick = {9114592245, .16, 1.6}, Knock = {9113959737, .4, .75},
    Roar = {9125467848, 1, .82}, RoarBig = {9113980507, 1, .8}, RoarDeep = {9113985445, 1, .72}, Growl = {9113980319, .7, .75},
    Bass = {9125484743, .95, 1}, BassLoud = {9125484367, .7, .9}, BassFar = {9125404320, .8, 1}, Boom = {9114224432, .8, .9}, Drop = {9043357191, .85, 1}, SubBoom = {9043340893, .85, 1},
    Step = {9116478162, .95, .85}, StepSoft = {9114079968, .8, .8}, Bone = {9113540085, .5, .8}, Groan = {9116638731, .4, .7},
    Rumble = {9113221683, .7, .8}, Rocks = {9118690424, .6, .9}, Slide = {9113220677, .6, .9}, Loose = {9116327452, .45, 1},
    Wave = {9120610525, .8, .9}, Splash = {9119476515, .8, .85}, Rain = {9120617557, .5, 1}, Thunder = {9126099928, .9, 1}, Thunder2 = {6734393210, .8, 1},
    Arc = {9116274992, .4, 1}, Arc2 = {9114238115, .4, 1}, Zap = {9116275998, .5, .9}, Zap2 = {9116276051, .5, .8},
    Suck = {9118808233, .7, .8}, Suck2 = {9118808257, .7, .7}, Warp = {9126102430, .6, .8}, Blade = {9116913051, .5, .8}, Whoosh = {9125647872, .6, .7}, Fire = {9114442249, .7, .8},
    Hum = {9113731775, .5, 1}, Tone = {9120120782, .4, 1}, Heaven = {9114791276, .45, 1}, Heaven2 = {9114791478, .45, 1}, Bell = {9119447936, .4, 1}, Bell2 = {9119448154, .4, 1},
    Glow = {9116394545, .5, 1}, Glow2 = {9116395089, .5, 1}, Shimmer = {9116420641, .4, 1}, Fall = {9116418035, .45, 1},
    Ice = {9114858761, .6, 1}, Freeze = {9125611312, .4, 1}, IceBreak = {9114858583, .5, 1}, Glass = {9114592245, .4, .8}, Gulls = {9125739054, .3, 1},
    Rise = {1843084012, .5, 1}, RiseFast = {1843084040, .5, 1}, Swell = {1843084109, .55, 1}, Styx = {9039693546, .45, 1},
    Choir = {1842854092, .5, 1}, Magic = {1842073933, .45, 1}, Hit = {1842491921, .7, 1}, Hit2 = {1837083208, .7, 1}, HitDark = {1836892722, .6, 1},
    Hero = {1842059931, .5, 1}, Hero2 = {9042915203, .5, 1}, HeroEmber = {9046337801, .55, 1}, HeroVoid = {9039915080, .55, 1}, HeroChoir = {1846902441, .55, 1}, HeroSea = {1845405507, .5, 1},
}

local folder, bus
local players = {}
local function setup()
    if folder then return end
    folder = Instance.new("Folder")
    folder.Name = "RevealSound"
    folder.Parent = game.Players.LocalPlayer:WaitForChild("PlayerGui")
    bus = Instance.new("AudioFader")
    bus.Parent = folder
    local output = Instance.new("AudioDeviceOutput")
    output.Parent = folder
    local wire = Instance.new("Wire")
    wire.SourceInstance, wire.TargetInstance = bus, output
    wire.Parent = folder
end
-- Two voices per recording, so a repeated heartbeat does not cut itself off.
local function voice(name)
    setup()
    local list = players[name]
    if not list then
        list = {next = 0}
        for i = 1, 2 do
            local player = Instance.new("AudioPlayer")
            player.Name = name
            player.Asset = "rbxassetid://" .. bank[name][1]
            player.Parent = folder
            local wire = Instance.new("Wire")
            wire.SourceInstance, wire.TargetInstance = player, bus
            wire.Parent = player
            list[i] = player
        end
        players[name] = list
    end
    list.next = list.next % 2 + 1
    return list[list.next]
end

-- What every moment needs, so it can be ready before it is asked for. Studio warns when a cue is missing here.
local needs = {
    Discovery = "Bass Bell Glow Glow2 Heart Heaven2 HeroChoir Hit2 Hum Ice IceBreak Magic Shimmer SubBoom Tone",
    Birth = "Baby BassFar Chirp1 Chirp2 Crack1 Crack2 Crack3 Glow Glow2 Heart Heaven Hum Knock Loose Shell Shimmer Spark",
    Awakening = "Bass BassFar BassLoud Bone Crack2 Crack3 Groan Growl Gulls HeartLow Hero2 Loose Rise Roar RoarBig Rumble Slide Step Whoosh Zap2",
    Tide = "Arc Arc2 Bass BassLoud Bone Boom Crack3 Growl HeroSea Hit Rain Rise RoarBig Rumble Splash Step Suck2 Thunder Thunder2 Wave Zap Zap2",
    Rift = "Bass BassFar BassLoud Blade Drop Groan Growl HeroVoid Hum RoarBig RoarDeep Rocks Shimmer Step Suck Suck2 Swell Tick Tone Warp Whoosh",
    Magma = "BassFar BassLoud Bone Boom Crack1 Crack3 Fire Groan Growl HeroEmber RoarBig Rocks Rumble Slide Step Styx SubBoom Tick",
    Aurora = "BassLoud Bell Bell2 Choir Fall Glow Glow2 Gulls Heart Heaven Heaven2 HeroChoir Hit2 Magic RoarBig Shimmer Step SubBoom",
    Glowing = "Glow2 Shimmer",
    Golden = "Bell Bell2 Heaven2",
    Crystal = "BassFar Freeze Ice IceBreak Tone",
    Cosmic = "Bell2 Fall Glow Magic",
}
-- Loads the recordings of coming moments in good time and lets go of the others.
function Score.prepare(kinds)
    local wanted, list = {}, {}
    for _, kind in kinds do
        for name in (needs[kind] or ""):gmatch("%w+") do wanted[name] = true end
    end
    for name, old in players do
        if wanted[name] or old[1].IsPlaying or old[2].IsPlaying then continue end
        old[1]:Destroy()
        old[2]:Destroy()
        players[name] = nil
    end
    for name in wanted do
        voice(name)
        table.insert(list, players[name][1])
    end
    task.spawn(function() pcall(Content.PreloadAsync, Content, list) end)
end

-- cues: {{moment, name, volume?, speed?, start?}, ...}. The name "-" is silence: all that sounds fades out in
-- `volume` seconds. ... : the lists in `needs` that this moment was prepared with.
local current
function Score.new(cues, ...)
    setup()
    if current then current.leave() end
    bus.Volume = 1
    if game:GetService("RunService"):IsStudio() then
        local ready = {}
        for _, kind in {...} do for name in needs[kind]:gmatch("%w+") do ready[name] = true end end
        for _, cue in cues do if cue[2] ~= "-" and not ready[cue[2]] then warn("Reveal sound not prepared: " .. cue[2]) end end
    end
    local score, playing, done, fading = {}, {}, {}, {}
    local function quiet(at, long)
        for player in playing do if player.IsPlaying and not fading[player] then fading[player] = {player.Volume, at, long} end end
    end
    -- Plays what lies between the last moment and this one. leap: the film jumped, what sounded belongs to the past.
    function score.step(from, to, leap)
        if leap then quiet(to, .18) end
        for i, cue in cues do
            if cue[2] == "-" and not done[i] and cue[1] > from and cue[1] <= to then
                done[i] = true
                quiet(cue[1], cue[3])
            end
        end
        for player, fade in fading do
            local k = 1 - (to - fade[2]) / fade[3]
            if k <= 0 then
                player:Stop()
                fading[player] = nil
            else player.Volume = fade[1] * k end
        end
        for i, cue in cues do
            if not done[i] and cue[2] ~= "-" and cue[1] > from and cue[1] <= to then
                done[i] = true
                local spec = bank[cue[2]]
                local player = voice(cue[2])
                fading[player] = nil
                player.Volume = math.min(3, spec[2] * (cue[3] or 1))
                player.PlaybackSpeed = spec[3] * (cue[4] or 1)
                player.TimePosition = cue[5] or 0
                player:Play()
                playing[player] = true
            end
        end
    end
    -- The end, or a new reveal that takes the bus over from one that is still fading.
    function score.leave()
        if score.gone then return end
        score.gone = true
        for player in playing do player:Stop() end
        if current == score then current = nil end
    end
    function score.stop(fade)
        task.spawn(function()
            local began, start = os.clock(), bus.Volume
            while os.clock() - began < fade and not score.gone do
                bus.Volume = start * (1 - (os.clock() - began) / fade)
                task.wait()
            end
            score.leave()
        end)
    end
    current = score
    return score
end

return Score
