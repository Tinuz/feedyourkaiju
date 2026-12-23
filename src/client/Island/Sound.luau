-- Local sources with distance falloff: surf at the beach and the arch, water at the falls, gulls over
-- the bay, the motor of the research boat and the deep breath of the crater. Creator Store recordings
-- by Pro Sound Effects. The game's own cues play in 2D and stay on top: this bed ducks for them.
local Layout = require(game.ReplicatedStorage.FeedYourKaijuShared.Layout)
local Data = require(game.ReplicatedStorage.FeedYourKaijuShared.Archipelago)
local v = Vector3.new
-- {asset, volume, speed, loop, distance -> loudness}
local sources = {
    Beach = {9119676800, .5, 1, true, {[0] = 1, [18] = .85, [45] = .4, [90] = .12, [150] = 0}},
    Arch = {9117131996, .42, .96, true, {[0] = 1, [20] = .8, [50] = .35, [110] = 0}},
    Falls = {9120550276, .46, 1, true, {[0] = 1, [16] = .8, [40] = .42, [80] = .14, [130] = 0}},
    Gulls = {9112870701, .2, 1, true, {[0] = 1, [60] = .7, [140] = .3, [260] = 0}},
    Motor = {9112750448, .5, 1.05, true, {[0] = 1, [40] = .7, [120] = .3, [260] = .06, [380] = 0}},
    Rumble = {9114223352, .5, .8, false, {[0] = 1, [150] = .8, [320] = .45, [600] = 0}},
}

return function(ctx)
    local Sound = {}
    local players, bed, paused = {}, 0, false
    local function anchor(name, at)
        local part = Instance.new("Part")
        part.Name = name .. "Source"
        part.Anchored = true
        part.CanCollide, part.CanTouch, part.CanQuery, part.CastShadow = false, false, false, false
        part.Transparency = 1
        part.Size = Vector3.one
        part.CFrame = ctx.origin * CFrame.new(at)
        part.Parent = ctx.folder
        return part
    end
    -- The volcano is too far away to hear, so its breath comes from closer by, out of the same direction.
    local crater = ctx.origin:PointToObjectSpace(v(table.unpack(Data.Crater)))
    local places = {
        Beach = anchor("Beach", Layout.Anchors.Jetty + v(0, -2, 0)),
        Gulls = anchor("Gulls", v(-30, 24, 110)),
        Motor = ctx.skiff,
        Rumble = anchor("Rumble", crater.Unit * 190),
    }
    -- Only the island that has a waterfall or an arch sounds like one.
    if ctx.coast == "Falls" then places.Falls = anchor("Falls", Layout.Anchors.Falls * v(1.9, 4, 8)) end
    if ctx.coast == "Arch" then places.Arch = anchor("Arch", Layout.Anchors.Arch.Position + v(0, 2, 0)) end
    for name, cue in sources do
        if not places[name] then continue end
        local player = Instance.new("AudioPlayer")
        player.Name = name
        player.Asset = "rbxassetid://" .. cue[1]
        player.PlaybackSpeed = cue[3]
        player.Looping = cue[4]
        player.Volume = 0
        local emitter = Instance.new("AudioEmitter")
        emitter:SetDistanceAttenuation(cue[5])
        emitter.Parent = places[name]
        local wire = Instance.new("Wire")
        wire.SourceInstance, wire.TargetInstance = player, emitter
        wire.Parent = player
        player.Parent = ctx.folder
        players[name] = player
        if cue[4] and name ~= "Motor" then player:Play() end
    end

    -- calm: 1 normally, lower while something important sounds.
    local motor, applied = 0, {}
    local function volume(name, level)
        level = math.round(level * 50) / 50
        if applied[name] == level then return end
        applied[name] = level
        players[name].Volume = level
    end
    function Sound.step(dt, calm)
        bed += (calm - bed) * (1 - math.exp(-(calm < bed and 9 or 1.4) * dt))
        local sailing = ctx.sailor ~= nil
        motor += ((sailing and 1 or 0) - motor) * (1 - math.exp(-1.2 * dt))
        if sailing and not players.Motor.IsPlaying then players.Motor:Play()
        elseif not sailing and motor < .02 and players.Motor.IsPlaying then players.Motor:Stop() end
        for name in players do volume(name, sources[name][2] * bed * (name == "Motor" and motor or 1)) end
    end
    function Sound.rumble()
        players.Rumble.TimePosition = 0
        players.Rumble:Play()
    end
    function Sound.pause()
        if paused then return end
        paused = true
        for _, player in players do player:Stop() end
    end
    -- Comes back from silence instead of at full strength.
    function Sound.resume()
        if not paused then return end
        paused, bed = false, 0
        for name, player in players do
            volume(name, 0)
            if sources[name][4] and name ~= "Motor" then player:Play() end
        end
    end
    return Sound
end
