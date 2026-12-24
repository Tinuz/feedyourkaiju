local C=require(game.ReplicatedStorage.FeedYourKaijuShared.RampageConfig)
local v=Vector3.new
local B={}
function B.scatter(s,part,direction,lift)
    if #s.debris>=C.DebrisLimit then table.remove(s.debris,1).part:Destroy() end
    part.LocalTransparencyModifier=0
    part.CanCollide=false
    part.Parent=s.effects
    local impulse=direction+v(math.random(-8,8),lift+math.random(3,10),math.random(-8,8))
    table.insert(s.debris,{part=part,velocity=impulse,spin=Vector3.new(math.random(),math.random(),math.random())*8,age=0})
end
function B.step(s,dt)
    for i=#s.debris,1,-1 do
        local d=s.debris[i]
        d.age+=dt
        if d.age>C.DebrisTime then
            d.part:Destroy()
            table.remove(s.debris,i)
        else
            local p=d.part
            d.velocity-=v(0,65*dt,0)
            local cf=p.CFrame*CFrame.Angles(d.spin.X*dt,d.spin.Y*dt,d.spin.Z*dt)+d.velocity*dt
            if cf.Y<C.Origin.Y+.42 then
                cf+=v(0,C.Origin.Y+.42-cf.Y,0)
                d.velocity*=v(.64,-.26,.64)
                d.spin*=.6
            end
            p.CFrame=cf
            p.Transparency=math.clamp((d.age/C.DebrisTime-.72)/.28,0,1)
        end
    end
end
function B.apply(s,hit,dir,index)
    if hit.shield then return end
    local m=s.buildings[hit.id]
    m:SetAttribute("Health",hit.hp)
    m:SetAttribute("State",hit.hp==0 and "Destroyed" or "Damaged")
    if hit.hp>0 then
        local flash=Instance.new("Highlight")
        flash.Adornee=m
        flash.OutlineColor=Color3.fromHex("FFE765")
        flash.FillTransparency=.62
        flash.FillColor=Color3.fromHex("FFAA33")
        flash.Parent=s.world
        game.Debris:AddItem(flash,.14)
    end
    if hit.hp==0 and m:FindFirstChild("ResourceTag") then m.ResourceTag:Destroy() end
    local count=0
    for _,p in m:GetChildren() do
        local side=p:GetAttribute("Side")
        if not side then continue end
        if hit.hp==0 or table.find(hit.sections,side) then
            if count<9 and p.Size.Magnitude<14 then
                count+=1
                B.scatter(s,p,dir*(index==1 and 14 or 7),index==2 and 19 or 9)
            else p:Destroy() end
        elseif side==5 then
            p.CFrame*=CFrame.new(0,-.52,0)*CFrame.Angles(.065,0,.07)
        end
    end
    local site=s.zone.Sites[hit.id]
    local class=C.Classes[site[1]]
    local n=hit.hp==0 and 7 or 2
    for i=1,n do
        local p=s.tile:Clone()
        p.CanCollide,p.CanQuery,p.CanTouch=false,false,false
        p.Size=v(1.2+i%3,.64+.38*(i%2),1.35)
        p.CFrame=CFrame.new(C.Origin+v(site[2]+math.sin(i*4)*class[2]*.34,.4,site[3]+math.cos(i*3)*class[3]*.35))*CFrame.Angles(.1,i,.25)
        p.Color=i%2==0 and Color3.fromHex("817B83") or Color3.fromHex("CD7960")
        p.Parent=m
    end
end
return B
