-- The buildings of a round: how much they can take, and which of them a blow reaches.
local shared=game.ReplicatedStorage.FeedYourKaijuShared
local C=require(shared.RampageConfig)
local Arena=require(shared.AttackWorlds.Arena)
local D={}
local FAR,AGAIN=150,18 -- only what stands this near counts; looked up again once the Kaiju has moved on
function D.populate(s)
    for i,site in s.arena.Sites do
        local b=table.clone(site)
        b.max=math.round(C.strength(site)*s.rules.Building)
        b.hp=b.max
        b.solid=b.max>=60*s.rules.Building
        s.sites[i]=b
    end
    s.blocks={}
    for i,wall in s.arena.Blocks do
        local b=table.clone(wall)
        -- A thin wall is the end of a map: there only the trunk of the body counts.
        b.hp,b.solid,b.block=math.huge,math.min(b.hx,b.hz)>.6,true
        s.blocks[i]=b
    end
end
-- Everything near the Kaiju: targets and whatever cannot be broken.
function D.close(s)
    if not s.close or (s.pos-s.surveyed).Magnitude>AGAIN then
        s.close,s.surveyed={},s.pos
        for _,list in {s.sites,s.blocks} do
            for _,b in list do
                if (b.x-s.pos.X)^2+(b.z-s.pos.Z)^2<(FAR+b.reach)^2 then table.insert(s.close,b) end
            end
        end
    end
    return s.close
end
function D.nearest(b,p)
    local x,z=Arena.nearest(b,p.X,p.Z)
    return Vector3.new(x,0,z)
end
function D.slide(s,p)
    local x,z=p.X,p.Z
    for _,b in D.close(s) do
        if b.hp>0 then x,z=Arena.push(b,x,z,if b.solid then s.form.Radius else s.form.Trunk) end
    end
    return Vector3.new(x,0,z)
end
function D.hit(s,b,damage)
    if b.hp<=0 then return end
    if b.guard and s.sites[b.guard].hp>0 then return {id=b.id,hp=b.hp,shield=b.guard} end
    b.hp=math.max(0,b.hp-damage)
    if b.hp==0 then s.dead+=1 end
    return {id=b.id,hp=b.hp}
end
function D.targets(s,index,source,dir)
    local def=C.Attacks[index]
    local range,width=def.Range*s.form.Reach,def.Width*s.form.Reach
    local nearest,score=nil,math.huge
    local list={}
    for _,b in D.close(s) do
        if b.hp<=0 or b.block then continue end
        local closest=D.nearest(b,source)-source
        local dist=closest.Magnitude
        local ahead=closest:Dot(dir)
        if index==1 then
            local side=(closest-dir*ahead).Magnitude
            if dist<=range and ahead>=-.01 and side<=width and dist+side<score then
                nearest,score=b,dist+side
            end
        elseif index==2 then
            local center=source+dir*range
            if (D.nearest(b,center)-center).Magnitude<=width then table.insert(list,b) end
        else
            -- A bolt as wide as width: it stops for nothing.
            local to=source+dir*range
            if not Arena.misses(b,source.X,source.Z,to.X,to.Z,width) then table.insert(list,b) end
        end
    end
    -- The claw takes the nearest target. A Rift reaches everything in front of it.
    if nearest and s.trait=="Rift" then
        for _,b in D.close(s) do
            if b==nearest or b.hp<=0 or b.block then continue end
            local closest=D.nearest(b,source)-source
            local ahead=closest:Dot(dir)
            if closest.Magnitude<=range and ahead>=-.01 and (closest-dir*ahead).Magnitude<=width*1.6 then table.insert(list,b) end
        end
    end
    if nearest then table.insert(list,nearest) end
    return list
end
-- Buildings that stand in a circle, for burning ground.
function D.within(s,center,radius)
    local list={}
    for _,b in D.close(s) do
        if b.hp>0 and not b.block and (D.nearest(b,center)-center).Magnitude<=radius then table.insert(list,b) end
    end
    return list
end
return D
