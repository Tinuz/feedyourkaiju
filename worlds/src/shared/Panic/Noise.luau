-- The sound of a street, with the Audio API: a day bed, a panic bed, and a small pool of voices in the world.
-- All recordings are free Pro Sound Effects from the Roblox library, or sounds the game already uses.
local SoundService = game:GetService("SoundService")

local Noise = {}
Noise.__index = Noise

local rng = Random.new()
local MOST = 11 -- voices in the street at the same time
-- id, loudness, pitch from and to, how long to keep it, the least time between two of them
local BANK = {
    Crash = {{9116546326, 9116546593, 9116547012}, .55, .9, 1.25, 3.2, .12},
    Skid = {{9113661517}, .32, .95, 1.2, 1.7, .25},
    Horn = {{9114402619, 9114402205, 9114402335}, .22, .75, 1.1, 1.7, .4},
    Yell = {{9114360647, 9114360476}, .26, 1.1, 1.55, 2.4, .3},
    Step = {{82235785832022}, .34, .5, .62, 1.6, .1},
    Slam = {{82235785832022}, .75, .7, .8, 3, .1},
    Claw = {{6241709963}, .42, .72, .82, 1.4, .1},
    Arc = {{77174423806230}, .45, .95, 1.05, 2.5, .1},
    Crack = {{9125467298}, .5, .75, .95, 2.5, .1},
    Wood = {{9120963933}, .45, .9, 1.15, 2.2, .2},
    Fall = {{9120878628}, .7, .7, .85, 6, .4},
    Roar = {{9113987603}, .8, .62, .7, 7, 1},
}
local BEDS = {
    Birds = {9112831284, .22, 1}, Wind = {9120610116, .05, .42}, Panic = {9118695820, 0, 1.06}, Siren = {9113073742, 0, 1},
}

local function wire(from: Instance, to: Instance)
    local w = Instance.new("Wire")
    w.SourceInstance, w.TargetInstance, w.Parent = from, to, from
end

function Noise.new(stage)
    local self = setmetatable({Stage = stage, Voices = {}, Beds = {}, Last = {}, Duck = 1, SirenLeft = 0}, Noise)
    local folder = Instance.new("Folder")
    folder.Name = "Noise"
    local out = Instance.new("AudioDeviceOutput")
    out.Parent = folder
    local bus = Instance.new("AudioFader")
    bus.Name = "Beds"
    bus.Parent = folder
    wire(bus, out)
    self.Bus = bus
    for name, b in BEDS do
        local p = Instance.new("AudioPlayer")
        p.Name, p.Asset, p.Looping, p.Volume, p.PlaybackSpeed = name, "rbxassetid://" .. b[1], true, b[2], b[3]
        p.Parent = folder
        wire(p, bus)
        self.Beds[name] = {Player = p, Want = b[2]}
        if b[2] > 0 then p:Play() end
    end
    local anchor = Instance.new("Part")
    anchor.Name = "Voices"
    anchor.Anchored, anchor.CanCollide, anchor.CanQuery, anchor.CanTouch, anchor.Transparency = true, false, false, false, 1
    anchor.Size, anchor.CFrame = Vector3.one, CFrame.new(stage.Origin.Position)
    anchor.Parent = folder
    -- Every recording has its own players, loaded before the first blow: a crash that comes a second late is no crash.
    self.All = {}
    for name, b in BANK do
        self.Voices[name] = {}
        for i = 1, if #b[1] == 1 then 2 else #b[1] do
            local at = Instance.new("Attachment")
            at.Parent = anchor
            local player = Instance.new("AudioPlayer")
            player.Name, player.Asset = name, "rbxassetid://" .. b[1][(i - 1) % #b[1] + 1]
            player.Parent = folder
            local emitter = Instance.new("AudioEmitter")
            emitter:SetDistanceAttenuation({[0] = 1, [40] = 1, [110] = .55, [230] = .16, [420] = 0})
            emitter.Parent = at
            wire(player, emitter)
            local voice = {At = at, Player = player, Busy = 0}
            table.insert(self.Voices[name], voice)
            table.insert(self.All, voice)
        end
    end
    folder.Parent = stage.Folder
    self.Folder = folder
    return self
end

function Noise:Play(name: string, at: Vector3, loud: number)
    local b, now = BANK[name], os.clock()
    if now - (self.Last[name] or 0) < b[6] then return end
    local busy = 0
    for _, v in self.All do if v.Busy > now then busy += 1 end end
    if busy >= MOST and name ~= "Roar" and name ~= "Fall" and name ~= "Slam" then return end
    -- The one that has been quiet the longest.
    local voice = nil
    for _, v in self.Voices[name] do if not voice or v.Busy < voice.Busy or v.Busy == voice.Busy and rng:NextNumber() < .5 then voice = v end end
    if voice.Busy > now + b[5] * .6 then return end
    self.Last[name] = now
    voice.Busy = now + b[5]
    voice.At.WorldPosition = at
    local p = voice.Player
    p:Stop()
    p.Volume, p.PlaybackSpeed, p.TimePosition = b[2] * loud, rng:NextNumber(b[3], b[4]), 0
    p:Play()
    local mark = voice.Busy
    task.delay(b[5], function() if voice.Busy == mark and p.Parent then p:Stop() end end)
end

function Noise:Yell(at: Vector3)
    self:Play("Yell", at, rng:NextNumber(.6, 1))
end

function Noise:Siren(seconds: number)
    self.SirenLeft = seconds
end

function Noise:Step(dt: number)
    local attack, loud = self.Stage.Attack, self.Stage.Crowd.Loud
    self.SirenLeft = math.max(0, self.SirenLeft - dt)
    self.Beds.Birds.Want = if attack then 0 else .22
    self.Beds.Wind.Want = .035 + .07 * self.Stage.Wind.Now
    self.Beds.Panic.Want = if attack then math.min(.34, loud * .022) else 0
    self.Beds.Siren.Want = if attack and self.SirenLeft > 0 then .13 else 0
    for _, b in self.Beds do
        local p = b.Player
        local v = p.Volume + (b.Want - p.Volume) * math.min(1, dt * 1.8)
        p.Volume = if v < .002 then 0 else v
        if v > .004 and not p.IsPlaying then p:Play() elseif v < .002 and p.IsPlaying then p:Stop() end
    end
    self.Duck = math.min(1, self.Duck + dt * .7)
    self.Bus.Volume = self.Duck
end

function Noise:Quiet(to: number)
    self.Duck = math.min(self.Duck, to)
end

function Noise:Reset()
    for _, v in self.All do v.Player:Stop(); v.Busy = 0 end
end

return Noise
