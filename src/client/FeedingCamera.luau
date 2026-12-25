local Run = game:GetService("RunService")
local Layout = require(game.ReplicatedStorage.FeedYourKaijuShared.Layout)
local MyPlot = require(script.Parent.MyPlot)
local Now = require(script.Parent.Reveal.Now)
local player = game.Players.LocalPlayer
local v = Vector3.new

-- Let Roblox handle input and zoom normally underneath a temporary view of the charging Kaiju.
return function(plot,height,config)
    local weight,last,normal,release,fight = 0,nil,nil,0,0
    local origin=plot:GetAttribute("Origin")
    local frame=origin*Layout.FeedFrame
    local pad=origin:PointToWorldSpace(Layout.Pads.Charge)
    -- On a phone the button covers the lower part of the screen: look a little lower, so the Kaiju stands above it.
    local function aim(eye,center,lower)
        local tall=workspace.CurrentCamera.ViewportSize.Y
        return CFrame.lookAt(frame:PointToWorldSpace(eye),frame:PointToWorldSpace(center))*CFrame.Angles(-math.rad(lower)*math.clamp((640-tall)/200,0,1),0,0)
    end
    local function framed(h)
        local center=v(config.CenterX,h*.45+1,-h*.19)
        local distance=math.max(18,h*1.35+6)
        -- Straight over the player: so the pylons stand on both sides of the Kaiju and the converter beside the pad.
        -- A small one would sit behind the player's back: then the camera steps aside.
        local side=math.clamp((13-h)/5,0,1)
        local eye=center+v(.1+.36*side,.42-.04*side,.9-.1*side)*distance
        return aim(eye,center,2+6*side)
    end
    -- The fight with the mech from the side: both of them in the picture, with the player in front.
    local mech=frame:PointToObjectSpace(origin:PointToWorldSpace(Layout.Mech.Position))
    local function ringside(h)
        local center=v((5+mech.X)*.5,5,mech.Z)
        return aim(center+v(mech.X>5 and -.16 or .16,.36,.92)*(24+h*.4),center,8)
    end
    Run:BindToRenderStep("RestoreFeedingView",Enum.RenderPriority.Camera.Value-1,function()
        if normal and last==workspace.CurrentCamera then last.CFrame=normal end
        normal=nil
    end)
    Run:BindToRenderStep("FrameFeeding",Enum.RenderPriority.Camera.Value+1,function(dt)
        local camera=workspace.CurrentCamera
        local root=player.Character and player.Character:FindFirstChild("HumanoidRootPart")
        if not camera or camera.CameraType~=Enum.CameraType.Custom or not root then return end
        local onPad=(plot:GetAttribute("Stage") or 1)>1 and (root.Position-pad).Magnitude<config.Radius
        -- A fight, energy on its way or a Kaiju that is ready to grow up: then the player looks at the Kaiju.
        if onPad and (plot:GetAttribute("Duel") or plot:GetAttribute("Mood")=="Charging" or (MyPlot.value("Stored") or 0)>0) then
            release=math.max(release,time()+1.3)
        end
        -- The very first charge: from its arrival until it has roared.
        if onPad and plot:GetAttribute("XP")==0 then release=time()+3.4 end
        local active=onPad and (time()<release or height()>12)
        weight+=((active and 1 or 0)-weight)*(1-math.exp(-5*dt))
        local duel=plot:GetAttribute("Duel")
        fight+=((duel and 1 or 0)-fight)*(1-math.exp(-4*dt))
        if weight<.002 then return end
        normal,last=camera.CFrame,camera
        local view=framed(height())
        if fight>.002 then view=view:Lerp(ringside(height()),fight) end
        camera.CFrame=normal:Lerp(view,weight)
    end)
    -- What a reveal hands the picture back to: the view the player gets for a Kaiju of this height.
    -- take: from now on, so nothing has to glide into place.
    function Now.feedView(view,h,take)
        local root=player.Character and player.Character:FindFirstChild("HumanoidRootPart")
        local onPad=root and (root.Position-pad).Magnitude<config.Radius
        local k=onPad and h>12 and 1 or 0
        if take then weight,normal=k,nil if k>0 then release=time()+1.3 end end
        return view:Lerp(framed(h),k)
    end
end
