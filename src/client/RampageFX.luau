local C=require(game.ReplicatedStorage.FeedYourKaijuShared.RampageConfig)
local Bodies=require(script.Parent.Bodies)
local tween=game:GetService("TweenService")
local fx={}
local gold=Color3.fromHex("FFDA66")
local v=Vector3.new
local function spark(s,a,b,width,color,duration)
    local p=Instance.new("Part")
    p.Anchored=true
    p.CanCollide,p.CanTouch,p.CanQuery=false,false,false
    p.Material=Enum.Material.Neon
    p.Color=color
    p.Size=v(width,width,(b-a).Magnitude)
    p.CFrame=CFrame.lookAt((a+b)*.5,b)
    p.Parent=s.world
    tween:Create(p,TweenInfo.new(duration),{Transparency=1,Size=v(.03,.03,p.Size.Z)}):Play()
    game.Debris:AddItem(p,duration)
end
function fx.hit(s,i,pos)
    local dir=C.forward(s.angle)
    local right=v(-dir.Z,0,dir.X)
    local reach=C.Attacks[i].Range*s.form.Reach
    local source=C.Origin+pos
    if i==3 then
        for _,mouth in Bodies.beams(s.actor.Rig,s.form.Height,v(0,-.05,.15)) do
        local a=mouth
        for n=1,14 do
            local b=source+dir*(reach*n/14)+v(0,math.max(2,mouth.Y-source.Y-n*1.65),0)+right*math.random(-2,2)
            spark(s,a,b,1.55,s.energy,.32)
            spark(s,a+Vector3.yAxis,b+Vector3.yAxis,.5,Color3.new(1,1,1),.23)
            a=b
        end
        end
    elseif i==2 then
        local center=source+dir*reach+v(0,.68,0)
        for j=1,24 do
            local a=C.forward(j*math.pi/12)
            local b=C.forward((j+1)*math.pi/12)
            local r=C.Attacks[2].Width*s.form.Reach
            spark(s,center+a*r,center+b*r,.75,gold,.34)
        end
    else
        local p=source+dir*reach*.72
        for j=1,3 do
            spark(s,p+right*5+v(0,6+j,0),p-right*5+v(0,j,0),.46,s.energy,.19)
        end
    end
end
-- Burning ground of a Magma: a dark scorch with embers that sink away when the fire is done.
function fx.burn(s,pos,radius,seconds)
    local center=C.Origin+pos+v(0,.28,0)
    local rng=Random.new()
    local function disk(r,color,alpha,height)
        local p=Instance.new("Part")
        p.Shape=Enum.PartType.Cylinder
        p.Anchored=true
        p.CanCollide,p.CanTouch,p.CanQuery,p.CastShadow=false,false,false,false
        p.Material=Enum.Material.Neon
        p.Color=Color3.fromHex(color)
        p.Transparency=alpha
        p.Size=v(.12,r*2,r*2)
        p.CFrame=CFrame.new(center+v(0,height,0))*CFrame.Angles(0,0,math.pi/2)
        p.Parent=s.world
        tween:Create(p,TweenInfo.new(1,Enum.EasingStyle.Quad,Enum.EasingDirection.In,0,false,seconds-1),{Transparency=1}):Play()
        game.Debris:AddItem(p,seconds)
    end
    disk(radius,"B4320E",.55,0)
    disk(radius*.62,"FF6414",.5,.08)
    for i=1,16 do
        local r=radius*math.sqrt(rng:NextNumber())
        local a=i*2.4
        local at=center+v(math.cos(a)*r,0,math.sin(a)*r)
        local p=Instance.new("Part")
        p.Anchored=true
        p.CanCollide,p.CanTouch,p.CanQuery,p.CastShadow=false,false,false,false
        p.Material=Enum.Material.Neon
        p.Color=Color3.fromHex(i%3==0 and "FFD27A" or "FF7A2A")
        local h=rng:NextNumber(1.6,4.4)
        p.Size=v(.7,h,.7)
        p.CFrame=CFrame.new(at+v(0,h/2,0))*CFrame.Angles(0,a,.2)
        p.Parent=s.world
        tween:Create(p,TweenInfo.new(rng:NextNumber(.3,.55),Enum.EasingStyle.Sine,Enum.EasingDirection.InOut,-1,true),{Size=v(.35,h*.35,.35)}):Play()
        game.Debris:AddItem(p,seconds-rng:NextNumber(0,.6))
    end
end
-- An Aurora draws strength from a fallen building.
function fx.heal(s,pos)
    local a=C.Origin+pos+v(0,3,0)
    local b=C.Origin+s.pos+v(0,s.form.Height*.5,0)
    spark(s,a,b,.8,Color3.fromHex("7DFFB4"),.45)
end
return fx
