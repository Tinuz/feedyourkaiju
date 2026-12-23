local C=require(game.ReplicatedStorage.FeedYourKaijuShared.DefenseConfig)
local RC=require(game.ReplicatedStorage.FeedYourKaijuShared.RampageConfig)
local v=Vector3.new
local A={}

-- Segment vs expanded building footprints. Re-evaluated as buildings fall.
local function clear(s,a,b,pad)
    local d=b-a
    for _,m in s.sites do
        if m.hp<=0 then continue end
        local x,z=m.pos.X-a.X,m.pos.Z-a.Z
        local w,h=m.hx+pad,m.hz+pad
        local dx=math.abs(d.X)<.00001 and .00001 or d.X
        local dz=math.abs(d.Z)<.00001 and .00001 or d.Z
        local x1,x2=(x-w)/dx,(x+w)/dx
        local z1,z2=(z-h)/dz,(z+h)/dz
        if math.max(0,math.min(x1,x2),math.min(z1,z2))<=math.min(1,math.max(x1,x2),math.max(z1,z2)) then return false end
    end
    return true
end
A.clear=clear

-- Only search for a detour when a straight path is obstructed.
local function detour(s,e,r)
    local queue={{pos=e.pos}}
    local seen={}
    for i=1,240 do
        local node=queue[i]
        if not node then break end
        if node.first and clear(s,node.pos,s.pos,r) then return node.first end
        local angle=math.atan2(s.pos.X-node.pos.X,s.pos.Z-node.pos.Z)
        for _,j in {0,1,-1,2} do
            local a=(math.round(angle/(math.pi/2))+j)*math.pi/2
            local to=node.pos+v(math.round(math.sin(a))*5,0,math.round(math.cos(a))*5)
            local key=math.round(to.X)*300+math.round(to.Z)
            if not seen[key] and math.max(math.abs(to.X),math.abs(to.Z))<92 and clear(s,node.pos,to,r) then
                seen[key]=true
                table.insert(queue,{pos=to,first=node.first or to})
            end
        end
    end
end

function A.spawn(s,kind,t)
    local spec=C.Kinds[kind]
    local pos
    for j=1,48 do
        local p=s.pos+RC.forward(j*2.4+s.serial*1.7)*(41+j%4*6)
        if math.max(math.abs(p.X),math.abs(p.Z))>90 or not clear(s,p,p,spec.Size) then continue end
        local free=true
        for _,other in s.units do if (p-other.pos).Magnitude<10 then free=false end end
        if not free then continue end
        pos=p
        if clear(s,p,s.pos,0) then break end
    end
    if not pos then return end
    s.serial+=1
    local hp=math.round(spec.HP*s.rules.HP*(s.twist.HP or 1))
    s.units[s.serial]={kind=kind,id=s.serial,pos=pos,hp=hp,max=hp,state="Arrival",untilAt=t+.65,side=s.serial%2==0 and 1 or -1}
    return true
end

local function steer(s,e,spec,t,delta,dist)
    local visible=clear(s,e.pos,s.pos,0)
    local dir=dist>.01 and delta.Unit or Vector3.xAxis
    local side=v(-dir.Z,0,dir.X)*e.side
    local desired=dir
    local speed=spec.Speed
    e.state="Approach"
    if not visible then
        if t>=(e.repath or 0) then
            e.via=detour(s,e,spec.Size)
            e.repath=t+.65
        end
        if e.via and (e.via-e.pos).Magnitude>.5 then desired=(e.via-e.pos).Unit else desired=side end
        e.state="Flank"
    elseif dist<spec.Range*.56 and e.kind~="Guardian" and t<(e.evade or 0) then
        desired=-dir+side*.6
        e.state="Evade"
    elseif dist<spec.Range then
        e.state="Aim"
        e.target=s.pos
        local attack=spec.Punch and dist<spec.Punch.Range and spec.Punch or spec
        e.wind=attack.Wind
        e.radius=attack.Radius*(s.twist.Radius or 1)
        e.damage=attack.Damage*s.rules.Damage
        e.untilAt=t+e.wind
        return
    end
    for _,other in s.units do
        local gap=e.pos-other.pos
        if gap.Magnitude>.01 and gap.Magnitude<9 then desired+=gap.Unit*(9-gap.Magnitude)/5 end
    end
    for _,vec in {desired,side,-side} do
        if vec.Magnitude<.01 then continue end
        local p=e.pos+vec.Unit*speed*C.Tick
        if math.max(math.abs(p.X),math.abs(p.Z))<92 and clear(s,e.pos,p,spec.Size) then e.pos=p return end
    end
    e.side*=-1
end

function A.escalate(s,t)
    local score=s.dead*C.BuildingPoints+s.kills*C.KillPoints+math.min(C.TimeCap,(t-s.started)*C.TimeRate*(s.twist.Rate or 1))
    while s.zone.Levels[s.level+1] and score>=s.zone.Levels[s.level+1][1] do
        s.level+=1
        for _,kind in s.zone.Levels[s.level][5] do table.insert(s.pending,kind=="Guardian" and 1 or #s.pending+1,kind) end
        if s.twist.Escort then table.insert(s.pending,s.twist.Escort) end
        s.notify("Level",s.level)
    end
    local reserve=s.zone.Reserve
    if reserve and not s.reserve and s.dead>=reserve.At then
        s.reserve=true
        for _,kind in reserve.Group do table.insert(s.pending,kind) end
    end
    local n=0
    for _ in s.units do n+=1 end
    local cap=s.zone.Levels[s.level][4]
    if cap>0 then cap+=s.twist.Cap or 0 end
    if n<cap and s.pending[1] and t>=s.nextSpawn then
        if A.spawn(s,s.pending[1],t) then
            table.remove(s.pending,1)
            s.nextSpawn=t+s.zone.Delay*(s.twist.Delay or 1)
        end
    end
end

function A.step(s,t,notify)
    for _,e in s.units do
        local spec=C.Kinds[e.kind]
        e.guarded=false
        if not spec.Aura then
            for _,ally in s.units do
                local range=C.Kinds[ally.kind].Aura
                if range and (ally.pos-e.pos).Magnitude<=range then e.guarded=true break end
            end
        end
        if e.state=="Aim" then
            if t>=e.untilAt then
                local hit=(s.pos-e.target).Magnitude<=e.radius and clear(s,e.pos,s.pos,0)
                if hit then
                    s.hp=math.max(0,s.hp-math.round(e.damage*(1-s.form.Resist)))
                    s.extract=nil
                end
                notify("Shot",e.id,e.target,hit and math.round(e.damage*(1-s.form.Resist)) or 0,e.kind)
                e.state="Recover"
                e.untilAt=t+spec.Rest
                e.evade=e.untilAt+1.1
                e.side*=-1
            end
        elseif (e.state~="Arrival" and e.state~="Recover") or t>=e.untilAt then
            local delta=s.pos-e.pos
            steer(s,e,spec,t,delta,delta.Magnitude)
        end
    end
end

-- Damage to one vehicle, whatever caused it.
function A.hurt(s,e,damage)
    if e.guarded then damage*=.35 end
    damage=math.round(damage)
    e.hp=math.max(0,e.hp-damage)
    if e.hp==0 then
        s.units[e.id]=nil
        s.kills+=1
        s.onKill(e)
    end
    s.notify("Strike",e.id,e.hp,damage,e.pos)
end

function A.strike(s,i,dir)
    local def=RC.Attacks[i]
    local reach=def.Range*s.form.Reach
    local hits={}
    for _,e in s.units do
        local spec=C.Kinds[e.kind]
        local d=e.pos-s.pos
        local along=d:Dot(dir)
        local side=(d-dir*along).Magnitude
        local contact=if i==2 then (d-dir*reach).Magnitude<=def.Width*s.form.Reach+spec.Size
            else along>=-spec.Size and along<=reach+spec.Size and side<=def.Width*s.form.Reach+spec.Size
        if contact and clear(s,s.pos,e.pos,0) then table.insert(hits,e) end
    end
    table.sort(hits,function(a,b) return (a.pos-s.pos).Magnitude<(b.pos-s.pos).Magnitude end)
    for n,e in hits do
        if i==1 and n>1 and s.trait~="Rift" then break end
        local vulnerability=e.state=="Recover" and C.Vulnerable or 1
        local strength=i==3 and s.form.Power or s.form.Damage
        A.hurt(s,e,C.Strike[i]*strength*C.Kinds[e.kind].Armor[i]*vulnerability)
    end
    return #hits>0
end
return A
