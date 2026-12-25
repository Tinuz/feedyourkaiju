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
local food = require(game.ReplicatedStorage.FeedYourKaijuShared.Biomass)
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
-- How far it swells while it swallows: any meal, and the very first one.
local BOUNCE, FEAST = .05, .17

-- Draws the Kaiju of one plot from its replicated state. All positions below are in the
-- feeding frame (pad at 5,0,3 and the Kaiju towards -Z); frame turns them into the world.
-- Everything here is what a neighbour may see too. Returns height() and destroy().
return function(plot,C)
    local origin = plot:GetAttribute("Origin")
    local frame = origin*Layout.FeedFrame
    local egg = frame:PointToObjectSpace(origin:PointToWorldSpace(Layout.Egg.Position))
    local actor,stage,height,rig,born
    local yaw,interest = 0,0
    local glance,aside = 0,0
    local offset,stride,walk,rest,roar = Vector3.zero,0,0,0,0
    local kindNow
    local start,throwFrom,flying = -100
    local feast,cheered = false,true
    local drawn,cry
    local hatchedAt
    local nested,perch = false,0
    local motors = {}
    local connections = {}
    local waiting,skipped = 0,0
    local metres,last,way = 0,nil,0
    local held
    local function clear()
        if flying then flying:Destroy() flying=nil end
    end
    local function distance()
        local camera = workspace.CurrentCamera
        return camera and (camera.CFrame.Position-origin.Position).Magnitude or math.huge
    end
    local function near() return distance()<VIEW end
    connections[1]=plot:WaitForChild("Interaction").OnClientEvent:Connect(function(event,kind,pos,time,first)
        if event~="Throw" or Now.Plot==plot or not near() then return end
        clear()
        start,throwFrom,kindNow = time,pos,kind
        feast,cheered = first==true,first~=true
        flying = food(kind)
        flying:PivotTo(CFrame.new(pos))
        flying.Parent = folder
    end)
    connections[2]=Run.PreSimulation:Connect(function(dt)
        local nextStage = plot:GetAttribute("Stage")
        local owner = Players:GetPlayerByUserId(plot:GetAttribute("OwnerId") or 0)
        if not nextStage or not owner then
            if actor then actor:Destroy() actor=nil end
            stage,height,hatchedAt,offset,nested=nil,nil,nil,Vector3.zero,false
            return
        end
        -- A reveal draws this Kaiju itself. Until its first picture the old form stays where it is.
        if Now.hold(plot) then
            held=true
            clear()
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
        -- What an Adult eats shows on its scales.
        local look=plot:GetAttribute("Look")
        if look and look~=actor:GetAttribute("Look") then Looks.apply(actor,look,1.6) end
        if math.abs(height-target)>.0001 then
            height += (target-height)*(1-math.exp(-7*dt))
            if math.abs(height-target)<.006 then height=target end
        end
        held=nil
        local time = clock()
        local t = time-start
        -- Every bite makes it bounce.
        local bounce = if GuiService.ReducedMotionEnabled then 0 else math.sin(math.pi*math.clamp((t-C.Flight)/.36,0,1))*(feast and FEAST or BOUNCE)
        local full = height*(1+(stage>1 and bounce or 0))
        if full~=drawn then
            drawn = full
            actor:ScaleTo(full/spec.Height)
        end
        -- The very first one is a feast: light, a wave over the ground and its first loud roar.
        if not cheered and t>=C.Bite then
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
        -- The first hatchling stays in its nest until its first bite is down.
        local nest = stage==2 and plot:GetAttribute("Nest")==true
        if nest then hatchedAt,perch=nil,egg.Y-.22
        elseif nested then hatchedAt=time-HATCH_WAIT+.2 end
        nested = nest
        local root = owner.Character and owner.Character:FindFirstChild("HumanoidRootPart")
        local base = if stage>1 and not nest then v(C.centerX(height),.22,-3.15-height*Bodies.room(body,"Stand",stage)) else egg
        local mood=plot:GetAttribute("Mood")
        local p=C.Behaviour[math.max(2,stage)]
        local eating=t<C.FeedInterval or plot:GetAttribute("Busy")
        local goal=if eating or nest or stage==1 then Vector3.zero else plot:GetAttribute("Goal") or Vector3.zero
        if stage>1 then
            -- Stay between the north and south walls of the habitat that stands today.
            local tier=math.clamp(plot:GetAttribute("ModuleHabitat") or 1,1,#Layout.HabitatNorth)
            local shift=Layout.Pads.Feed.Z-5
            local minX=Layout.HabitatNorth[tier]-shift+height*(Bodies.room(body,"Side",stage)::any)
            local maxX=Layout.HabitatSouth-shift-height*(Bodies.room(body,"Side",stage)::any)
            if minX>maxX then minX=(minX+maxX)/2 maxX=minX end
            goal=v(math.clamp(base.X+goal.X,minX,maxX)-base.X,0,goal.Z)
        end
        local diff=goal-offset
        local speed=p.Speed*math.clamp(1.09-height*.009,.7,1)*(if mood=="Anticipation" then C.Behaviour.ApproachSpeed else 1)
        if eating then speed=math.max(speed,diff.Magnitude*10) end
        local step=math.min(diff.Magnitude,speed*dt)
        if step>0 then offset+=diff.Unit*step end
        -- A fresh hatchling runs from the Hatchery to the Feeding Deck and shows the way.
        local run,heading,travel=0,0,Vector3.zero
        if hatchedAt and stage==2 then
            local u=(time-hatchedAt-HATCH_WAIT)/HATCH_RUN
            if u>=1 or eating then hatchedAt=nil
            else
                local e=smooth(u)
                local from=v(egg.X,base.Y,egg.Z)
                run=1-e
                local function at(k) return from:Lerp(base,k)+v(-7*math.sin(k*math.pi),0,0) end
                travel=at(e)-base-offset
                local ahead=at(math.min(1,e+.03))-at(math.max(0,e-.01))
                heading=math.atan2(ahead.X,ahead.Z)*(1-smooth((u-.8)/.2))
                if u<0 then heading=0 end
                perch*=1-smooth(u/.07)
            end
        elseif not nest then perch=0 end
        local moving=hatchedAt~=nil and run<1 and run>0
        local blend=1-math.exp(-7*dt)
        -- Legs that step carry the body level. Without them the whole body bobs and rolls.
        local steps=Bodies.walk(body.Motion,motors)
        -- Food makes it hurry back to its place: something with legs runs there.
        walk+=(((step>.001 and (steps or not eating) or moving) and 1 or 0)-walk)*blend
        stride+=dt*p.Tempo*(1.15-height*.008)*(moving and 2 or 1)
        rest+=((mood=="Resting" and not eating and 1 or 0)-rest)*blend
        roar+=((mood=="Roaring" and not eating and 1 or 0)-roar)*blend
        local sway=if steps and body.Motion.Whole then 0 else math.sin(stride)*walk
        local travelled=Vector3.zero
        if stage>1 then
            base+=offset+travel
            local flat=v(base.X,0,base.Z)
            if last then travelled=flat-last end
            metres+=travelled.Magnitude/(if body.Motion.short then body.Motion.short(way) else 1)
            last=flat
            base=v(base.X,.22+perch+(if steps then 0 else height*(moving and .045 or .012)*math.abs(sway)),base.Z)
        else offset=Vector3.zero end
        local delta = root and frame:PointToObjectSpace(root.Position)-base or Vector3.zAxis
        local focused=eating or mood=="Anticipation" or mood=="Curiosity"
        interest+=((focused and not moving and 1 or 0)-interest)*blend
        local look=math.clamp(math.atan2(delta.X,delta.Z),-.87,.87)
        local direction=moving and 0 or math.clamp(diff.X*.4,-1.2,1.2)*walk
        -- With nobody to feed him he may look at the water or a passing drone. Real food ends that at once.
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
        if stage==1 then
            actor:PivotTo(origin*Layout.Egg)
        else
            actor:PivotTo(frame*CFrame.new(base)*rot(0,yaw*turn+heading,if steps then 0 else .055*sway))
        end
        local catch = smooth(t/C.Flight)*(1-smooth((t-C.Flight)/.19))
        local gulp = math.sin(math.pi*math.clamp((t-C.Flight)/.39,0,1))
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
            local boost=if feast then 1.4 elseif kindNow and C.Food[kindNow].XP>=30 then 1 elseif kindNow=="Enhanced" then .52 else 0
            pose.ArmL*=rot(0,0,-boost*gulp*.53)
            pose.ArmR*=rot(0,0,boost*gulp*.53)
            pose.Neck*=rot(-boost*gulp*.23,0,0)
            local joy=mood=="Satisfied" and 1 or 0
            local sniff=mood=="Anticipation" and math.sin(time*p.Tempo)*p.Power or 0
            pose.Chest*=rot(.23*rest-.22*roar-.1*joy+.05*sniff,.07*sway,0)
            pose.Head*=rot(-.35*roar+.18*rest-.13*joy,0,mood=="Curiosity" and .32*p.Power or .09*sniff)
            pose.Jaw*=rot(.61*roar+.09*math.abs(sniff),0,0)
            local tailLimit=math.clamp(1.4-height*.035,.35,1)
            pose.Tail=CFrame.identity:Lerp(pose.Tail*rot(.12*rest,.32*sway+.21*sniff,0),tailLimit)
            pose.ArmL*=rot(.32*sway,0,-.24*roar)
            pose.ArmR*=rot(-.32*sway,0,.24*roar)
            pose.Neck *= rot(.13*interest+.12*catch-.25*gulp,(1-turn)*yaw,0)
            pose.Head *= rot(.14*interest-.1*glance+.11*catch-.19*gulp,0,.1*gulp)
            pose.Jaw = pose.Jaw:Lerp(rot(.72,0,0),catch)*rot(.13*gulp*gulp,0,0)
            pose.Chest *= rot(.08*catch-.11*gulp,0,0)
        end
        Bodies.apply(motors,pose,actor:GetScale())
    end)
    connections[3]=Run.PostSimulation:Connect(function()
        if not flying then return end
        local t = clock()-start
        if t>=C.Bite-.035 or not rig or not rig:FindFirstChild("Head") then clear() return end
        local f = math.clamp(t/C.Flight,0,1)
        local mouth = Bodies.mouth(rig,height,v(0,-.061,.144))
        local point = throwFrom:Lerp(mouth,f)+v(0,math.max(10,height*.6)*f*(1-f),0)
        flying:PivotTo(CFrame.new(point)*rot(f*5,0,f*3))
        if f==1 then flying:ScaleTo(math.max(.06,1-(t-C.Flight)/(C.Bite-C.Flight-.035))) end
    end)
    local view = {}
    function view.height() return height or 0, actor and actor.Parent and actor:GetPivot().Position end
    function view.destroy()
        for _,connection in connections do connection:Disconnect() end
        clear()
        if actor then actor:Destroy() actor=nil end
    end
    return view
end
