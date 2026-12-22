local Run = game:GetService("RunService")
local Players = game:GetService("Players")
local motion = require(script.Parent.VoltideMotion)
local forms = game.ReplicatedStorage:WaitForChild("VoltideForms")
local food = require(game.ReplicatedStorage.FeedYourKaijuShared.Biomass)
local v = Vector3.new
local rot = CFrame.Angles
local smooth = motion.smooth
local function clock() return workspace:GetServerTimeNow() end

return function(plot,C)
    local actor,stage,height,rig,born
    local yaw,interest = 0,0
    local offset,stride,walk,rest,roar = Vector3.zero,0,0,0,0
    local kindNow
    local start,origin,flying = -100
    local motors = {}
    local function clear()
        if flying then flying:Destroy() flying=nil end
    end
    plot.Interaction.OnClientEvent:Connect(function(event,kind,pos,time)
        if event~="Throw" then return end
        clear()
        start,origin,kindNow = time,pos,kind
        flying = food(kind)
        flying:PivotTo(CFrame.new(pos))
        flying.Parent = workspace
    end)
    Run.PreSimulation:Connect(function(dt)
        if Players.LocalPlayer:GetAttribute("Deployed") then
            if actor then actor.Parent=nil end
            return
        elseif actor and not actor.Parent then actor.Parent=plot end
        local nextStage = plot:GetAttribute("Stage")
        if not nextStage then return end
        local spec = C.Forms[nextStage]
        local _,scale = C.growth(nextStage,plot:GetAttribute("XP"))
        if stage~=nextStage then
            if actor then actor:Destroy() end
            stage,born = nextStage,clock()
            actor = forms[spec.Model]:Clone()
            actor.Name = "Voltide"
            rig = actor.Rig
            table.clear(motors)
            for _,p in rig:GetChildren() do motors[p.Name] = p:FindFirstChild("Motor") end
            height = if stage<=2 then spec.Height*scale else math.min(height or math.huge,spec.Height*scale)
            actor:ScaleTo(height/spec.Height)
            actor:PivotTo(CFrame.new(5,.72,-5.5))
            actor.Parent = plot
        end
        local target = spec.Height*scale
        if math.abs(height-target)>.0001 then
            height += (target-height)*(1-math.exp(-7*dt))
            if math.abs(height-target)<.006 then height=target end
            actor:ScaleTo(height/spec.Height)
        end
        local time = clock()
        local t = time-start
        local owner = Players:GetPlayerByUserId(plot:GetAttribute("OwnerId"))
        local root = owner and owner.Character and owner.Character:FindFirstChild("HumanoidRootPart")
        local base = v(5,.71,-5.5)
        if stage>1 then
            -- Reserve the belt and generator lane on the left as the claws widen.
            local center=C.centerX(height)
            base = v(center,.22,-3.15-height*.42)
        end
        local mood=plot:GetAttribute("Mood")
        local p=C.Behaviour[math.max(2,stage)]
        local eating=t<C.FeedInterval or plot:GetAttribute("Busy")
        local goal=if eating or stage==1 then Vector3.zero else plot:GetAttribute("Goal") or Vector3.zero
        if stage>1 then
            local minX=height*.36-1.6
            local maxX=29-height*.37
            goal=v(math.clamp(base.X+goal.X,minX,maxX)-base.X,0,goal.Z)
        end
        local diff=goal-offset
        local speed=p.Speed*math.clamp(1.09-height*.009,.7,1)*(if mood=="Anticipation" then C.Behaviour.ApproachSpeed else 1)
        if eating then speed=math.max(speed,diff.Magnitude*10) end
        local step=math.min(diff.Magnitude,speed*dt)
        if step>0 then offset+=diff.Unit*step end
        local blend=1-math.exp(-7*dt)
        walk+=((step>.001 and not eating and 1 or 0)-walk)*blend
        stride+=dt*p.Tempo*(1.15-height*.008)
        rest+=((mood=="Resting" and not eating and 1 or 0)-rest)*blend
        roar+=((mood=="Roaring" and not eating and 1 or 0)-roar)*blend
        local sway=math.sin(stride)*walk
        if stage>1 then
            base+=offset
            base=v(base.X,.22+.49*math.clamp(1-(base-v(5,base.Y,-5.5)).Magnitude/4,0,1)
                +height*.012*math.abs(sway),base.Z)
        else offset=Vector3.zero end
        local delta = root and root.Position-base or Vector3.zAxis
        local focused=eating or mood=="Anticipation" or mood=="Curiosity"
        interest+=((focused and 1 or 0)-interest)*blend
        local look=math.clamp(math.atan2(delta.X,delta.Z),-.87,.87)
        local direction=math.clamp(diff.X*.4,-1.2,1.2)*walk
        yaw+=(look*interest+direction*(1-interest)-yaw)*blend
        local turn=math.clamp(1.05-height*.022,.26,.72)
        actor:PivotTo(CFrame.new(base)*rot(0,yaw*turn,.055*sway))
        local catch = smooth(t/C.Flight)*(1-smooth((t-C.Flight)/.19))
        local gulp = math.sin(math.pi*math.clamp((t-C.Flight)/.39,0,1))
        local reveal = stage>1 and (1-smooth((time-born)/.75)) or 0
        local pose = motion.pose(stage,time-born,0,reveal)
        if stage>1 then
            local boost=if kindNow and C.Food[kindNow].XP>=30 then 1 elseif kindNow=="Enhanced" then .52 else 0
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
            pose.Head *= rot(.14*interest+.11*catch-.19*gulp,0,.1*gulp)
            pose.Jaw = pose.Jaw:Lerp(rot(.72,0,0),catch)*rot(.13*gulp*gulp,0,0)
            pose.Chest *= rot(.08*catch-.11*gulp,0,0)
        end
        for key,value in pose do motors[key].Transform = value end
    end)
    Run.PostSimulation:Connect(function()
        if not flying then return end
        local t = clock()-start
        if t>=C.Bite-.035 or not rig or not rig:FindFirstChild("Head") then clear() return end
        local f = math.clamp(t/C.Flight,0,1)
        local mouth = rig.Head.CFrame:PointToWorldSpace(v(0,-.061,.144)*height)
        local point = origin:Lerp(mouth,f)+v(0,math.max(10,height*.6)*f*(1-f),0)
        flying:PivotTo(CFrame.new(point)*rot(f*5,0,f*3))
        if f==1 then flying:ScaleTo(math.max(.06,1-(t-C.Flight)/(C.Bite-C.Flight-.035))) end
    end)
    return function() return height or 0 end
end
