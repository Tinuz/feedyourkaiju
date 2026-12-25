local shared=game.ReplicatedStorage.FeedYourKaijuShared
local C=require(shared.DefenseConfig)
local F=require(shared.FeedingConfig)
local Profile=require(script.Parent.Profile)
local Dynasty=require(script.Parent.Dynasty)
local T=require(shared.Threat)
local S=require(shared.Research)
local Loot={}
-- pos: where it lies. For a building that is the side the Kaiju came from.
function Loot.drop(s,source,pos)
    local rule=s.zone.Loot[source]
    if not rule then return end
    if math.random()>rule[2] and not (source=="House" and s.dropId==0) then return end
    s.dropId+=1
    local item={pos=pos,kind=rule[1],ready=os.clock()+.65}
    s.drops[s.dropId]=item
    s.notify("Drop",s.dropId,item.kind,pos)
end
function Loot.pickup(s,t)
    for id,item in s.drops do
        if t>=item.ready and (item.pos-s.pos).Magnitude<=s.form.Radius+C.Pickup then
            s.drops[id]=nil
            local k=item.kind
            s.bag[k]=(s.bag[k] or 0)+1
            s.notify("Pickup",id,k,s.bag[k],Profile.discover(s.profile,k))
        end
    end
end
function Loot.settle(s,reason)
    if s.settled or s.profile.data.lastRaid==s.ticket then return end
    s.settled=true
    s.profile.data.lastRaid=s.ticket
    s.profile.data.guardian=s.guardian or s.profile.data.guardian
    s.profile.dirty=true
    local home=reason=="Extracted"
    local result={reason=reason,dead=s.dead,kills=s.kills,guardian=s.guardian,level=s.level,base=s.bag,extra={},total={},
        zone=s.key,threat=s.threat}
    -- What was picked up is always kept. Only a safe return multiplies it, so coming home is worth the choice.
    if home and s.guardian then result.opened=Dynasty.victory(s.profile,s.key,s.threat) end
    result.hunt=s.profile.hunt
    local salvage=S.bonus("Salvage",s.profile.research.Salvage)
    for _,k in F.Cargo do
        local n=s.bag[k] or 0
        local bonus=0
        if home then
            bonus=C.bonus(k,n,s.level,s.zone.Levels)
            bonus+=math.floor((n+bonus)*(T.value(s.threat,k,s.key)*salvage-1)+.5)
        end
        result.extra[k]=bonus
        result.total[k]=n+bonus
        Profile.cargo(s.profile,k,n+bonus)
    end
    return result
end
return Loot
