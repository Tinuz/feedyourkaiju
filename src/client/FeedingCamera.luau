local Run = game:GetService("RunService")
local Layout = require(game.ReplicatedStorage.FeedYourKaijuShared.Layout)
local MyPlot = require(script.Parent.MyPlot)
local Now = require(script.Parent.Reveal.Now)
local player = game.Players.LocalPlayer
local v = Vector3.new

-- Let Roblox handle input and zoom normally underneath a temporary feeding view.
return function(plot,height,config)
    local weight,last,normal,release = 0,nil,nil,0
    local origin=plot:GetAttribute("Origin")
    local frame=origin*Layout.FeedFrame
    local pad=origin:PointToWorldSpace(Layout.Pads.Feed)
    local function framed(h)
        local center=v((5+config.centerX(h))*.5,h*.45+1,-h*.19)
        local distance=math.max(18,h*1.35+6)
        local eye=center+v(.66,.34,.73)*distance
        return CFrame.lookAt(frame:PointToWorldSpace(eye),frame:PointToWorldSpace(center))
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
        if onPad and (plot:GetAttribute("Busy") or (MyPlot.value("Carried") or 0)>0) then
            release=time()+1.3
        end
        local active=onPad and (time()<release or height()>12)
        weight+=((active and 1 or 0)-weight)*(1-math.exp(-5*dt))
        if weight<.002 then return end
        normal,last=camera.CFrame,camera
        camera.CFrame=normal:Lerp(framed(height()),weight)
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
