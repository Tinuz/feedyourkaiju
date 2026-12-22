local Players=game:GetService("Players")
local storage=game:GetService("ReplicatedStorage")
local C=require(storage.FeedYourKaijuShared.RampageConfig)
local plot=workspace:WaitForChild("ResearchPlot")
local remote=Instance.new("RemoteEvent")
remote.Name="Rampage"
local D=require(script.Parent.Destruction)
local A=require(script.Parent.Defense)
local DC=require(storage.FeedYourKaijuShared.DefenseConfig)
local Loot=require(script.Parent.RaidLoot)
local Profiles=require(script.Parent.Profile)
local P=require(storage.FeedYourKaijuShared.Progression)
local Z=require(storage.FeedYourKaijuShared.Zones)
local zero=Vector3.zero
local round,serial,lastStart=nil,0,-1
local function finish(reason)
    local s=round
    if not s then return end
    round=nil
    if s.root.Parent then s.root.Anchored=s.wasAnchored end
    s.player:SetAttribute("Deployed",nil)
    s.profile.endRaid=nil
    local result=Loot.settle(s,reason or "Defeated")
    if s.player.Parent then remote:FireClient(s.player,"End",s.id,result) end
end

local function begin(player,index,stats,zone,key,profile)
    local char=player.Character
    local root=char and char:FindFirstChild("HumanoidRootPart")
    if not root or not char:FindFirstChildOfClass("Humanoid") or char.Humanoid.Health<=0 then return end
    serial+=1
    local s={player=player,root=root,wasAnchored=if round then round.wasAnchored else root.Anchored,
        id=serial,index=index,pos=C.Start,yaw=0,vel=zero,dir=zero,last=-1,send=0,dead=0,sites={},cool={}}
    s.form=stats
    s.zone,s.profile,s.ticket=zone,profile,profile.token.."_"..serial
    profile.endRaid=function() if round==s then finish("Defeated") end end
    s.started=os.clock()
    s.serial,s.level,s.nextSpawn,s.kills,s.dropId=0,1,0,0,0
    s.maxHP=stats.HP
    s.hp=s.maxHP
    s.pending,s.units,s.drops,s.bag={},{},{},{}
    s.notify=function(op,...) remote:FireClient(player,op,s.id,...) end
    s.onKill=function(e)
        if e.kind=="Guardian" then s.guardian=true end
        Loot.drop(s,e.kind,e.pos)
    end
    D.populate(s)
    round=s
    root.Anchored=true
    player:SetAttribute("Deployed",true)
    remote:FireClient(player,"Begin",serial,index,s.form.Scale,s.maxHP,key)
end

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
    local p=s.pos+s.vel*dt
    local r=C.Limit-s.form.Radius
    s.pos=D.slide(s,Vector3.new(math.clamp(p.X,-r,r),0,math.clamp(p.Z,-r,r)))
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
        if not (enemy and i==1) then
            for _,b in D.targets(s,i,s.pos,dir) do
                table.insert(hits,D.hit(s,b,damage,s.pos))
                if b.hp==0 then Loot.drop(s,s.zone.Sites[b.id][1],b.pos) end
            end
        end
        remote:FireClient(s.player,"Impact",s.id,i,hits,s.dead,s.pos)
    end
    if t>=attack.start+def.Duration then s.attack=nil end
end

remote.OnServerEvent:Connect(function(player,op,id,arg,aim)
    if player.UserId~=plot:GetAttribute("OwnerId") then return end
    local t=os.clock()
    if op=="Deploy" and not round and not plot:GetAttribute("Busy") and t-lastStart>.4 then
        lastStart=t
        local profile=Profiles.active[player]
        local zone=type(arg)=="string" and Z[arg]
        if not profile or profile.closing or profile.lost or profile.stage<3 or not zone then return end
        local stats=P.stats(profile.xp,profile.stage)
        if stats.Category<zone.Category then return end
        begin(player,profile.stage-2,stats,zone,arg,profile)
        return
    end
    local s=round
    if not s or player~=s.player or id~=s.id then return end
    if op=="Return" and not s.attack and not s.extract then
        s.extract=t+s.zone.Extract
        s.dir=zero
        s.vel=zero
    elseif op=="Attack" and not s.extract and not s.attack and typeof(arg)=="number" and C.Attacks[arg] and t>=(s.cool[arg] or 0) then
        s.attack={start=t,index=arg}
        s.cool[arg]=t+C.Attacks[arg].Cool
        remote:FireClient(player,"Attack",id,arg,s.yaw,workspace:GetServerTimeNow())
    elseif op=="Move" and t-s.last>.015 and typeof(arg)=="Vector3" and arg.Magnitude<=1.01 then
        s.last=t
        s.dir=Vector3.new(arg.X,0,arg.Z)
        if s.dir.Magnitude>.1 then s.extract=nil end
        s.aim=if typeof(aim)=="Vector3" and aim.Magnitude<=1.01 then aim else nil
    end
end)
Players.PlayerRemoving:Connect(function(p) if round and round.player==p then finish() end end)
game:GetService("RunService").Heartbeat:Connect(function(dt)
    local s=round
    if not s then return end
    if not s.root.Parent or s.root.Parent~=s.player.Character or not s.root.Parent:FindFirstChildOfClass('Humanoid') or s.root.Parent.Humanoid.Health<=0 then finish() return end
    local t=os.clock()
    move(s,math.min(dt,.06),t)
    impact(s,t)
    if t>=(s.tick or 0) then
        s.tick=t+DC.Tick
        A.escalate(s,t)
        A.step(s,t,s.notify)
        Loot.pickup(s,t)
        local data={}
        for _,e in s.units do
            table.insert(data,{id=e.id,kind=e.kind,hp=e.hp,pos=e.pos,state=e.state,target=e.target,
                guarded=e.guarded,remaining=math.max(0,e.untilAt-t),radius=e.radius})
        end
        s.notify("Defense",data,s.hp,s.level,s.extract and math.max(0,s.extract-t))
        if s.hp<=0 then finish("Defeated") return end
        if s.extract and t>=s.extract then finish("Extracted") return end
    end
    if t>=s.send then
        s.send=t+C.SendRate
        remote:FireClient(s.player,"Pose",s.id,s.pos,s.yaw)
    end
end)
remote.Parent=storage
