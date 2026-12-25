local shared=game.ReplicatedStorage.FeedYourKaijuShared
local C=require(shared.DefenseConfig)
local F=require(shared.FeedingConfig)
local Profile=require(script.Parent.Profile)
local Dynasty=require(script.Parent.Dynasty)
local T=require(shared.Threat)
local S=require(shared.Research)
local Z=require(shared.Zones)
local Loot={}
-- The next element from the shuffled deck of this place, see Zones.
local function card(s)
    if not s.deck or #s.deck==0 then
        s.deck=table.clone(s.zone.Deck)
        for i=#s.deck,2,-1 do
            local j=math.random(i)
            s.deck[i],s.deck[j]=s.deck[j],s.deck[i]
        end
    end
    return table.remove(s.deck)
end
-- Until the first Kaiju has an element, a player only finds that of the place: one new thing at a time.
local function kind(s,what)
    if what~="Element" and what~="Main" then return what end
    if s.zone.Main and (what=="Main" or s.profile.raids==0 or s.profile.gen==1 and not s.profile.element) then return s.zone.Main end
    return card(s)
end
-- pos: where it lies. For a building that is the side the Kaiju came from.
function Loot.drop(s,source,pos)
    local rule=s.zone.Loot[source]
    if not rule then return end
    if math.random()>rule[2] and not (source=="House" and s.dropId==0) then return end
    local n=rule[3] or 1
    for i=1,n do
        s.dropId+=1
        local turn=i/n*math.pi*2
        local at=if n==1 then pos else pos+Vector3.new(math.cos(turn),0,math.sin(turn))*3.2
        local item={pos=at,kind=kind(s,rule[1]),ready=os.clock()+.65}
        s.drops[s.dropId]=item
        s.notify("Drop",s.dropId,item.kind,at)
    end
end
-- Dollars for a wreck, at once: nobody has to walk over them. strength: of a building, before the threat level.
function Loot.cash(s,pos,strength,unit)
    local n=if unit then Z.Bounty[unit] else strength*s.zone.Cash
    if not n then return end
    s.cash+=n
    s.notify("Cash",math.floor(n+.5),pos,math.floor(s.cash+.5))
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
        zone=s.key,threat=s.threat,cash=math.floor(s.cash+.5),extraCash=0}
    -- What was picked up is always kept. Only a safe return multiplies it, so coming home is worth the choice.
    if home and s.guardian then result.opened=Dynasty.victory(s.profile,s.key,s.threat) end
    result.hunt=s.profile.hunt
    local salvage=S.bonus("Salvage",s.profile.research.Salvage)
    if home then result.extraCash=math.max(0,math.floor(result.cash*(T.value(s.threat,"Credits",s.key)*salvage-1)+.5)) end
    Profile.money(s.profile,result.cash+result.extraCash)
    for _,k in F.Cargo do
        local n=s.bag[k] or 0
        local bonus=0
        if home then
            bonus=C.bonus(k,n,s.level,s.zone.Levels)
            bonus+=math.floor((n+bonus)*(T.value(s.threat,k,s.key)*(if F.element(k) then 1 else salvage)-1)+.5)
        end
        result.extra[k]=bonus
        result.total[k]=n+bonus
        Profile.cargo(s.profile,k,n+bonus)
    end
    return result
end
return Loot
