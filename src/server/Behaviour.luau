local C=require(game.ReplicatedStorage.FeedYourKaijuShared.FeedingConfig)
local Layout=require(game.ReplicatedStorage.FeedYourKaijuShared.Layout)
local B=C.Behaviour
local rng=Random.new()

-- Share intent, not frame-by-frame animation, across observers.
-- Goals are offsets in the feeding frame of the plot (see Layout.FeedFrame).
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
    if s.busy then choose("Eating",0,0,.2) return end
    if t<(s.cheer or 0) then choose("Roaring",0,0,.15) return end
    if s.nest then
        -- The very first hatchling waits in its nest for its first bite, or until the player walks off with it.
        local far=root and (place.point(root.Position)-Layout.Egg.Position).Magnitude>B.Nest
        if s.xp==0 and not far then choose("Anticipation",0,0,.25) return end
        s.nest=false
        place.set("Nest",false)
    end
    if t<(s.happy or 0) then choose("Satisfied",0,0,.15) return end
    if near and #s.bag>0 then choose("Anticipation",math.clamp(delta.X*.25,-2,2),0,.25) return end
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
    elseif a<p.Roar+p.Rest and t>=(s.rest or 0) then
        s.rest=t+B.RestCooldown
        choose("Resting",goal.X,goal.Z,pause+B.RestExtra)
    elseif s.intent~="Roaming" and rng:NextNumber()<p.Wander then
        local x=rng:NextNumber(-p.Range,p.Range)
        local z=-rng:NextNumber(.1,1)*p.Range
        choose("Roaming",x,z,(goal-Vector3.new(x,0,z)).Magnitude/p.Speed+pause*.5)
    else
        choose("Idle",goal.X,goal.Z,pause)
    end
end
