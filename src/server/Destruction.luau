local C=require(game.ReplicatedStorage.FeedYourKaijuShared.RampageConfig)
local D={}
function D.populate(s)
    for i,entry in s.zone.Sites do
        local c=C.Classes[entry[1]]
        s.sites[i]={id=i,pos=Vector3.new(entry[2],0,entry[3]),hx=c[2]/2,hz=c[3]/2,
            hp=math.round(c[1]*s.rules.Building),max=math.round(c[1]*s.rules.Building),solid=c[1]>=60,height=c[4],lost={}}
    end
end
function D.nearest(b,p)
    local d=p-b.pos
    return b.pos+Vector3.new(math.clamp(d.X,-b.hx,b.hx),0,math.clamp(d.Z,-b.hz,b.hz))
end
function D.slide(s,p)
    for _,b in s.sites do
        if b.hp<=0 then continue end
        local delta=p-D.nearest(b,p)
        local room=if b.solid then s.form.Radius else s.form.Trunk
        if delta.Magnitude<room and delta.Magnitude>.0001 then
            p+=delta.Unit*(room-delta.Magnitude)
        end
    end
    return p
end
function D.hit(s,b,damage,source)
    if b.hp<=0 then return end
    local guard=s.zone.Sites[b.id][4]
    if guard and s.sites[guard].hp>0 then return {id=b.id,hp=b.hp,sections={},shield=guard} end
    b.hp=math.max(0,b.hp-damage)
    if b.hp==0 then s.dead+=1 end
    local offset=source-b.pos
    local x,z=offset.X/b.hx,offset.Z/b.hz
    local face=if math.abs(x)>math.abs(z) then (x>0 and 2 or 4) else (z>0 and 1 or 3)
    local sections={}
    local wanted=math.ceil(3*(1-b.hp/b.max))
    for j=0,3 do
        local side=(face+j-1)%4+1
        if #b.lost>=wanted then break end
        if not table.find(b.lost,side) then
            table.insert(b.lost,side)
            table.insert(sections,side)
        end
    end
    return {id=b.id,hp=b.hp,sections=sections}
end
function D.targets(s,index,source,dir)
    local def=C.Attacks[index]
    local range,width=def.Range*s.form.Reach,def.Width*s.form.Reach
    local nearest,score=nil,math.huge
    local list={}
    for _,b in s.sites do
        if b.hp<=0 then continue end
        local closest=D.nearest(b,source)-source
        local dist=closest.Magnitude
        local ahead=closest:Dot(dir)
        local along=(b.pos-source):Dot(dir)
        if index==1 then
            local side=(closest-dir*ahead).Magnitude
            if dist<=range and ahead>=-.01 and side<=width and dist+side<score then
                nearest,score=b,dist+side
            end
        elseif index==2 then
            local center=source+dir*range
            if (D.nearest(b,center)-center).Magnitude<=width then table.insert(list,b) end
        else
            local point=source+dir*math.clamp(along,0,range)
            if along>0 and (D.nearest(b,point)-point).Magnitude<=width then table.insert(list,b) end
        end
    end
    -- The claw takes the nearest target. A Rift reaches everything in front of it.
    if nearest and s.trait=="Rift" then
        for _,b in s.sites do
            if b==nearest or b.hp<=0 then continue end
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
    for _,b in s.sites do
        if b.hp>0 and (D.nearest(b,center)-center).Magnitude<=radius then table.insert(list,b) end
    end
    return list
end
return D
