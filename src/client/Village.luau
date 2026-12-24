local C=require(game.ReplicatedStorage.FeedYourKaijuShared.RampageConfig)
local v,cf,rot=Vector3.new,CFrame.new,CFrame.Angles
local white,ink,glass,red="FFF3CD","334668","6ED4FB","E34D38"
local palette={"FBBF51","F47D54","51BEA4","79BFF1","ED8EAE","BFA6F4"}
local function part(s,m,side,size,pos,color,angles)
    local p=s.tile:Clone()
    p.Name=side and "Section"..side or "Base"
    p.Anchored=true
    p.CanCollide,p.CanTouch,p.CanQuery=false,false,false
    p.Size=size
    p.CFrame=cf(C.Origin+pos)*(angles or CFrame.identity)
    p.Color=Color3.fromHex(color)
    p:SetAttribute("Side",side)
    -- Only thrown soldiers feel it: nothing else here is moved by the physics.
    p.CanCollide=side~=nil
    p.Parent=m
    return p
end
local function building(s,i,entry)
    local kind,x,z=table.unpack(entry)
    local c=C.Classes[kind]
    local w,d,h=c[2],c[3],c[4]
    local m=Instance.new("Model")
    m.Name=kind..i
    m:SetAttribute("Health",math.round(c[1]*s.rules.Building))
    m:SetAttribute("State","Intact")
    m.Parent=s.world
    s.buildings[i]=m
    local function brick(side,a,b,l,u,y,q,color,angle)
        return part(s,m,side,v(a,b,l),v(x+u,y,z+q),color,angle)
    end
    local color=palette[(i-1)%#palette+1]
    brick(nil,w+.6,.3,d+.6,0,.14,0,"B7A58B")
    local roof=i%2==0 and ink or red
    if kind=="Fence" then
        for k=-2,2 do brick(1,.52,2.4,.58,k*2,.98,0,white) end
        brick(1,10,.5,.5,0,1.42,.34,"AE7048")
        return
    elseif kind=="Tree" then
        brick(1,1.2,5,1.2,0,2,0,"985539")
        brick(1,5,3.8,4.6,0,5,0,"238C55")
        brick(1,3.8,2.3,3.8,0,7,0,"6AC937")
        return
    elseif kind=="Car" then
        brick(1,3,1.27,5.8,0,1.1,0,red)
        brick(1,2.8,1.3,3.2,0,2,.2,glass)
        brick(1,3,.3,3.3,0,2.75,.2,white)
        for _,k in {-1,1} do
            brick(1,3.35,1.1,1.1,0,.62,k*1.65,ink)
            brick(1,.65,.42,.3,k*.92,1.12,2.96,"FFDE69")
        end
        return
    elseif kind=="Lamp" then
        brick(1,.5,5,.5,0,2.5,0,ink)
        brick(1,1.2,1.3,1.2,0,5,0,"FFDA6A").Material=Enum.Material.Neon
        brick(1,1.6,.38,1.6,0,5.8,0,ink)
        return
    elseif kind=="Tower" then
        for j=1,4 do
            local angle=math.pi*j/2+.785
            brick(j,1,16,1,5*math.cos(angle),8,5*math.sin(angle),ink)
            brick(j,8,.6,.7,math.sin(angle-.785)*3.54,8,math.cos(angle-.785)*3.54,white)
        end
        for j,tint in {"256BA8","38C9ED","FAFCF0","38C9ED","245986"} do
            local tank=brick(5,1.8,11,11,0,14+j*1.8,0,tint,rot(0,0,math.pi/2))
            tank.Shape=Enum.PartType.Cylinder
        end
        brick(5,1,5,1,0,25,0,ink)
        brick(5,4,2,.35,1.9,27,0,red)
        return
    end
    if kind=="Grid" then
        for j=0,3 do
            local a=j*math.pi/2
            brick(j+1,2.4,h,2.4,math.sin(a)*4,h/2,math.cos(a)*4,ink)
            brick(j+1,2.5,1.3,2.5,math.sin(a)*4,h-.5,math.cos(a)*4,"39FFF9")
        end
        brick(5,5,11,5,0,6,0,"37FFFF",rot(0,.78,0)).Material=Enum.Material.Neon
        for j=1,3 do brick(5,9,.8,9,0,j*4,0,"5461B4") end
        return
    end
    if kind=="Lab" then color="8549DD" end
    if kind=="Spire" then color="154973" end
    if kind=="Barn" then color="CD4439" roof=ink end
    if kind=="Hall" then color="F7B353" roof="28659C" end
    if kind=="Mill" then color="FFF1CF" roof="BC4244" end
    if kind=="Shop" then roof="177A89" end
    for j=1,4 do
        local angle=(j-1)*math.pi/2
        local axis=rot(0,angle,0)
        local width=j%2==1 and w or d
        local depth=j%2==1 and d or w
        local function wall(a,b,u,y,q,tint)
            local p=axis*v(u,y,depth*.5+q)
            brick(j,a,b,.56,p.X,p.Y,p.Z,tint,axis,q>0)
        end
        wall(width,h,0,h*.5,-.28,color)
        wall(width,.46,0,.55,0,white)
        for floor=0,math.floor((h-4)/4) do
            for _,side in {-1,1} do
                wall(2.35,2.4,width*.28*side,2.95+floor*4,0,white)
                wall(1.86,1.91,width*.28*side,2.95+floor*4,.09,glass)
            end
        end
        if j==1 or j==3 then wall(1.85,3.55,0,1.82,.1,ink) end
    end
    if kind=="Spire" or kind=="Lab" or kind=="Flats" then
        brick(5,w+1,1,d+1,0,h,0,ink)
        local lab=kind=="Lab"
        for j=1,math.floor(h/4) do
            brick(5,w+.8,.4,d+.8,0,j*4,0,lab and "FAD5FE" or "55DBEE")
        end
        if kind=="Spire" then
            for j=1,3 do brick(5,16-j*3,3,16-j*3,0,h+j*3-1,0,j==2 and "FFA741" or ink) end
            brick(5,.9,9,.9,0,h+12,0,"FF554A")
        elseif lab then
            brick(5,8,2,2,0,h+3,0,"FFFFFF")
            brick(5,2,8,2,0,h+3,0,"FFFFFF")
        else
            brick(5,5,2,4,3,h+1,0,white)
        end
        return
    end
    for _,side in {-1,1} do
        brick(5,w+1.6,.9,d*.57+1,0,h+1.15,d*.25*side,roof,rot(.37*side,0,0))
    end
    if kind=="Shop" then
        for k=-3,3 do
            brick(1,1.55,.47,3,k*1.55,5,d*.5+1,k%2==0 and red or white,rot(.2,0,0))
        end
        brick(5,7,2.3,1,0,h+2,d*.4,ink)
        for k=-1,1 do brick(5,1,.95,1,k*1.8,h+2,d*.4+.2,"FFCC46") end
    elseif kind=="Barn" then
        for _,side in {-1,1} do
            if side==1 then brick(1,7,6,.5,0,3.3,d/2+.36,"984237") end
            brick(1,8.5,.5,.4,0,3.3,d/2+.71,white,rot(0,0,.66*side))
            brick(2,1,h,1,w/2-.4,h/2,(d/2-.4)*side,white)
        end
    elseif kind=="Hall" then
        brick(5,7,11,7,0,h+5,0,"E48342")
        brick(5,8,1,8,0,h+10,0,ink)
        brick(5,5,2,5,0,h+11,0,"2478B7")
        brick(5,1,4,1,0,h+14,0,"FBCA44")
        for _,side in {-1,1} do
            local face=brick(5,.55,5,5,0,h+6,side*3.6,white,rot(0,math.pi/2,0))
            face.Shape=Enum.PartType.Cylinder
            brick(5,.42,2,.42,0,h+6.9,side*4,ink)
            brick(5,1.65,.42,.42,.75,h+6,side*4,ink)
        end
    elseif kind=="Mill" then
        for j=0,3 do
            local a=j*math.pi/2+.4
            brick(5,1.7,8,.55,-math.sin(a)*4.2,h-1+math.cos(a)*4.2,d/2+1,white,rot(0,0,a))
        end
        brick(5,2,2,1,0,h-1,d/2+1.35,red)
    end
    brick(5,1.3,3,1.35,w*.3,h+2,1.4,"9A5647")
end
local Art=require(game.ReplicatedStorage.FeedYourKaijuShared.ArtTokens).Color
return function(s)
    s.buildings,s.debris={},{}
    s.effects=Instance.new("Folder")
    s.effects.Name="Debris"
    s.effects.Parent=s.world
    local ground=Instance.new("Folder")
    ground.Name=s.zone.Name
    ground.Parent=s.world
    local function slab(x,z,w,d,y,color,height)
        return part(s,ground,nil,v(w,height or .12,d),v(x,y,z),color)
    end
    -- The same deep sea and lagoon as around the research island.
    slab(0,0,1600,1600,-4.4,Art.Ocean:ToHex(),1)
    slab(0,0,248,248,-3.9,Art.Lagoon:ToHex(),1)
    slab(0,0,198,198,-2.16,"BA845F",3.1)
    slab(0,0,202,202,-3.3,"FFD074",1)
    if s.key=="Village" then
    slab(-53,62,54,31,.02,"EBB443")
    slab(56,-64,51,25,.02,"A8CD43")
    for j=-4,4 do
        slab(-53,62+j*3,50,1.7,.32,"FFCB51",.7)
        slab(56,-64+j*2.5,47,1.4,.28,"70A632",.6)
    end
    end
    local function road(x,z,a,b,width)
        local delta=v(a-x,0,b-z)
        local length=delta.Magnitude
        local center=v(x,0,z)+delta*.5
        local angle=rot(0,math.atan2(delta.X,delta.Z),0)
        part(s,ground,nil,v(width+2,.16,length+1.9),center, "DCCEAD",angle)
        part(s,ground,nil,v(width,.16,length),center+v(0,.044,0),"64758D",angle)
        for k=4,length-2,7 do
            part(s,ground,nil,v(.47,.055,3.6),v(x,.15,z)+delta.Unit*k,white,angle)
        end
    end
    if s.key=="Town" then
        slab(0,0,195,195,.002,"ABC0CE")
        slab(27,51,32,21,.08,"536480")
        for i=0,4 do slab(12+i*7,50,.36,13,.19,white) end
        slab(-49,17,34,26,.1,"827BE2")
        slab(57,-44,34,25,.1,"827BE2")
        slab(0,-37,33,30,.1,"F1C273")
        road(0,95,0,-18,16)
        road(-92,28,5,28,9)
        road(0,31,94,31,11)
        road(-91,-2,92,-2,12)
        road(-36,29,-36,-39,8)
        road(18,-2,18,-49,10)
        road(18,-49,-11,-64,10)
        road(-11,-64,-91,-51,9)
        road(43,-3,43,-55,9)
        road(43,-55,94,-55,9)
        road(-91,45,-40,45,8)
        road(44,95,44,31,9)
        for i=-4,4 do slab(i*1.6,34,.9,4,.23,white) end
    else
    road(0,95,0,10,12)
    road(-79,11,80,11,11)
    road(-21,10,-21,-32,8)
    road(15,10,15,-32,10)
    road(-74,-32,49,-32,9)
    road(42,12,42,45,9)
    road(42,45,78,64,9)
    road(-21,-32,-32,-77,9)
    road(15,-32,5,-70,8)
    slab(0,-8,30,29,.09,"CFC5AC")
    for _,a in {{-76,-72},{-80,80},{82,-8},{-77,-20},{20,76},{70,80},{-10,-79}} do
        for j=1,3 do
            slab(a[1]+3*j,a[2],4,4,.72,j==2 and "349A60" or "52B84F",1.5)
        end
    end
    end
    for i,entry in s.zone.Sites do building(s,i,entry) end
end
