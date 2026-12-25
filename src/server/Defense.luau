local C=require(game.ReplicatedStorage.FeedYourKaijuShared.DefenseConfig)
local RC=require(game.ReplicatedStorage.FeedYourKaijuShared.RampageConfig)
local Arena=require(game.ReplicatedStorage.FeedYourKaijuShared.AttackWorlds.Arena)
local D=require(script.Parent.Destruction)
local v=Vector3.new
local A={}

-- A free line between two points: walls and standing buildings block it. Re-evaluated as buildings fall.
local function clear(s,a,b,pad)
    for _,m in D.close(s) do
        if m.hp>0 and not Arena.misses(m,a.X,a.Z,b.X,b.Z,pad) then return false end
    end
    return true
end
A.clear=clear

-- The way to the Kaiju through the streets: a grid around it with how many cells every place lies away from it. One
-- grid serves all vehicles of a width; it is made again twice a second.
local CELL,SIDE=6,45
local HALF=CELL*SIDE/2
local function flow(s,size,t)
    local key=if size>4 then "Wide" else "Slim"
    s.flows=s.flows or {}
    local f=s.flows[key]
    if f and t<f.till then return f end
    local pad=if key=="Wide" then 6.3 else 3.3
    f={till=t+.5,x=s.pos.X-HALF,z=s.pos.Z-HALF,far=table.create(SIDE*SIDE,-1),list={}}
    s.flows[key]=f
    local shut=table.create(SIDE*SIDE,false)
    for _,b in D.close(s) do
        if b.hp<=0 then continue end
        local r=b.reach+pad
        for i=math.max(0,(b.x-r-f.x)//CELL),math.min(SIDE-1,(b.x+r-f.x)//CELL) do
            for j=math.max(0,(b.z-r-f.z)//CELL),math.min(SIDE-1,(b.z+r-f.z)//CELL) do
                local _,_,near=Arena.nearest(b,f.x+(i+.5)*CELL,f.z+(j+.5)*CELL)
                if near<pad then shut[j*SIDE+i+1]=true end
            end
        end
    end
    -- From the cells under the Kaiju outwards. It may stand closer to a wall than a vehicle can.
    local far,list=f.far,f.list
    local mid=SIDE//2
    for i=mid-1,mid+1 do for j=mid-1,mid+1 do far[j*SIDE+i+1]=0 table.insert(list,j*SIDE+i+1) end end
    local n=1
    while list[n] do
        local at=list[n]
        n+=1
        local i,j,d=(at-1)%SIDE,(at-1)//SIDE,far[at]+1
        for _,step in {{1,0},{-1,0},{0,1},{0,-1}} do
            local a,b=i+step[1],j+step[2]
            if a<0 or b<0 or a>=SIDE or b>=SIDE then continue end
            local k=b*SIDE+a+1
            if far[k]<0 and not shut[k] and s.arena:Height(f.x+(a+.5)*CELL,f.z+(b+.5)*CELL) then
                far[k]=d
                table.insert(list,k)
            end
        end
    end
    return f
end
local function middle(f,k) return v(f.x+((k-1)%SIDE+.5)*CELL,0,f.z+((k-1)//SIDE+.5)*CELL) end
-- The next place on the way from p to the Kaiju, or nil when no street leads there.
local function onward(s,size,p,t)
    local f=flow(s,size,t)
    local i,j=(p.X-f.x)//CELL,(p.Z-f.z)//CELL
    local best,near=nil,math.huge
    for a=math.max(0,i-1),math.min(SIDE-1,i+1) do
        for b=math.max(0,j-1),math.min(SIDE-1,j+1) do
            local k=b*SIDE+a+1
            local d=f.far[k]
            if d<0 or d>=near or a~=i and b~=j and (f.far[j*SIDE+a+1]<0 or f.far[b*SIDE+i+1]<0) then continue end
            best,near=k,d
        end
    end
    return best and middle(f,best)
end

-- A free place in the streets around the Kaiju: preferably in sight and in front of it.
local function place(s,size,t)
    local f=flow(s,size,t)
    local best,score=nil,-math.huge
    local ahead=RC.forward(s.yaw)
    local n=#f.list
    if n==0 then return end
    local from=math.random(n)
    for j=1,math.min(n,420) do
        local k=f.list[(from+j*97)%n+1]
        local p=middle(f,k)
        local gap=p-s.pos
        local dist=gap.Magnitude
        if dist<41 or dist>62 or f.far[k]*CELL>120 then continue end
        local free=true
        for _,other in s.units do if (p-other.pos).Magnitude<10 then free=false end end
        if not free then continue end
        local value=gap.Unit:Dot(ahead)*.6+math.random()*.5+(if clear(s,p,s.pos,0) then 1 else 0)
        if value>score then best,score=p,value end
    end
    return best
end
function A.spawn(s,kind,t)
    local spec=C.Kinds[kind]
    local pos=place(s,spec.Size,t)
    if not pos then return end
    s.serial+=1
    local hp=math.round(spec.HP*s.rules.HP*(s.twist.HP or 1))
    s.units[s.serial]={kind=kind,id=s.serial,pos=pos,hp=hp,max=hp,state="Arrival",untilAt=t+.65,side=s.serial%2==0 and 1 or -1}
    return true
end
-- The Kaiju is faster than the army and its world is large. Whoever is left behind drives up again further on.
local function rejoin(s,e,t)
    local pos=place(s,C.Kinds[e.kind].Size,t)
    if not pos then return end
    s.units[e.id]=nil
    s.serial+=1
    e.id,e.pos,e.state,e.untilAt,e.back,e.stuck=s.serial,pos,"Arrival",t+.65,true,0
    s.units[e.id]=e
end

local function steer(s,e,spec,t,delta,dist)
    if dist>125 or (e.stuck or 0)>3 then rejoin(s,e,t) return end
    local visible=clear(s,e.pos,s.pos,0)
    local dir=dist>.01 and delta.Unit or Vector3.xAxis
    local side=v(-dir.Z,0,dir.X)*e.side
    local desired=dir
    local speed=spec.Speed
    e.state="Approach"
    if not visible then
        local to=onward(s,spec.Size,e.pos,t)
        desired=if to and (to-e.pos).Magnitude>.3 then (to-e.pos).Unit else side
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
        if s.arena:Height(p.X,p.Z) and clear(s,e.pos,p,spec.Size) then
            e.pos=p
            e.stuck=if vec==desired then 0 else (e.stuck or 0)+C.Tick
            return
        end
    end
    e.side*=-1
    e.stuck=(e.stuck or 0)+C.Tick
end

function A.escalate(s,t)
    local score=s.dead*(s.zone.Points or C.BuildingPoints)+s.kills*C.KillPoints+math.min(C.TimeCap,(t-s.started)*C.TimeRate*(s.twist.Rate or 1))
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
    -- A copy: whoever drives up again gets a new number.
    for _,e in table.clone(s.units) do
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
