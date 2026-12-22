local shared=game.ReplicatedStorage.FeedYourKaijuShared
local C=require(shared.DefenseConfig)
local F=require(shared.FeedingConfig)
local Loot={}
function Loot.drop(s,source,pos)
    local rule=s.zone.Loot[source]
    if not rule then return end
    if math.random()>rule[2] and not (source=="Cottage" and s.dropId==0) then return end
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
            local first=not s.player:GetAttribute("Seen"..k)
            s.player:SetAttribute("Seen"..k,true)
            s.notify("Pickup",id,k,s.bag[k],first)
        end
    end
end
function Loot.settle(s,reason)
    if s.settled or s.profile.data.lastRaid==s.ticket then return end
    s.settled=true
    s.profile.data.lastRaid=s.ticket
    s.profile.data.guardian=s.guardian or s.profile.data.guardian
    s.profile.dirty=true
    local result={reason=reason,dead=s.dead,kills=s.kills,guardian=s.guardian,level=s.level,base=s.bag,extra={},total={}}
    for _,k in F.Cargo do
        local n=s.bag[k] or 0
        local bonus=reason=="Extracted" and C.bonus(k,n,s.level,s.zone.Levels) or 0
        result.extra[k]=bonus
        result.total[k]=n+bonus
        local key="Cargo"..k
        s.player:SetAttribute(key,(s.player:GetAttribute(key) or 0)+n+bonus)
    end
    return result
end
return Loot
