local Run = game:GetService("RunService")
local Players = game:GetService("Players")
local Bodies = require(script.Parent.Bodies)
local Attention = require(script.Parent.Attention)
local Looks = require(script.Parent.Looks)
local Now = require(script.Parent.Reveal.Now)
local FX = require(script.Parent.KaijuFX)
local MyPlot = require(script.Parent.MyPlot)
local GuiService = game:GetService("GuiService")
local charge = require(game.ReplicatedStorage.FeedYourKaijuShared.ArtTokens).Color.Charge
local Layout = require(game.ReplicatedStorage.FeedYourKaijuShared.Layout)
local v = Vector3.new
local rot = CFrame.Angles
local smooth = Bodies.of().Motion.smooth
local function clock() return workspace:GetServerTimeNow() end
local folder = Instance.new("Folder")
folder.Name = "Kaiju"
folder.Parent = workspace
-- The far side of the lagoon is some 600 studs away. Further off (during an attack) nothing is drawn or animated.
local VIEW = 800
-- Past this distance a Kaiju is small on screen: it moves in one frame out of three.
local SMALL = 220
local HATCH_WAIT, HATCH_RUN = 1.7, 3.6
-- How far it swells when a charge arrives: plain energy, an element, and the very first one.
local PLAIN, BOUNCE, FEAST = .02, .05, .17
-- One blow against the training mech: there, and back again.
local LUNGE, BACK = .13, .24

-- Draws the Kaiju of one plot from its replicated state. All positions below are in the
-- frame of the station (pad at 5,0,3 and the Kaiju towards -Z); frame turns them into the world.
-- Everything here is what a neighbour may see too. Returns height() and destroy().
return function(plot,C)
    local origin = plot:GetAttribute("Origin")
    local frame = origin*Layout.FeedFrame
    local egg = frame:PointToObjectSpace(origin:PointToWorldSpace(Layout.Egg.Position))
    local actor,stage,height,rig,born
    local yaw,interest = 0,0
    local glance,aside = 0,0
    local offset,stride,walk,rest,roar = Vector3.zero,0,0,0,0
    -- The last charge: when it left the rack and what it carries. blow: when it last hit the mech.
    local start,carries,cheered = -100,"",true
    local blows,blow,spar = 0,-100,0
    local drawn,cry
    local hatchedAt
    local told, arrived = 0, nil
    local mech = frame:PointToObjectSpace(origin:PointToWorldSpace(Layout.Mech.Position))
    local motors = {}
    local connections = {}
    local waiting,skipped = 0,0
    local metres,last,way = 0,nil,0
    local held
    local function distance()
        local camera = workspace.CurrentCamera
        return camera and (camera.CFrame.Position-origin.Position).Magnitude or math.huge
    end
    local function near() return distance()<VIEW end
    local remote = plot:WaitForChild("Interaction")
    connections[1]=remote.OnClientEvent:Connect(function(event,kind,time)
        if event~="Charge" or Now.Plot==plot or not near() then return end
        start,carries,cheered = time,kind,kind~="First"
    end)
    connections[2]=Run.PreSimulation:Connect(function(dt)
        local nextStage = plot:GetAttribute("Stage")
        local owner = Players:GetPlayerByUserId(plot:GetAttribute("OwnerId") or 0)
        if not nextStage or not owner then
            if actor then actor:Destroy() actor=nil end
            stage,height,hatchedAt,offset,spar=nil,nil,nil,Vector3.zero,0
            return
        end
        -- A reveal draws this Kaiju itself. Until its first picture the old form stays where it is.
        if Now.hold(plot) then
            held=true
            if actor and Now.Cover then actor.Parent=nil end
            if stage then height=Bodies.height(Bodies.of(plot:GetAttribute("Species")),nextStage,plot:GetAttribute("XP") or 0,plot:GetAttribute("Size")) end
            return
        end
        -- While this Kaiju fights, the habitat is empty. When a Titan goes instead, it stays home.
        local fighter = owner:GetAttribute("Deployed") and owner:GetAttribute("Fighter")
        if fighter and fighter=="Current" or not near() then
            if actor then actor.Parent=nil end
            return
        elseif actor and not actor.Parent then actor.Parent=folder end
        waiting+=dt
        if skipped<2 and distance()>SMALL then skipped+=1 return end
        dt,waiting,skipped=waiting,0,0
        local body = Bodies.of(plot:GetAttribute("Species"))
        local spec = body.Stages[nextStage]
        local target = Bodies.height(body,nextStage,plot:GetAttribute("XP") or 0,plot:GetAttribute("Size"))
        if stage~=nextStage then
            -- After a reveal it has been seen already: it starts running at once, at its real size.
            if stage==1 and nextStage==2 then hatchedAt=clock()-(held and HATCH_WAIT-.3 or 0) end
            if actor then actor:Destroy() end
            stage,born = nextStage,clock()-(held and Now.Age or 0)
            if held then height,offset,yaw=nil,Vector3.zero,0 end
            actor = body.Models[spec.Model]:Clone()
            actor.Name = body.Id
            rig = actor.Rig
            table.clear(motors)
            last = nil
            for _,p in rig:GetChildren() do motors[p.Name] = p:FindFirstChild("Motor") end
            height = if stage<=2 then target else math.min(height or math.huge,target)
            actor:ScaleTo(height/spec.Height)
            drawn = height
            Looks.apply(actor,plot:GetAttribute("Look"))
            actor.Parent = folder
        end
        -- The element that charges an Adult shows on its scales.
        local look=plot:GetAttribute("Look")
        if look and look~=actor:GetAttribute("Look") then Looks.apply(actor,look,1.6) end
        if math.abs(height-target)>.0001 then
            height += (target-height)*(1-math.exp(-7*dt))
            if math.abs(height-target)<.006 then height=target end
        end
        held=nil
        local time = clock()
        local t = time-start
        -- Every charge that arrives makes it swell for a moment.
        local bounce = if GuiService.ReducedMotionEnabled then 0 else math.sin(math.pi*math.clamp((t-C.Flow)/.36,0,1))*(if carries=="First" then FEAST elseif carries=="" then PLAIN else BOUNCE)
        local full = height*(1+(stage>1 and bounce or 0))
        if full~=drawn then
            drawn = full
            actor:ScaleTo(full/spec.Height)
        end
        -- The very first one is a feast: light, a wave over the ground and its first loud roar.
        if not cheered and t>=C.Flow then
            cheered=true
            local foot = actor:GetPivot().Position
            local own = plot:GetAttribute("OwnerId")==Players.LocalPlayer.UserId
            if not GuiService.ReducedMotionEnabled then
                if not (own and MyPlot.value("Soft")) then FX.burst(folder,foot+v(0,height*.55,0),height*.8,charge) end
                FX.shockwave(folder,foot+v(0,.3,0),height*1.6,charge)
            end
            if own then
                cry = cry or FX.soundBank(folder,{Baby={820661880,.6,1.2}})
                cry("Baby")
            end
        end
        local root = owner.Character and owner.Character:FindFirstChild("HumanoidRootPart")
        local base = if stage>1 then v(C.CenterX,.22,-3.15-height*Bodies.room(body,"Stand",stage)) else egg
        local mood=plot:GetAttribute("Mood")
        local p=C.Behaviour[math.max(2,stage)]
        -- Charging only pulls it back to its place. A mech keeps it there until the fight is over.
        local charged=mood=="Charging"
        local hits=plot:GetAttribute("Duel")
        local duel=stage==2 and hits~=nil and hits<C.Duel.Hits and not hatchedAt
        if stage==2 and hits and hits>blows then blow=time end
        blows=hits or 0
        local goal=if stage==1 or duel then Vector3.zero else plot:GetAttribute("Goal") or Vector3.zero
        if stage>1 then
            -- Stay between the north and south walls of the habitat that stands today.
            local tier=math.clamp(plot:GetAttribute("ModuleHabitat") or 1,1,#Layout.HabitatNorth)
            local shift=Layout.Pads.Charge.Z-5
            local minX=Layout.HabitatNorth[tier]-shift+height*(Bodies.room(body,"Side",stage)::any)
            local maxX=Layout.HabitatSouth-shift-height*(Bodies.room(body,"Side",stage)::any)
            if minX>maxX then minX=(minX+maxX)/2 maxX=minX end
            goal=v(math.clamp(base.X+goal.X,minX,maxX)-base.X,0,goal.Z)
        end
        local diff=goal-offset
        local speed=p.Speed*math.clamp(1.09-height*.009,.7,1)*(if mood=="Anticipation" or charged then C.Behaviour.ApproachSpeed else 1)
        local step=math.min(diff.Magnitude,speed*dt)
        if step>0 then offset+=diff.Unit*step end
        -- A fresh hatchling runs from the Hatchery to the charging station and shows the way.
        local run,heading,travel=0,0,Vector3.zero
        if hatchedAt and stage==2 then
            local u=(time-hatchedAt-HATCH_WAIT)/HATCH_RUN
            if u>=1 then hatchedAt=nil
            else
                local e=smooth(u)
                local from=v(egg.X,base.Y,egg.Z)
                run=1-e
                local function at(k) return from:Lerp(base,k)+v(-7*math.sin(k*math.pi),0,0) end
                travel=at(e)-base-offset
                local ahead=at(math.min(1,e+.03))-at(math.max(0,e-.01))
                heading=math.atan2(ahead.X,ahead.Z)*(1-smooth((u-.8)/.2))
                if u<0 then heading=0 end
            end
        end
        -- Its owner's screen tells the server that it stands there: then its first charge comes. It waits a moment for a
        -- player who is still on the way, because only from the pad do they see it grow.
        if stage==2 and not hatchedAt and (plot:GetAttribute("XP") or 0)==0 and owner==Players.LocalPlayer then
            arrived=arrived or time
            local feet=owner.Character and owner.Character:FindFirstChild("HumanoidRootPart")
            local near=feet and (feet.Position-origin:PointToWorldSpace(Layout.Pads.Charge)).Magnitude<C.Radius
            if (near or time-arrived>7) and time-told>.6 then
                told=time
                remote:FireServer("Arrive")
            end
        else arrived=nil end
        local moving=hatchedAt~=nil and run<1 and run>0
        local blend=1-math.exp(-7*dt)
        -- Legs that step carry the body level. Without them the whole body bobs and rolls.
        local steps=Bodies.walk(body.Motion,motors)
        walk+=(((step>.001 or moving) and 1 or 0)-walk)*blend
        stride+=dt*p.Tempo*(1.15-height*.008)*(moving and 2 or 1)
        rest+=((mood=="Resting" and 1 or 0)-rest)*blend
        roar+=((mood=="Roaring" and 1 or 0)-roar)*blend
        spar+=((duel and 1 or 0)-spar)*blend
        -- The blow itself: it jumps at the mech and back. How far depends on its own size.
        local u=time-blow
        local punch=if u<LUNGE then smooth(u/LUNGE) else 1-smooth((u-LUNGE)/BACK)
        local sway=if steps and body.Motion.Whole then 0 else math.sin(stride)*walk
        local travelled=Vector3.zero
        if stage>1 then
            base+=offset+travel
            local gap=(mech-base)*v(1,0,1)
            if punch>.001 and gap.Magnitude>1 then base+=gap.Unit*math.max(0,gap.Magnitude-2.6-height*.42)*punch end
            local flat=v(base.X,0,base.Z)
            if last then travelled=flat-last end
            metres+=travelled.Magnitude/(if body.Motion.short then body.Motion.short(way) else 1)
            last=flat
            base=v(base.X,.22+height*.13*math.sin(math.pi*math.clamp(u/(LUNGE+BACK),0,1))+(if steps then 0 else height*(moving and .045 or .012)*math.abs(sway)),base.Z)
        else offset=Vector3.zero end
        local delta = root and frame:PointToObjectSpace(root.Position)-base or Vector3.zAxis
        local focused=charged or mood=="Anticipation" or mood=="Curiosity"
        interest+=((focused and not moving and 1 or 0)*(1-spar)-interest)*blend
        local look=math.clamp(math.atan2(delta.X,delta.Z),-.87,.87)
        local direction=moving and 0 or math.clamp(diff.X*.4,-1.2,1.2)*walk
        -- With nothing to do it may look at the water or a passing drone. Energy ends that at once.
        local idle=stage>1 and not focused and not moving and mood~="Resting" and mood~="Roaring"
        local sight=idle and Attention.Plot==plot and Attention.Point
        if sight then
            local d=frame:PointToObjectSpace(sight)-base
            aside=math.clamp(math.atan2(d.X,d.Z),-.87,.87)
        end
        if focused then glance=0 end
        glance+=((sight and 1 or 0)-glance)*(1-math.exp(-3*dt))
        yaw+=(look*interest+(aside*glance+direction*(1-glance))*(1-interest)-yaw)*blend
        local turn=math.clamp(1.05-height*.022,.26,.72)
        -- Towards the mech while it stands there.
        if stage==2 and spar>.001 then heading+=math.atan2(mech.X-base.X,mech.Z-base.Z)*spar end
        if stage==1 then
            actor:PivotTo(origin*Layout.Egg)
        else
            actor:PivotTo(frame*CFrame.new(base)*rot(0,yaw*turn+heading,if steps then 0 else .055*sway))
        end
        -- What arrives goes through its whole body: arms out, chest and head up.
        local jolt = math.sin(math.pi*math.clamp((t-C.Flow)/.39,0,1))
        local reveal = stage>1 and (1-smooth((time-born)/.75)) or 0
        local pose = body.Motion.pose(stage,time-born,0,reveal)
        if stage>1 then
            if steps then
                -- It keeps looking at the deck while it goes sideways or back, so its feet have to know where it goes.
                if travelled.Magnitude>1e-4 then
                    local turned=math.atan2(travelled.X,travelled.Z)-(yaw*turn+heading)-way
                    way+=math.atan2(math.sin(turned),math.cos(turned))*(if walk<.15 then 1 else 1-math.exp(-10*dt))
                end
                steps(pose,stage,metres,walk,actor:GetScale(),way)
            end
            local boost=if carries=="First" then 1.4 elseif carries=="" then .2 else 1
            pose.ArmL*=rot(-1.1*punch,0,-boost*jolt*.53)
            pose.ArmR*=rot(-1.1*punch,0,boost*jolt*.53)
            pose.Neck*=rot(-boost*jolt*.23,0,0)
            pose.Jaw*=rot(.6*punch+(carries=="First" and .5*jolt or 0),0,0)
            local joy=charged and .6 or 0
            local sniff=mood=="Anticipation" and math.sin(time*p.Tempo)*p.Power or 0
            pose.Chest*=rot(.23*rest-.22*roar-.1*joy+.05*sniff,.07*sway,0)
            pose.Head*=rot(-.35*roar+.18*rest-.13*joy,0,mood=="Curiosity" and .32*p.Power or .09*sniff)
            pose.Jaw*=rot(.61*roar+.09*math.abs(sniff),0,0)
            local tailLimit=math.clamp(1.4-height*.035,.35,1)
            pose.Tail=CFrame.identity:Lerp(pose.Tail*rot(.12*rest,.32*sway+.21*sniff,0),tailLimit)
            pose.ArmL*=rot(.32*sway,0,-.24*roar)
            pose.ArmR*=rot(-.32*sway,0,.24*roar)
            pose.Neck *= rot(.13*interest,(1-turn)*yaw,0)
            pose.Head *= rot(.14*interest-.1*glance-.12*boost*jolt+.3*punch,0,0)
            pose.Chest *= rot(-.11*boost*jolt+.25*punch,0,0)
        end
        Bodies.apply(motors,pose,actor:GetScale())
    end)
    local view = {}
    function view.height() return height or 0, actor and actor.Parent and actor:GetPivot().Position end
    function view.destroy()
        for _,connection in connections do connection:Disconnect() end
        if actor then actor:Destroy() actor=nil end
    end
    return view
end
