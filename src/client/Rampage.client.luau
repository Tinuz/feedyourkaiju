-- The round of the player who attacks: input, camera, the body and everything the server tells about it.
-- Theatre is the world round it, Battle what the army does, DefenseView the signs above things, RampageHUD the screen.
local player=game.Players.LocalPlayer
local storage=game:GetService("ReplicatedStorage")
local Run=game:GetService("RunService")
local Content=game:GetService("ContentProvider")
local input=game:GetService("UserInputService")
local shared=storage:WaitForChild("FeedYourKaijuShared")
local C=require(shared:WaitForChild("RampageConfig"))
local moves=require(script.Parent.RiftbreakerMoves)
local view=require(script.Parent.DefenseView)
local debris=require(script.Parent.Breakage)
local fx=require(script.Parent.RampageFX)
local battle=require(script.Parent.Battle)
local Theatre=require(script.Parent.Theatre)
local Opening=require(script.Parent.Theatre.Opening)
local Veil=require(script.Parent.Theatre.Veil)
require(script.Parent.Army).preload()
Theatre.preload()
local Bodies=require(script.Parent.Bodies)
local idle=Bodies.of().Motion
local Looks=require(script.Parent.Looks)
local Now=require(script.Parent.Reveal.Now)
local Roar=require(script.Parent.Reveal.Actor).Poses.Roar
local Threat=require(shared:WaitForChild("Threat"))
local Zones=require(shared:WaitForChild("Zones"))
local remote=storage:WaitForChild("Rampage")
local plot=require(script.Parent.MyPlot).get()
local base=Instance.new("Part")
base.Anchored=true
base.CanCollide,base.CanTouch,base.CanQuery=false,false,false
base.Material=Enum.Material.SmoothPlastic
local actions=shared:WaitForChild("Inputs")
local gamepad=function() return input.PreferredInput==Enum.PreferredInput.Gamepad end
local cam=workspace.CurrentCamera
local v,rot,flat=Vector3.new,CFrame.Angles,Vector3.new(1,0,1)
local LAMP=1.7
-- s: the round on screen. coming: the id of a round whose world is still on its way.
local s,coming,oldCamera,choose,back
local function send(op,arg,aim)
    if op=="Attack" and s then
        if s.film then return end
        local now=workspace:GetServerTimeNow()
        if now<(s.cool[arg] or 0)-.16 then return end
        if s.attack then
            local finish=s.attack.start+C.Attacks[s.attack.index].Duration
            if now<finish then
                if finish-now<.24 then s.buffer=arg end
                return
            end
        end
    end
    remote:FireServer(op,s and s.id or 0,arg,aim)
end
local draw
draw,choose,back=require(script.Parent.RampageHUD)(send,plot)
local function close()
    coming=nil
    if s then
        if s.film then s.film:Stop() end
        s.labels:Destroy()
        s.world:Destroy()
        s.stage:Close()
    end
    s=nil
    actions.Combat.Enabled=false
    if oldCamera then
        cam.CameraType=oldCamera.kind
        cam.CFrame=oldCamera.cf
        cam.FieldOfView=oldCamera.fov
        input.MouseBehavior=Enum.MouseBehavior.Default
        oldCamera=nil
    end
    Veil.lift()
end
-- The people hear it before they see it: the alarm goes, and the round belongs to the player.
local function take()
    if s.film then
        s.film:Stop()
        s.film=nil
    end
    if not s.stage.Panic.Alarm then
        s.roar=1.3
        s.stage:Roar(s)
        s.stage:Alarm(s,70)
    end
    actions.Combat.Enabled=true
end
local function enter(stage,id,index,scale,hp,key,look,threat,species)
    -- A film that still runs gives the camera back first, or the attack would return the wrong one.
    if Now.leave then Now.leave() end
    oldCamera=oldCamera or {kind=cam.CameraType,cf=cam.CFrame,fov=cam.FieldOfView}
    cam.CameraType=Enum.CameraType.Scriptable
    cam.FieldOfView=C.Fov
    local f=C.profile(index,scale,species)
    local world=Instance.new("Folder")
    world.Name="Raid"
    world.Parent=workspace
    local body=Bodies.of(species)
    idle=body.Motion
    local actor=body.Models[body.Stages[index+2].Model]:Clone()
    actor.Name="Pilot"
    actor:ScaleTo(scale)
    Looks.apply(actor,look)
    actor.Parent=world
    local joints={}
    for _,p in actor.Rig:GetChildren() do joints[p.Name]=p:FindFirstChild("Motor") end
    local arena=stage.Arena
    local from=arena:Lift(arena.Start)
    local one={key=key,zone=Zones.ById[key],tile=base,dead=0,id=id,index=index,form=f,world=world,actor=actor,joints=joints,stage=stage,sites=stage.Sites,arena=arena,
        pos=from,target=from,yaw=arena.Yaw,angle=arena.Yaw,orbit=arena.Yaw,effects=world,debris={},
        threat=threat or 1,rules=Threat.rules(threat or 1,key),energy=Looks.energy(look,species),
        pitch=C.Pitch,zoom=C.Zoom,stride=0,walk=0,metres=0,way=0,speed=0,last=0,dir=Vector3.zero,cool={}}
    actor:PivotTo(CFrame.new(C.Origin+from)*rot(0,math.pi-one.yaw,0))
    battle.start(one)
    view.start(one,hp)
    local twist=one.rules.Twist
    if twist then table.insert(one.notices,{"Threat "..one.threat.."  •  "..twist.Name.."\n"..twist.Text,4}) end
    one.play=require(script.Parent.KaijuFX).soundBank(world,{Claw={6241709963,.37,.76}})
    one.marker=base:Clone()
    one.marker.Size=v(.45,.16,7)*f.Reach
    one.marker.Material=Enum.Material.Neon
    one.marker.Color=one.energy
    one.marker.Parent=world
    one.outline=Instance.new("Highlight")
    one.outline.FillTransparency=.89
    one.outline.FillColor=Color3.fromHex("FFE84F")
    one.outline.OutlineColor=Color3.fromHex("FFF489")
    one.outline.DepthMode=Enum.HighlightDepthMode.Occluded -- never over the Kaiju itself
    one.outline.Enabled=false
    one.outline.Parent=world
    if key=="NovaPrime" then
        -- A dark body in a city at night: this lamp goes along above the shoulder of the camera.
        one.lamp=base:Clone()
        one.lamp.Transparency,one.lamp.Size=1,Vector3.one
        local light=Instance.new("PointLight")
        light.Range,light.Brightness,light.Color,light.Shadows=60,LAMP,Color3.fromHex("BFD4FF"),false
        light.Parent=one.lamp
        one.lamp.Parent=world
    end
    -- Its own body has to be there when the veil lifts.
    local dressed=false
    task.spawn(function() pcall(Content.PreloadAsync,Content,{actor}) dressed=true end)
    local till=os.clock()+2
    while not dressed and os.clock()<till do task.wait() end
    if coming~=id then
        world:Destroy()
        one.labels:Destroy()
        stage:Close()
        return
    end
    stage:Begin(one)
    -- When the world came late, the server has begun already and the army is on its way: then no film.
    local film=if stage.Took<12 and not Opening.Seen[key] and player:GetAttribute("RaidFilm")~=false then Opening.new(one,stage) else nil
    Opening.Seen[key]=true
    stage:Attack()
    s=one
    if film then
        film:Start()
        s.film=film
    else take() end
    remote:FireServer("Ready",id)
    Veil.lift(.25)
end
local function start(id,index,scale,hp,key,look,threat,species)
    close()
    coming=id
    task.spawn(function()
        local ok,problem=xpcall(function()
            local stage=Theatre.open(key,threat or 1,function() return coming==id end)
            if coming~=id then
                if stage then stage:Close() end
                return
            end
            -- No world: home again, with the Kaiju unharmed.
            if not stage then error("the world of "..key.." did not come") end
            enter(stage,id,index,scale,hp,key,look,threat,species)
            coming=nil
        end,debug.traceback)
        if ok then return end
        warn("Raid:",problem)
        remote:FireServer("Ready",id)
        remote:FireServer("Return",id)
    end)
end
-- Places in a message are flat. Which of its values is a place, and on what height it lies, is settled here and only here.
local PLACE={Shot=2,Drop=3,Impact=4,Burn=1,Heal=2,Pose=1,Cash=2}
remote.OnClientEvent:Connect(function(op,id,...)
    if op=="Begin" then start(id,...) return end
    if op=="End" and id==coming then
        draw(nil,...)
        close()
        return
    end
    if not s or id~=s.id then return end
    local list=table.pack(...)
    local at=PLACE[op]
    if at and list[at] then list[at]=s.arena:Lift(list[at]) end
    if op=="Defense" then
        for _,e in list[1] do
            e.pos=s.arena:Lift(e.pos)
            if e.target then e.target=s.arena:Lift(e.target) end
        end
    end
    local a,b,c,d=table.unpack(list,1,4)
    battle.event(s,op,a,b,c,d)
    if view.event(s,op,a,b,c,d) then return end
    if op=="End" then draw(nil,a) close()
    elseif op=="Attack" then
        s.attack={index=a,start=c}
        if a==1 then s.play("Claw") end
        s.angle=b
        s.cool[a]=c+(d or C.Attacks[a].Cool)
    elseif op=="Impact" then
        s.dead=c
        s.stage:Blow(s,a,b,C.Origin+d)
        fx.hit(s,a,d)
        s.feedback=if #b==0 then s.strike or "Miss" else #b.." hit"
        if #b==1 then
            s.feedback=s.sites[b[1].id].class..(b[1].hp==0 and " destroyed" or "   •   "..b[1].hp.." HP left")
        end
        for _,h in b do if h.shield then s.feedback="Break generator "..s.sites[h.shield].number.." first" end end
        s.strike=nil
        s.untilTime=time()+.52
    elseif op=="Burn" then fx.burn(s,a,b,c)
    elseif op=="Scorch" then
        s.dead=b
        for _,hit in a do s.stage:Hurt(s,hit,C.Origin+s.pos,5) end
    elseif op=="Heal" then
        s.feedback="+"..a.." HP"
        s.untilTime=time()+.7
        fx.heal(s,b)
    elseif op=="Pose" then s.target,s.angle=a,b
    end
end)

input.InputBegan:Connect(function(key,used)
    if used then return end
    if s and not s.film and key.UserInputType==Enum.UserInputType.MouseButton1 then
        s.repeatAt=time()+.47
        send("Attack",1)
    end
end)
-- Keyboard and gamepad share these actions, see Shared/Inputs.
for i,name in {"Claw","Slam","Storm"} do
    actions.Combat[name].Pressed:Connect(function() if s then send("Attack",i) end end)
end
actions.Combat.Extract.Pressed:Connect(function() if s and not s.film then send("Return") end end)
actions.Facility.Zones.Pressed:Connect(function() if not s and not coming then choose(true) end end)
actions.Facility.Back.Pressed:Connect(back)
input.InputEnded:Connect(function(key)
    if s and key.UserInputType==Enum.UserInputType.MouseButton1 then s.repeatAt=nil end
end)
input.InputChanged:Connect(function(key,used)
    if not s or s.film then return end
    if key.UserInputType==Enum.UserInputType.MouseWheel then
        s.zoom=math.clamp(s.zoom-key.Position.Z*.16,1.45,3.3)
    elseif (key.UserInputType==Enum.UserInputType.MouseMovement and input:IsMouseButtonPressed(Enum.UserInputType.MouseButton2))
        or (not used and key.UserInputType==Enum.UserInputType.Touch and key.Position.X>cam.ViewportSize.X*.45) then
        s.orbit+=key.Delta.X*.006
        s.pitch=math.clamp(s.pitch+key.Delta.Y*.004,.22,.93)
    end
end)
local function down(k) return input:IsKeyDown(k) and 1 or 0 end
Run.PreSimulation:Connect(function(dt)
    if not s then return end
    local h=s.form.Height
    local blend=1-math.exp(-22*dt)
    local delta=(s.target-s.pos)*blend
    local turn=(s.angle-s.yaw)*blend
    s.pos+=delta
    s.yaw+=turn
    -- A kerb or a slope is no stride.
    local gone=(delta*flat).Magnitude
    s.speed=gone/math.max(dt,.001)
    s.walk+=(math.min(1,s.speed/(s.form.Speed+.001))-s.walk)*math.min(1,dt*11)
    s.stride+=gone*math.pi/(h*.32)
    local swing=math.sin(s.stride)*s.walk
    local shift=math.cos(s.stride)*s.walk
    local pose=idle.pose(s.index+2,time(),0,0)
    local steps=Bodies.walk(idle,s.joints)
    if steps then
        -- It turns on the spot with small steps as well.
        s.metres+=math.max(gone/(if idle.short then idle.short(s.way) else 1),math.abs(turn)*h*.3)
        -- While it aims it may go another way than it looks.
        local way=if s.speed>1 then math.atan2(delta.X,delta.Z)-(math.pi-s.yaw) else 0
        way=math.atan2(math.sin(way-s.way),math.cos(way-s.way))
        s.way+=way*(1-math.exp(-14*dt))
        -- Whole steps as soon as it walks. Its speed comes in jolts from the server, so walk stays below 1, and steps shown
        -- for a part are too short for the metres: its feet would slide.
        local amount=math.clamp(math.max(s.walk*3,math.abs(turn)/(dt*C.Turn+.001)*.7),0,1)
        local strides=steps(pose,s.index+2,s.metres,amount,s.form.Scale,s.way)
        -- Dust, sound and shake come when a foot lands, see Battle.
        if strides then s.stride=strides*2*math.pi end
        pose.Tail*=rot(0,math.clamp(turn*4,-.3,.3),0)
        shift=0
    else
        pose.Chest*=rot(.16*s.walk+.04*math.abs(swing),-.17*swing,.05*swing)
        pose.Neck*=rot(-.11*s.walk,-.12*swing,0)
        pose.Tail*=rot(.05*s.walk,.34*shift+math.clamp(turn*4,-.48,.48),0)
        pose.ArmL*=rot(.49*swing,0,-.1*s.walk)
        pose.ArmR*=rot(-.49*swing,0,.1*s.walk)
    end
    local strike
    if s.attack then
        local def=C.Attacks[s.attack.index]
        local anim=moves.of(s.index+2)[def.Move]
        local t=workspace:GetServerTimeNow()-s.attack.start
        if t>=def.Duration then
            s.attack=nil
            if s.buffer then send("Attack",s.buffer) s.buffer=nil end
        else
            if idle.attack then idle.attack(pose,s.index+2,s.attack.index,t,def,s.walk)
            else
                strike=if t<def.Wind then anim.impact*math.max(0,t)/def.Wind else
                    anim.impact+(anim.duration-anim.impact)*(t-def.Wind)/(def.Duration-def.Wind)
            end
        end
    end
    -- The roar that opens an attack, in the pose of the films.
    if s.roar then
        s.roar-=dt
        s.roared=(s.roared or 0)+dt
        local k=math.clamp(s.roared/.22,0,1)*math.clamp(s.roar/.4,0,1)
        for joint,a in Roar do if pose[joint] then pose[joint]*=rot((a[1] or 0)*k,(a[2] or 0)*k,(a[3] or 0)*k) end end
        if s.roar<=0 then s.roar,s.roared=nil,nil end
    end
    local held=battle.step(s,dt)
    battle.flinch(s,pose)
    -- A heavy blow stops the body for an instant. The round itself goes on.
    if not held then Bodies.apply(s.joints,pose,s.form.Scale) end
    if strike and not held then moves.apply(moves.of(s.index+2)[C.Attacks[s.attack.index].Move],s.joints,strike) end
    debris.step(s,dt)
    s.actor:PivotTo(CFrame.new(C.Origin+s.pos+battle.place(s)+v(0,h*.014*math.abs(shift),0))*rot(0,math.pi-s.yaw,.047*shift))
end)
local function look(dt)
    local forward=C.forward(s.orbit)
    local right=C.forward(s.orbit+math.pi/2)
    -- A long, low body is shown from as far as a taller one, or it would fill the picture.
    local h=s.form.View
    local focus=C.Origin+s.pos+v(0,h*.42,0)+forward*h*.33
    local eye=focus+(Vector3.yAxis*math.sin(s.pitch)-forward*math.cos(s.pitch))*h*s.zoom
    cam.CFrame=CFrame.lookAt(eye+right*h*.66,focus+right*h*.29)
end
Run:BindToRenderStep("PilotCamera",Enum.RenderPriority.Camera.Value+5,function(dt)
    if s then view.step(s,dt) end
    draw(s)
    if not s then return end
    local forward=C.forward(s.orbit)
    local right=C.forward(s.orbit+math.pi/2)
    local dir,aiming=Vector3.zero,false
    if s.film then dir=s.film:Wish()
    else
        local stick=actions.Combat.Look:GetState()
        if typeof(stick)=="Vector2" and stick.Magnitude>.12 then
            s.orbit+=stick.X*dt*2.6
            s.pitch=math.clamp(s.pitch-stick.Y*dt*1.4,.22,.93)
        end
        aiming=input:IsMouseButtonPressed(Enum.UserInputType.MouseButton2)
        input.MouseBehavior=if aiming then Enum.MouseBehavior.LockCurrentPosition else Enum.MouseBehavior.Default
        if input:IsMouseButtonPressed(Enum.UserInputType.MouseButton1) and not input.TouchEnabled
            and not s.attack and time()>(s.repeatAt or math.huge) then
            send("Attack",1)
            s.repeatAt=time()+.1
        end
        dir=forward*(down(Enum.KeyCode.W)-down(Enum.KeyCode.S))+right*(down(Enum.KeyCode.D)-down(Enum.KeyCode.A))
        local body=player.Character and player.Character:FindFirstChildOfClass("Humanoid")
        if body and (input.TouchEnabled or gamepad()) and dir.Magnitude==0 then dir=body.MoveDirection end
        if input:GetFocusedTextBox() then dir=Vector3.zero end
        if dir.Magnitude>1 then dir=dir.Unit end
    end
    if dir.Magnitude>0 or s.dir.Magnitude>0 or aiming then
        if time()-s.last>.04 or dir~=s.dir then
            send("Move",dir,aiming and forward or nil)
            s.last=time()
            s.dir=dir
        end
    end
    if s.film and not s.film:Step(dt,cam) then take() end
    if not s.film then look(dt) end
    -- The engine draws and lights what lies near this point. Left at the island, the attacked world stays empty.
    cam.Focus=CFrame.new(C.Origin+s.pos)
    -- What shakes the street shakes the lens: the falling house and the slam add up to one tremor, not two.
    s.battle.trauma=math.max(s.battle.trauma,s.stage.Panic.Quake*.55)
    battle.camera(s,cam,dt)
    if s.film then cam.FieldOfView=s.film.Fov end
    s.stage:Step(dt,s,cam)
    if s.lamp then s.lamp.Position=C.Origin+s.pos+v(0,s.form.Height*1.05,0)+(cam.CFrame.Position-C.Origin-s.pos)*flat*.45 end
    s.marker.Transparency=if s.film then 1 else 0
    s.marker.CFrame=CFrame.new(C.Origin+s.arena:Lift(s.pos+C.forward(s.yaw)*12*s.form.Reach)+v(0,.35,0))*rot(0,-s.yaw,0)
end)
