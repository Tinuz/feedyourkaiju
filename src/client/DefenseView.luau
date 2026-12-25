local shared=game.ReplicatedStorage.FeedYourKaijuShared
local D=require(shared.DefenseConfig)
local C=require(shared.RampageConfig)
local F=require(shared.FeedingConfig)
local build=require(shared.Biomass)
local battle=require(script.Parent.Battle)
local Army=require(script.Parent.Army)
local v,cf,hex=Vector3.new,CFrame.new,Color3.fromHex
local V={}
local function tag(s,parent,pos,color)
    local l=Instance.new("TextLabel")
    l.Size=UDim2.fromOffset(150,34)
    l.AnchorPoint=Vector2.new(.5,.5)
    l.Font=Enum.Font.GothamBold
    l.BackgroundTransparency=1
    l.TextSize=14
    l.TextColor3=hex(color)
    l.TextStrokeTransparency=.1
    l.Parent=s.labels
    s.tags[l]={part=parent,offset=pos}
    return l
end
local function part(s,parent,size,pos,color,lit)
    local p=lit and Instance.new("Part") or s.tile:Clone()
    if lit then p.Material=Enum.Material.Neon end
    p.Anchored=true
    p.CanCollide,p.CanTouch,p.CanQuery=false,false,false
    p.Size,p.Position,p.Color=size,pos,hex(color)
    p.Parent=parent
    return p
end
local function marks(s,m,e,root,tall,label,core,army)
    m.Parent=s.world
    local disk=part(s,m,v(.2,1,1),Vector3.zero,"FF2929",true)
    disk.Shape=Enum.PartType.Cylinder
    local line=part(s,m,v(.1,.1,1),Vector3.zero,"FF4434",true)
    return {m=m,pos=e.pos,core=core,disk=disk,line=line,label=tag(s,root,v(0,label,0),D.Kinds[e.kind].Color),army=army,tall=tall}
end
-- The enemy as it was before the army was modelled: only for a place without those models.
local function blocks(s,e)
    local m=Instance.new("Model")
    m.Name=e.kind
    local color=D.Kinds[e.kind].Color
    local dark,armor="19253B","465972"
    local function brick(...) return part(s,m,...) end
    local boss=e.kind=="Guardian"
    local tank=e.kind=="Heavy"
    local root=brick(v(.1,.1,.1),Vector3.zero,dark,true)
    root.Transparency=1
    m.PrimaryPart=root
    local core
    if boss then
        brick(v(6,6,4),v(0,10,0),armor)
        brick(v(8,3,5),v(0,12,0),color)
        brick(v(4,3,3),v(0,15,0),dark)
        brick(v(3.6,.6,.4),v(0,15,-1.6),"FF4434",true)
        core=brick(v(2.6,2.6,.9),v(0,11,-2.7),"FF7225",true)
        core.CFrame*=CFrame.Angles(0,0,.785)
        for _,i in {-1,1} do
            brick(v(2.5,7,2.6),v(i*2,4.7,i*.8),dark)
            brick(v(3,3,3),v(i*2,4,i*.8-.6),armor)
            brick(v(3.6,2,5),v(i*2,1,i*.8-.8),color)
            brick(v(4,4,5),v(i*5,13,0),armor)
            brick(v(3,1,4),v(i*5,15.4,0),color)
            brick(v(2.4,4,3),v(i*5,10,0),dark)
            brick(v(3.6,4,4),v(i*5,8,-2),color)
            brick(v(2,2,3),v(i*5,8,-4),armor)
        end
    else
        brick(v(4,1.8,6),v(0,1.7,0),color)
        brick(v(3,1.4,3),v(0,3,0),armor)
        core=brick(v(2.6,.55,.3),v(0,3,-1.55),"E6FFFF",true)
        brick(v(tank and 1.3 or .6,.8,4),v(0,3.8,-2.6),dark)
        for _,i in {-1,1} do
            if tank then
                brick(v(1.6,2,7),v(i*2.35,1,0),dark)
                brick(v(1.6,.5,7),v(i*2.35,2.2,0),armor)
            else
                for _,j in {-1,1} do brick(v(1,2,2),v(i*2,1,j*2),dark) end
            end
        end
        if tank then m:ScaleTo(1.32) end
    end
    if e.kind=="Relay" then
        brick(v(.55,4,.55),v(0,5,1),dark)
        brick(v(4,.6,3),v(0,7,1),color,true)
        brick(v(2,1.4,2),v(0,8,1),"44FFFF",true)
    end
    return marks(s,m,e,root,boss and 17 or tank and 6.5 or 5,boss and 19 or tank and 8 or 6,core)
end
local function unit(s,e)
    local army=Army.new(s.key,e.kind)
    if not army then return blocks(s,e) end
    local hover=Army.Hover[army.Name]
    army.m.Name=e.kind
    -- Real vehicles are small beside a Kaiju: a thin line keeps them apart from the streets.
    local edge=Instance.new("Highlight")
    edge.FillTransparency,edge.OutlineTransparency=1,.25
    edge.OutlineColor=hex(D.Kinds[e.kind].Color)
    edge.DepthMode=Enum.HighlightDepthMode.Occluded
    edge.Parent=army.m
    local u=marks(s,army.m,e,army.m.PrimaryPart,army.tall,army.label+(army.mech and 1 or 3),nil,army)
    u.hover=hover
    return u
end
function V.start(s,hp)
    s.foes,s.items,s.bag,s.notices={},{},{},{}
    s.tags={}
    s.shields={}
    s.labels=Instance.new("ScreenGui")
    s.labels.Name="RaidMarkers"
    s.labels.DisplayOrder=-1
    s.labels.ResetOnSpawn=false
    s.labels.Parent=game.Players.LocalPlayer.PlayerGui
    s.hp,s.maxHP,s.level=hp,hp,1
    local guarded=false
    -- Signs over what is worth the way: the buildings that (almost) always hold more than scrap. In the village also the
    -- scrap itself, because there it is all there is.
    for i,site in s.sites do
        local rule=s.zone.Loot[site.class]
        if not rule or rule[2]<.7 or rule[1]=="Scrap" and s.key~="Village" then continue end
        -- An element comes from the deck of the place: the sign has the colour of the one that is found most.
        local element=rule[1]~="Scrap"
        local r=F.Resources[element and (s.zone.Main or "Cell") or "Scrap"]
        local short=element and "ELEMENT" or r.Short
        local p=part(s,s.world,v(.1,.1,.1),site.foot+v(0,math.min(site.height,s.form.Height*1.6)+5,0),r.Color,true)
        p.Name="ResourceTag"
        p.Transparency=1
        local l=tag(s,p,Vector3.zero,r.Color)
        l.Text=site.class=="Grid" and "⚡ GRID "..site.number or (element and "◆ " or "◇ ")..short
        local shield
        if site.guard then
            guarded=true
            shield=part(s,s.world,v(site.w+2,site.height+5,site.d+2),Vector3.zero,"19E8FE",true)
            shield.Name="Shield"
            shield.CFrame=cf(site.foot+v(0,site.height/2,0))*CFrame.Angles(0,math.atan2(site.s,site.c),0)
            s.haze=if s.key=="NovaPrime" then .9 else .74 -- at night the same glow would hide the building
            shield.Transparency=s.haze
            shield.CastShadow=false
            l.Text="SHIELD • Grid "..s.sites[site.guard].number
        end
        s.shields[i]={site=site,sign=p,part=shield,label=l,short=short}
    end
    if guarded then table.insert(s.notices,{s.zone.Name.." • break the cyan grids\nto open the shielded buildings",4}) end
end
function V.event(s,op,a,b,c,d)
    if op=="Defense" then
        local present={}
        for _,e in a do
            if not s.relaySeen and e.kind=="Relay" then
                s.relaySeen=true
                table.insert(s.notices,1,{"Relay protects nearby enemies\nDestroy the purple antenna first",3})
            end
            if not s.foes[e.id] and e.kind=="Guardian" and not e.back then table.insert(s.notices,1,{Army.title(s.key,"Guardian").." deployed!\nStrike when EXPOSED",2}) end
            local u=s.foes[e.id]
            if not u then
                u=unit(s,e)
                battle.arrive(s,u,e.kind)
            end
            u.data=e
            u.seen=s.battle.now
            present[e.id]=u
        end
        for id,u in s.foes do if not present[id] then u.m:Destroy() end end
        s.foes,s.hp,s.level,s.extract=present,b,c,d
    elseif op=="Strike" then
        s.strike=b==0 and "Enemy destroyed" or ("Hit  −"..c.." HP")
        local u=s.foes[a]
        if u then
            u.flash=time()+.17
            if b==0 then
                battle.wreck(s,u)
                s.foes[a]=nil
                table.insert(s.notices,{(u.m.Name=="Guardian" and Army.title(s.key,"Guardian").." defeated!  Find the Core" or u.m.Name.." destroyed"),1.2})
            end
        end
    elseif op=="Shot" then
        local u=s.foes[a]
        if u then u.fire=time()+.16 end
        s.alert=c>0 and d.."   −"..c.." HP" or "Evaded "..d
        s.alertUntil=time()+.8
    elseif op=="Drop" then
        local m=build(b)
        m:ScaleTo(b=="Core" and 3 or 2)
        m.Parent=s.world
        local r=F.Resources[b]
        tag(s,m.PrimaryPart,v(0,3,0),r.Color).Text="▼ "..r.Short.." • "..r.Rarity
        s.items[a]={m=m,pos=c}
    elseif op=="Pickup" then
        if s.items[a] then s.items[a].m:Destroy() s.items[a]=nil end
        s.bag[b]=c
        local r=F.Resources[b]
        if d then table.insert(s.notices,{"NEW • "..r.Name:upper().."\n"..r.Use,3})
        else s.feedback="+1 "..r.Name s.untilTime=time()+1 end
    elseif op=="Cash" then
        -- a: dollars of this blow, c: everything of this attack so far.
        s.cash=c
        s.gain,s.gainUntil=(time()<(s.gainUntil or 0) and s.gain or 0)+a,time()+1
    elseif op=="Level" then
        s.level=a
    else return false end
    return true
end
function V.step(s,dt)
    local t=time()
    for i,q in s.shields do
        if q.site.hp<=0 then
            q.sign:Destroy()
            if q.part then q.part:Destroy() end
            s.shields[i]=nil
        elseif q.part then
            -- A blow on a shield makes it light up.
            if s.stage.Shields[i] then s.stage.Shields[i],q.lit=nil,t+.3 end
            q.part.Transparency=s.haze-.44*math.clamp(((q.lit or 0)-t)/.3,0,1)
            if s.sites[q.site.guard].hp<=0 then
                q.part:Destroy()
                q.part=nil
                q.label.Text="◇ "..q.short
            end
        end
    end
    s.labels.Enabled=not s.film
    if t>(s.noticeUntil or 0) then
        local n=table.remove(s.notices,1)
        s.notice=n and n[1]
        s.noticeUntil=t+(n and n[2] or .1)
    end
    for id,item in s.items do
        item.m:PivotTo(cf(C.Origin+item.pos+v(0,2.3+.38*math.sin(3*t+id),0))*CFrame.Angles(0,t,0))
    end
    local cam=workspace.CurrentCamera
    for label,info in s.tags do
        if not info.part.Parent then
            label:Destroy()
            s.tags[label]=nil
        else
            local pt,visible=cam:WorldToScreenPoint(info.part.Position+info.offset)
            label.Visible=visible and pt.Z<145
            label.Position=UDim2.fromOffset(pt.X,pt.Y)
        end
    end
    s.warning=nil
    local first=math.huge
    for _,u in s.foes do
        local e=u.data
        local before=u.pos
        u.pos=u.pos:Lerp(e.pos,math.min(1,dt*16))
        local aim=e.state=="Aim"
        local fire=t<(u.fire or 0)
        local origin=C.Origin+u.pos
        local dest=C.Origin+((aim or fire) and e.target or s.pos)
        local dir=dest-origin
        local signal=t<(u.flash or 0) and "FFFFFF" or aim and "FF1818" or e.state=="Recover" and "6AFF63"
        if u.army then
            u.m:PivotTo(Army.face(u.army,origin,dest,u.pos-before,dt,aim)*battle.unit(s,u))
            Army.tint(u.army,signal and hex(signal) or nil)
        else
            u.m:PivotTo(CFrame.lookAt(origin,origin+(dir.Magnitude>.01 and dir.Unit or Vector3.zAxis))*battle.unit(s,u))
            u.core.Color=hex(signal or D.Kinds[e.kind].Color)
        end
        u.label.Text=Army.title(s.key,e.kind).." • "..e.hp.." HP"..(e.guarded and " SHIELD" or "")..(aim and ("\n! %.1fs"):format(e.remaining) or e.state=="Recover" and "\nEXPOSED" or "")
        if e.guarded then u.label.TextColor3=hex("ABF6FF") else u.label.TextColor3=hex(D.Kinds[e.kind].Color) end
        u.disk.Transparency=fire and .15 or aim and .58 or 1
        u.line.Transparency=aim and .3 or 1
        if aim or fire then
            u.disk.Size=v(.22,e.radius*2,e.radius*2)
            u.disk.CFrame=cf(dest+v(0,.35,0))*CFrame.Angles(0,0,math.pi/2)
            local from=u.army and u.army.muzzles[1].WorldPosition or origin+v(0,e.kind=="Guardian" and 11 or 3,0)
            u.line.Size=v(.23,.23,(dest-from).Magnitude)
            u.line.CFrame=CFrame.lookAt((from+dest)/2,dest)
            if aim and e.remaining<first and ((s.pos-e.target)*v(1,0,1)).Magnitude<=e.radius then
                first=e.remaining
                local name=e.kind=="Guardian" and e.radius==D.Kinds.Guardian.Punch.Radius and "Punch" or e.kind
                local rel=cam.CFrame:VectorToObjectSpace(u.pos-s.pos)
                local side=math.abs(rel.X)>math.abs(rel.Z) and (rel.X>0 and "right" or "left") or (rel.Z>0 and "behind" or "ahead")
                s.warning=("MOVE! %s %s %.1fs"):format(name,side,first)
            end
        end
    end
end
return V
