local player=game.Players.LocalPlayer
local storage=game:GetService("ReplicatedStorage")
local Run=game:GetService("RunService")
local input=game:GetService("UserInputService")
local C=require(storage.FeedYourKaijuShared:WaitForChild("RampageConfig"))
local moves=require(script.Parent.RiftbreakerMoves)
local view=require(script.Parent.DefenseView)
local village=require(script.Parent.Village)
local debris=require(script.Parent.Breakage)
local fx=require(script.Parent.RampageFX)
local idle=require(script.Parent.VoltideMotion)
local remote=storage:WaitForChild("Rampage")
local plot=workspace:WaitForChild("ResearchPlot")
local cam=workspace.CurrentCamera
local v,rot=Vector3.new,CFrame.Angles
local s,oldCamera,choose
local function send(op,arg,aim)
    if op=="Attack" and s then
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
draw,choose=require(script.Parent.RampageHUD)(send,plot)
local function close()
    if s then s.labels:Destroy() s.world:Destroy() end
    s=nil
    if oldCamera then
        cam.CameraType=oldCamera.kind
        cam.CFrame=oldCamera.cf
        cam.FieldOfView=oldCamera.fov
        input.MouseBehavior=Enum.MouseBehavior.Default
        oldCamera=nil
    end
end
local function start(id,index,scale,hp,key)
    if s then s.labels:Destroy() s.world:Destroy() end
    oldCamera=oldCamera or {kind=cam.CameraType,cf=cam.CFrame,fov=cam.FieldOfView}
    cam.CameraType=Enum.CameraType.Scriptable
    cam.FieldOfView=C.Fov
    local f=C.profile(index,scale)
    local world=Instance.new("Folder")
    world.Name="VillageRampage"
    world.Parent=workspace
    local tile=plot.BiomassField.FieldTile:Clone()
    tile.Size=v(196,1,196)
    tile.Position=C.Origin-v(0,.5,0)
    tile.Parent=world
    local actor=storage.VoltideForms[f.Model]:Clone()
    actor.Name="Pilot"
    actor:ScaleTo(scale)
    actor.Parent=world
    local joints={}
    for _,p in actor.Rig:GetChildren() do joints[p.Name]=p:FindFirstChild("Motor") end
    s={key=key,zone=require(storage.FeedYourKaijuShared.Zones)[key],tile=plot.BiomassField.FieldTile,dead=0,id=id,index=index,form=f,world=world,actor=actor,joints=joints,pos=C.Start,target=C.Start,yaw=0,
        angle=0,orbit=0,pitch=C.Pitch,zoom=C.Zoom,stride=0,walk=0,last=0,dir=Vector3.zero,cool={}}
    village(s)
    view.start(s,hp)
    s.play=require(script.Parent.KaijuFX).soundBank(world,{
        Claw={6241709963,.37,.76}, Slam={82235785832022,.5,.75},
        Arc={77174423806230,.36,1}, Crack={9125467298,.28,.84},
    })
    s.marker=Instance.new("Part")
    s.marker.Anchored=true
    s.marker.CanCollide=false
    s.marker.CanQuery=false
    s.marker.Size=v(.45,.16,7)*f.Reach
    s.marker.Material=Enum.Material.Neon
    s.marker.Color=Color3.fromHex("47F5FA")
    s.marker.Parent=world
    s.outline=Instance.new("Highlight")
    s.outline.FillTransparency=.89
    s.outline.FillColor=Color3.fromHex("FFE84F")
    s.outline.OutlineColor=Color3.fromHex("FFF489")
    s.outline.DepthMode=Enum.HighlightDepthMode.AlwaysOnTop
    s.outline.Enabled=false
    s.outline.Parent=world
end
remote.OnClientEvent:Connect(function(op,id,a,b,c,d)
    if op=="Begin" then start(id,a,b,c,d) return end
    if not s or id~=s.id then return end
    if view.event(s,op,a,b,c,d) then return end
    if op=="End" then draw(nil,a) close()
    elseif op=="Attack" then
        s.attack={index=a,start=c}
        if a==1 then s.play('Claw') end
        s.angle=b
        s.cool[a]=c+C.Attacks[a].Cool
    elseif op=="Impact" then
        s.dead=c
        local dir=C.forward(s.angle)
        for _,hit in b do debris.apply(s,hit,dir,a) end
        fx.hit(s,a,d)
        if a==2 then s.play("Slam") elseif a==3 then s.play("Arc") end
        if #b>0 then s.play("Crack") end
        s.feedback=if #b==0 then s.strike or "Miss" else #b.." hit"
        if #b==1 then
            s.feedback=s.zone.Sites[b[1].id][1]..(b[1].hp==0 and " destroyed" or "   •   "..b[1].hp.." HP left")
        end
        for _,h in b do if h.shield then s.feedback="Disable Grid "..h.shield.." first" end end
        s.strike=nil
        s.untilTime=time()+.52
    elseif op=="Pose" then s.target,s.angle=a,b
    end
end)

input.InputBegan:Connect(function(key,used)
    if used then return end
    local k=key.KeyCode.Name
    if s and (k=="One" or k=="Two" or k=="Three" or key.UserInputType==Enum.UserInputType.MouseButton1) then
        if key.UserInputType==Enum.UserInputType.MouseButton1 then s.repeatAt=time()+.47 end
        send("Attack",if k=="Three" then 3 elseif k=="Two" then 2 else 1)
    elseif k=="V" then if s then send("Return") else choose() end end
end)
input.InputEnded:Connect(function(key)
    if s and key.UserInputType==Enum.UserInputType.MouseButton1 then s.repeatAt=nil end
end)
input.InputChanged:Connect(function(key,used)
    if not s then return end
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
    s.walk+=(math.min(1,delta.Magnitude/(dt*s.form.Speed+.001))-s.walk)*math.min(1,dt*11)
    s.stride+=delta.Magnitude*math.pi/(h*.32)
    local swing=math.sin(s.stride)*s.walk
    local shift=math.cos(s.stride)*s.walk
    local pose=idle.pose(s.index+2,time(),0,0)
    pose.Chest*=rot(.16*s.walk+.04*math.abs(swing),-.17*swing,.05*swing)
    pose.Neck*=rot(-.11*s.walk,-.12*swing,0)
    pose.Tail*=rot(.05*s.walk,.34*shift+math.clamp(turn*4,-.48,.48),0)
    pose.ArmL*=rot(.49*swing,0,-.1*s.walk)
    pose.ArmR*=rot(-.49*swing,0,.1*s.walk)
    for k,cf in pose do s.joints[k].Transform=cf end
    if s.attack then
        local def=C.Attacks[s.attack.index]
        local anim=moves.moves[def.Move]
        local t=workspace:GetServerTimeNow()-s.attack.start
        if t>=def.Duration then
            s.attack=nil
            if s.buffer then send("Attack",s.buffer) s.buffer=nil end
        else
            local phase=if t<def.Wind then anim.impact*math.max(0,t)/def.Wind else
                anim.impact+(anim.duration-anim.impact)*(t-def.Wind)/(def.Duration-def.Wind)
            moves.apply(anim,s.joints,phase)
        end
    end
    debris.step(s,dt)
    s.actor:PivotTo(CFrame.new(C.Origin+s.pos+v(0,h*.014*math.abs(shift),0))*rot(0,math.pi-s.yaw,.047*shift))
end)
Run:BindToRenderStep("PilotCamera",Enum.RenderPriority.Camera.Value+5,function(dt)
    if s then view.step(s,dt) end
    draw(s)
    if not s then return end
    local forward=C.forward(s.orbit)
    local right=C.forward(s.orbit+math.pi/2)
    local aiming=input:IsMouseButtonPressed(Enum.UserInputType.MouseButton2)
    input.MouseBehavior=if aiming then Enum.MouseBehavior.LockCurrentPosition else Enum.MouseBehavior.Default
    if input:IsMouseButtonPressed(Enum.UserInputType.MouseButton1) and not input.TouchEnabled
        and not s.attack and time()>(s.repeatAt or math.huge) then
        send("Attack",1)
        s.repeatAt=time()+.1
    end
    local dir=forward*(down(Enum.KeyCode.W)-down(Enum.KeyCode.S))+right*(down(Enum.KeyCode.D)-down(Enum.KeyCode.A))
    if input.TouchEnabled and dir.Magnitude==0 then dir=player.Character.Humanoid.MoveDirection end
    if input:GetFocusedTextBox() then dir=Vector3.zero end
    if dir.Magnitude>1 then dir=dir.Unit end
    if dir.Magnitude>0 or s.dir.Magnitude>0 or aiming then
        if time()-s.last>.04 or dir~=s.dir then
            send("Move",dir,aiming and forward or nil)
            s.last=time()
            s.dir=dir
        end
    end
    local h=s.form.Height
    local focus=C.Origin+s.pos+v(0,h*.42,0)+forward*h*.33
    local eye=focus+(Vector3.yAxis*math.sin(s.pitch)-forward*math.cos(s.pitch))*h*s.zoom
    cam.CFrame=CFrame.lookAt(eye+right*h*.66,focus+right*h*.29)
    s.marker.CFrame=CFrame.new(C.Origin+s.pos+C.forward(s.yaw)*12*s.form.Reach+v(0,.35,0))*rot(0,-s.yaw,0)
    -- Only fade a structure when it lies between the lens and Voltide.
    local axis=eye-(C.Origin+s.pos)
    axis=v(axis.X,0,axis.Z)
    for i,building in s.buildings do
        local entry=s.zone.Sites[i]
        local class=C.Classes[entry[1]]
        local d=v(entry[2],0,entry[3])-s.pos
        local depth=d:Dot(axis.Unit)
        local fade=depth>0 and depth<axis.Magnitude and (d-axis.Unit*depth).Magnitude<class[2]*.55+5
            and class[4]+4>depth*math.tan(s.pitch)
        if fade~=building:GetAttribute("Faded") then
            building:SetAttribute("Faded",fade)
            for _,p in building:GetChildren() do p.LocalTransparencyModifier=fade and .82 or 0 end
        end
    end
end)
