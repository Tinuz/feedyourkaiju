local Run = game:GetService("RunService")
local player = game.Players.LocalPlayer
local v = Vector3.new

-- Let Roblox handle input and zoom normally underneath a temporary feeding view.
return function(plot,height,config)
    local weight,last,normal,release = 0,nil,nil,0
    Run:BindToRenderStep("RestoreFeedingView",Enum.RenderPriority.Camera.Value-1,function()
        if normal and last==workspace.CurrentCamera then last.CFrame=normal end
        normal=nil
    end)
    Run:BindToRenderStep("FrameFeeding",Enum.RenderPriority.Camera.Value+1,function(dt)
        local camera=workspace.CurrentCamera
        local root=player.Character and player.Character:FindFirstChild("HumanoidRootPart")
        if not camera or camera.CameraType~=Enum.CameraType.Custom or not root then return end
        local onPad=plot:GetAttribute("OwnerId")==player.UserId and
            (root.Position-plot.Pads.Feed.Position).Magnitude<config.Radius
        if onPad and (plot:GetAttribute("Busy") or (plot:GetAttribute("Carried") or 0)>0) then
            release=time()+1.3
        end
        local active=onPad and (time()<release or height()>12)
        weight+=((active and 1 or 0)-weight)*(1-math.exp(-5*dt))
        if weight<.002 then return end
        local h=height()
        local center=v((5+config.centerX(h))*.5,h*.45+1,-h*.19)
        local distance=math.max(18,h*1.35+6)
        local eye=center+v(.66,.34,.73)*distance
        normal,last=camera.CFrame,camera
        camera.CFrame=normal:Lerp(CFrame.lookAt(eye,center),weight)
    end)
end
