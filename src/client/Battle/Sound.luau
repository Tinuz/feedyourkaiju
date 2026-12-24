-- Sound of a battle. Every blow sounds from where it falls. Recordings by Pro Sound Effects from the Creator Store.
-- {asset, level, speed, start}. level brings the recordings to the same loudness; start skips the silence before the
-- blow, so it falls together with the picture. Both were measured with tools/studio/sounds.py.
local bank = {
    Cannon = {{9114725471, .95, .8, .5}, {9114725473, .6, .78, .75}},
    Burst = {{9116357868, .8, .92, .04}, {9116358356, .75, .95, .16}},
    Launch = {{9126234246, .9, .85, .6}, {9114159112, 1.4, .8, .24}},
    Beam = {{9116235979, 1.3, .8, .38}, {9116228469, 1.2, .85, .4}},
    Boom = {{9117876774, .8, .85, .6}, {9117876706, .95, .85, .12}, {9117876319, .8, .85, .36}},
    BoomBig = {{9117876720, .95, .75, .24}, {9114224354, 1, .75, .01}},
    Pop = {{9114363424, 1.1, 1, 0}, {9114363548, 1.1, 1.05, 0}, {9114363540, 1.05, .95, .01}},
    Sub = {{9119661508, .95, .85, .13}, {9119661511, .95, .8, .1}},
    Crash = {{9116546593, .95, .85, .2}, {9116546326, .9, .8, .25}, {9116547012, 1, .85, .19}, {9116546594, .95, .9, .27}},
    Scrap = {{9118201896, .5, .9, .18}, {9118201328, 1.1, .85, .15}},
    Clang = {{9116673678, .3, .7, .02}, {9116673944, .35, .65, .02}, {9116673771, .3, .72, .02}},
    Ricochet = {{9118168612, .8, .9, .18}, {9118168610, .8, .95, .17}, {9118168943, .7, .85, .18}},
    Step = {{9125404769, .8, .85, .02}, {9125404774, .8, .8, .02}},
    Servo = {{9114852078, 1.2, .7, .13}, {9118329245, 2, .7, .1}},
    Charge = {{9116230464, .9, .6, .1}},
    Zap = {{9116277729, .8, .85, .08}, {9116275998, .8, .8, .1}},
    Rocks = {{9118633336, 1.8, .8, 0}, {9118586292, 1, .9, .1}},
    Collapse = {{9114224721, .8, .85, .02}, {9114224354, .8, .95, .01}},
    Hurt = {{9116302323, 1.6, .55, .04}, {9116302511, 1.2, .52, .11}, {9116302309, 1.9, .5, .07}},
    Roar = {{9113987603, 1.3, .8, .6}, {9113980319, 2.6, .72, .22}},
    Siren = {{9113073796, .8, 1, 1.4}, {9113073742, .75, .96, 1.2}},
    Distant = {{9113169429, .5, .9, .65}},
}
-- What gives way while the player is being warned: the rest carries the fight itself.
local background = {Siren = true, Distant = true, Scrap = true, Rocks = true}
local VOICES, SAME, GAP = 18, 3, .045
local FALLOFF = {[0] = 1, [80] = .9, [160] = .55, [300] = .16, [460] = 0}
local Sound = {}

function Sound.new(folder)
    local rng = Random.new()
    local voices, last, turn, duck = {}, {}, {}, 1
    local bank_ = {}
    local self = {played = {}}
    local function voice(asset)
        local list = bank_[asset] or {}
        bank_[asset] = list
        local oldest
        for _, one in list do
            if not one.player.IsPlaying then return one end
            if not oldest or one.at < oldest.at then oldest = one end
        end
        if #list >= 2 then return oldest end
        local part = Instance.new("Part")
        part.Name = "Voice"
        part.Anchored, part.Transparency, part.Size = true, 1, Vector3.one
        part.CanCollide, part.CanTouch, part.CanQuery, part.CastShadow = false, false, false, false
        local player, emitter, wire = Instance.new("AudioPlayer"), Instance.new("AudioEmitter"), Instance.new("Wire")
        player.Asset = "rbxassetid://" .. asset
        emitter:SetDistanceAttenuation(FALLOFF)
        wire.SourceInstance, wire.TargetInstance = player, emitter
        player.Parent, emitter.Parent, wire.Parent, part.Parent = part, part, part, folder
        local one = {player = player, part = part, at = 0}
        table.insert(list, one)
        table.insert(voices, one)
        return one
    end
    -- One voice of every recording is made now, so the first shot is not late.
    for _, list in bank do for _, cue in list do voice(cue[1]) end end

    -- loud: 1 is normal. pitch: 1 is normal, lower is heavier. seconds: how long it may last at most.
    function self.play(name, at, loud, pitch, seconds)
        local now = os.clock()
        if now - (last[name] or 0) < GAP then return end
        local busy, same = 0, 0
        for _, one in voices do
            if one.player.IsPlaying then
                busy += 1
                if one.name == name then same += 1 end
            end
        end
        if same >= SAME or busy >= VOICES then return end
        last[name] = now
        self.played[name] = (self.played[name] or 0) + 1
        local list = bank[name]
        turn[name] = (turn[name] or rng:NextInteger(0, #list - 1)) % #list + 1
        local cue = list[turn[name]]
        local one = voice(cue[1])
        one.name, one.at, one.level = name, now, cue[2] * (loud or 1)
        one.done = seconds and now + seconds
        one.part.Position = at
        one.player.Volume = math.min(3, one.level * (background[name] and duck or 1))
        one.player.PlaybackSpeed = cue[3] * (pitch or 1) * rng:NextNumber(.94, 1.06)
        one.player.TimePosition = cue[4]
        one.player:Play()
    end
    -- warned: the player is standing in a danger zone.
    function self.step(dt, warned)
        duck += ((warned and .35 or 1) - duck) * (1 - math.exp(-(warned and 9 or 1.6) * dt))
        local now = os.clock()
        for _, one in voices do
            if not one.player.IsPlaying then continue end
            local left = one.done and math.clamp((one.done - now) / 1.2, 0, 1) or 1
            if left == 0 then one.player:Stop()
            elseif left < 1 or background[one.name] then one.player.Volume = math.min(3, one.level * left * (background[one.name] and duck or 1)) end
        end
    end
    return self
end
Sound.Bank = bank
return Sound
