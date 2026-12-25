local C=require(game.ReplicatedStorage.FeedYourKaijuShared.FeedingConfig)
local B=C.Behaviour
local rng=Random.new()

-- Share intent, not frame-by-frame animation, across observers.
-- Goals are offsets in the feeding frame of the plot (see Layout.FeedFrame): zero is the middle of the station.
return function(s,t)
    if s.stage==1 then return end
    local p=B[s.stage]
    local root=s.player.Character and s.player.Character:FindFirstChild("HumanoidRootPart")
    local place=s.place
    local delta=root and place.feed:PointToObjectSpace(root.Position)-Vector3.new(5,0,3)
    local near=delta and delta.Magnitude<C.NoticeRadius
    local function choose(state,x,z,duration)
        s.intent=state
        s.untilTime=t+duration
        place.set("Goal",Vector3.new(x,0,z))
        place.set("Mood",state)
    end
    if t<(s.cheer or 0) then choose("Roaring",0,0,.15) return end
    -- A mech in front of it, energy on its way or an attack to sleep off: then its place is on the station.
    if s.mech then choose("Anticipation",0,0,.25) return end
    if s.rest[s.kaiju.id] and s.rest[s.kaiju.id]>os.time() then choose("Resting",0,0,.5) return end
    if t<(s.charged or 0)+B.Stay then choose("Charging",0,0,.25) return end
    if t<(s.untilTime or 0) and not (near and not s.near) then return end
    s.near=near
    local a=rng:NextNumber()
    local pause=rng:NextNumber(p.Pause[1],p.Pause[2])
    local goal=place.get("Goal") or Vector3.zero
    if near and rng:NextNumber()<p.Curiosity and s.intent~="Curiosity" then
        choose("Curiosity",math.clamp(delta.X*.65,-p.Range,p.Range),0,pause+B.CuriosityExtra)
    elseif a<p.Roar and t>=(s.roar or 0) then
        s.roar=t+B.RoarCooldown
        choose("Roaring",goal.X,goal.Z,B.RoarDuration)
    elseif a<p.Roar+p.Rest and t>=(s.nap or 0) then
        s.nap=t+B.RestCooldown
        choose("Resting",goal.X,goal.Z,pause+B.RestExtra)
    elseif s.intent~="Roaming" and rng:NextNumber()<p.Wander then
        local x=rng:NextNumber(-p.Range,p.Range)
        local z=-rng:NextNumber(.1,1)*p.Range
        choose("Roaming",x,z,(goal-Vector3.new(x,0,z)).Magnitude/p.Speed+pause*.5)
    else
        choose("Idle",goal.X,goal.Z,pause)
    end
end
