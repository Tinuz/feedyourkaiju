local C=require(game.ReplicatedStorage.FeedYourKaijuShared.RampageConfig)
local tween=game:GetService("TweenService")
local fx={}
local cyan=Color3.fromHex("63F7FF")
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
        local mouth=s.actor.Rig.Head.CFrame:PointToWorldSpace(v(0,-.05,.15)*s.form.Height)
        local a=mouth
        for n=1,14 do
            local b=source+dir*(reach*n/14)+v(0,math.max(2,mouth.Y-source.Y-n*1.65),0)+right*math.random(-2,2)
            spark(s,a,b,1.55,cyan,.32)
            spark(s,a+Vector3.yAxis,b+Vector3.yAxis,.5,Color3.new(1,1,1),.23)
            a=b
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
            spark(s,p+right*5+v(0,6+j,0),p-right*5+v(0,j,0),.46,cyan,.19)
        end
    end
end
return fx
