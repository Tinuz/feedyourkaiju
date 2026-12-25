local Players=game:GetService("Players")
local storage=game:GetService("ReplicatedStorage")
local C=require(storage.FeedYourKaijuShared.RampageConfig)
local remote=Instance.new("RemoteEvent")
remote.Name="Rampage"
local D=require(script.Parent.Destruction)
local A=require(script.Parent.Defense)
local DC=require(storage.FeedYourKaijuShared.DefenseConfig)
local Loot=require(script.Parent.RaidLoot)
local Profiles=require(script.Parent.Profile)
local T=require(storage.FeedYourKaijuShared.Threat)
local Lineage=require(storage.FeedYourKaijuShared.Lineage)
local Dynasty=require(script.Parent.Dynasty)
local Z=require(storage.FeedYourKaijuShared.Zones)
local Facility=require(script.Parent.Facility)
local Milestones=require(script.Parent.Milestones)
local Arena=require(storage.FeedYourKaijuShared.AttackWorlds.Arena)
local Battlefield=require(script.Parent.Battlefield)
local zero=Vector3.zero
local WAIT=20 -- a round starts when the client has its world on screen, and at the latest after this many seconds
-- One independent round per player.
local rounds,serial,lastStart={},0,{}
local function finish(s,reason)
    if not s or rounds[s.player]~=s then return end
    rounds[s.player]=nil
    if s.root.Parent then s.root.Anchored=s.wasAnchored end
    s.player:SetAttribute("Deployed",nil)
    s.player:SetAttribute("Fighter",nil)
    s.profile.endRaid=nil
    local result=Loot.settle(s,reason or "Defeated")
    -- Recovered loot arrives in the Loot Intake and can open new modules.
    local home=s.profile
    if result then
        -- Won, lost or left: it counts, and whoever fought rests.
        home.raids+=1
        home.place.set("Raids",home.raids)
        Dynasty.tire(home,s.fighter)
    end
    if result and not home.gone then
        for _,n in result.total do if n>0 then Milestones.mark(home,"FirstLoot") break end end
        if result.opened then
            Milestones.mark(home,"FirstVictory")
            Milestones.count(home,"Threat",result.opened,s.key)
        end
        Facility.sync(home)
    end
    if s.player.Parent then
        remote:FireClient(s.player,"End",s.id,result)
    end
    Battlefield.leave(s)
end

-- fighter: "Current" or the id of a Titan. threat: a level this player has opened.
local function begin(player,index,stats,zone,key,profile,look,fighter,threat,species)
    local char=player.Character
    local root=char and char:FindFirstChild("HumanoidRootPart")
    if not root or not char:FindFirstChildOfClass("Humanoid") or char.Humanoid.Health<=0 then return end
    serial+=1
    local arena=Arena.of(key)
    local s={player=player,root=root,wasAnchored=root.Anchored,arena=arena,hold=os.clock()+WAIT,
        id=serial,index=index,pos=arena.Start,yaw=arena.Yaw,vel=zero,dir=zero,last=-1,send=0,dead=0,sites={},cool={}}
    s.form=stats
    s.zone,s.key,s.profile,s.ticket=zone,key,profile,profile.token.."_"..serial
    s.threat,s.rules,s.fighter,s.cash=threat,T.rules(threat,key),fighter,0
    s.twist=s.rules.Twist or {}
    s.trait,s.fires=Lineage.read(look),{}
    profile.endRaid=function() finish(s,"Defeated") end
    s.started=os.clock()
    s.serial,s.level,s.nextSpawn,s.kills,s.dropId=0,1,0,0,0
    s.maxHP=stats.HP
    s.hp=s.maxHP
    s.pending,s.units,s.drops,s.bag={},{},{},{}
    s.notify=function(op,...) remote:FireClient(player,op,s.id,...) end
    s.onKill=function(e)
        if e.kind=="Guardian" then s.guardian=true end
        Loot.drop(s,e.kind,e.pos)
        Loot.cash(s,e.pos,nil,e.kind)
    end
    D.populate(s)
    rounds[player]=s
    root.Anchored=true
    Battlefield.enter(s)
    Milestones.mark(profile,"FirstDeployment")
    -- Everybody sees whether the Kaiju at home or the guard is away; which Titan went is for its owner.
    player:SetAttribute("Fighter",if fighter=="Current" then fighter elseif fighter==profile.guard then "Guard" else "Titan")
    player:SetAttribute("Deployed",true)
    remote:FireClient(player,"Begin",serial,index,s.form.Scale,s.maxHP,key,look,threat,species)
end

local function arena(s,p) return s.arena:Height(p.X,p.Z)~=nil end
local function move(s,dt,t)
    if t-s.last>.32 then s.dir=zero s.aim=nil end
    local speed=s.form.Speed*(s.attack and C.Attacks[s.attack.index].Slow or 1)
    local delta=s.dir*speed-s.vel
    local step=(s.dir.Magnitude>.01 and C.Acceleration or C.Brake)*dt
    s.vel+=delta.Magnitude>step and delta.Unit*step or delta
    local facing=s.aim or s.dir
    if not s.attack and facing.Magnitude>.01 then
        local diff=math.atan2(facing.X,-facing.Z)-s.yaw
        s.yaw+=math.clamp(math.atan2(math.sin(diff),math.cos(diff)),-C.Turn*dt,C.Turn*dt)
    end
    -- Water, hills and the end of the map have no floor. Along such an edge the Kaiju walks on.
    local p=s.pos+s.vel*dt
    if not arena(s,p) then
        local along,across=Vector3.new(p.X,0,s.pos.Z),Vector3.new(s.pos.X,0,p.Z)
        p=arena(s,along) and along or arena(s,across) and across or s.pos
    end
    p=D.slide(s,p)
    if arena(s,p) then s.pos=p end
end

-- A building fell: loot, and for an Aurora some health.
local function razed(s,b)
    local at=D.nearest(b,s.pos)
    Loot.drop(s,b.class,at)
    Loot.cash(s,at,b.max/s.rules.Building)
    if s.trait=="Aurora" and b.solid and s.hp<s.maxHP then
        local gain=math.min(s.maxHP-s.hp,math.round(s.maxHP*.03))
        s.hp+=gain
        s.notify("Heal",gain,b.pos)
    end
end
-- Burning ground of a Magma: hurts whatever stands in it, twice a second.
local Fire={Time=4,Tick=.5,Damage=11,Strike=16}
local function burn(s,t)
    for i=#s.fires,1,-1 do
        local fire=s.fires[i]
        if t>=fire.done then table.remove(s.fires,i) continue end
        if t<fire.next then continue end
        fire.next=t+Fire.Tick
        for _,e in table.clone(s.units) do
            if (e.pos-fire.pos).Magnitude<=fire.radius then A.hurt(s,e,Fire.Strike*s.form.Damage) end
        end
        local hits={}
        for _,b in D.within(s,fire.pos,fire.radius) do
            table.insert(hits,D.hit(s,b,math.round(Fire.Damage*s.form.Damage)))
            if b.hp==0 then razed(s,b) end
        end
        if #hits>0 then remote:FireClient(s.player,"Scorch",s.id,hits,s.dead) end
    end
end

local function impact(s,t)
    local attack=s.attack
    if not attack then return end
    local i=attack.index
    local def=C.Attacks[i]
    if not attack.hit and t>=attack.start+def.Wind then
        attack.hit=true
        local dir=C.forward(s.yaw)
        local damage=math.round(def.Damage*(i==3 and s.form.Power or s.form.Damage))
        local hits={}
        local enemy=A.strike(s,i,dir)
        if not (enemy and i==1) or s.trait=="Rift" then
            for _,b in D.targets(s,i,s.pos,dir) do
                table.insert(hits,D.hit(s,b,damage))
                if b.hp==0 then razed(s,b) end
            end
        end
        if i==2 and s.trait=="Magma" then
            local fire={pos=s.pos+dir*def.Range*s.form.Reach,radius=def.Width*s.form.Reach*.7,done=t+Fire.Time,next=t+Fire.Tick}
            table.insert(s.fires,fire)
            s.notify("Burn",fire.pos,fire.radius,Fire.Time)
        end
        remote:FireClient(s.player,"Impact",s.id,i,hits,s.dead,s.pos)
    end
    if t>=attack.start+def.Duration then s.attack=nil end
end

remote.OnServerEvent:Connect(function(player,op,id,arg,aim)
    local t=os.clock()
    local s=rounds[player]
    if op=="Deploy" and not s and t-(lastStart[player] or -1)>.4 then
        lastStart[player]=t
        local profile=Profiles.active[player]
        if not profile or not profile.place then return end
        local zone=type(arg)=="string" and Z.ById[arg]
        if profile.closing or profile.lost or profile.gone or not zone then return end
        local pick=type(aim)=="table" and aim or {}
        local threat=pick.threat==nil and 1 or pick.threat
        if type(threat)~="number" or threat%1~=0 or threat<1 or threat>profile.threat[arg] then return end
        -- The strongest Kaiju opens a zone; which one goes is up to the player.
        if not Z.open(arg,profile.town,function(key) return profile.threat[key] end) then return end
        if not Battlefield.has(arg) then warn("The world of "..arg.." is not in this place") return end
        local stats,look,index,fighter,species=Dynasty.fighter(profile,pick.fighter)
        if not stats or not Dynasty.rested(profile,fighter) then return end
        begin(player,index,stats,zone,arg,profile,look,fighter,threat,species)
        return
    end
    if not s or id~=s.id then return end
    if op=="Ready" and s.hold then
        s.hold=nil
        s.started=t
        -- The army is on its way: first the street is yours for a moment.
        s.nextSpawn=t+4.5
    elseif s.hold then
        return
    elseif op=="Return" and not s.attack and not s.extract then
        s.extract=t+s.zone.Extract
        s.dir=zero
        s.vel=zero
    elseif op=="Attack" and not s.extract and not s.attack and typeof(arg)=="number" and C.Attacks[arg] and t>=(s.cool[arg] or 0) then
        s.attack={start=t,index=arg}
        local cool=C.Attacks[arg].Cool*(arg==3 and s.trait=="Tide" and .6 or 1)
        s.cool[arg]=t+cool
        remote:FireClient(player,"Attack",id,arg,s.yaw,workspace:GetServerTimeNow(),cool)
    elseif op=="Move" and t-s.last>.015 and typeof(arg)=="Vector3" and arg.Magnitude<=1.01 then
        s.last=t
        s.dir=Vector3.new(arg.X,0,arg.Z)
        if s.dir.Magnitude>.1 then s.extract=nil end
        s.aim=if typeof(aim)=="Vector3" and aim.Magnitude<=1.01 then aim else nil
    end
end)
Players.PlayerRemoving:Connect(function(p) finish(rounds[p]) lastStart[p]=nil end)
local function step(s,dt)
    if not s.root.Parent or s.root.Parent~=s.player.Character or not s.root.Parent:FindFirstChildOfClass('Humanoid') or s.root.Parent.Humanoid.Health<=0 then finish(s) return end
    local t=os.clock()
    if s.hold then
        if t<s.hold then return end
        s.hold=nil
        s.started=t
    end
    move(s,math.min(dt,.06),t)
    impact(s,t)
    burn(s,t)
    if t>=(s.tick or 0) then
        s.tick=t+DC.Tick
        A.escalate(s,t)
        A.step(s,t,s.notify)
        Loot.pickup(s,t)
        Battlefield.follow(s)
        local data={}
        for _,e in s.units do
            table.insert(data,{id=e.id,kind=e.kind,hp=e.hp,max=e.max,pos=e.pos,state=e.state,target=e.target,
                guarded=e.guarded,back=e.back,remaining=math.max(0,e.untilAt-t),radius=e.radius})
        end
        s.notify("Defense",data,s.hp,s.level,s.extract and math.max(0,s.extract-t))
        if s.hp<=0 then finish(s,"Defeated") return end
        if s.extract and t>=s.extract then finish(s,"Extracted") return end
    end
    if t>=s.send then
        s.send=t+C.SendRate
        remote:FireClient(s.player,"Pose",s.id,s.pos,s.yaw)
    end
end
game:GetService("RunService").Heartbeat:Connect(function(dt)
    for _,s in table.clone(rounds) do
        -- A fault in one round ends that round and never the others.
        local ok,message=xpcall(step,debug.traceback,s,dt)
        if not ok then warn("Round "..s.id,message) finish(s) end
    end
end)
remote.Parent=storage
