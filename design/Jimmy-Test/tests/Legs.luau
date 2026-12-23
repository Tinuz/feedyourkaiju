-- TEMPORARY. Plays like a child: only reacts to what is on the screen, with a human delay. JimmyMode: "play".
if workspace:GetAttribute("JimmyMode")~="play" then return end
local Run=game:GetService("RunService")
local player=game.Players.LocalPlayer
local SEE,TAP=workspace:GetAttribute("JimmySee") or 1.2,workspace:GetAttribute("JimmyTap") or 1.0
local function say(t) player:SetAttribute("JimmySays",t) end
local action=game.ReplicatedStorage:WaitForChild("FeedYourKaijuShared"):WaitForChild("Inputs"):WaitForChild("Facility"):WaitForChild("Primary")
local gui=player:WaitForChild("PlayerGui")
local dir=Vector3.zero
Run:BindToRenderStep("JimmyLegs",Enum.RenderPriority.Input.Value+1,function() if dir.Magnitude>0 then player:Move(dir,false) end end)
local function onscreen(p)
    local cam=workspace.CurrentCamera local s,ok=cam:WorldToViewportPoint(p)
    return ok and s.X>0 and s.Y>0 and s.X<cam.ViewportSize.X and s.Y<cam.ViewportSize.Y
end
local function flat(v) return v*Vector3.new(1,0,1) end
local routine,routineAt=nil,0
local Layout=require(game.ReplicatedStorage.FeedYourKaijuShared.Layout)
local path=game:GetService("PathfindingService"):CreatePath({AgentRadius=1.5,AgentHeight=5,AgentCanJump=false,WaypointSpacing=5})
function remember(root)
    local plot=game.ReplicatedStorage.FacilityPlots["Plot_"..player:GetAttribute("Slot")]
    local origin=plot:GetAttribute("Origin")
    local own=gui.FacilityState
    local function get(k) local v=own:GetAttribute(k) if v==nil then v=plot:GetAttribute(k) end return v or 0 end
    local to
    if get("Carried")>0 then to="Feed" elseif get("ReadyPlants")>=3 then to="Supply" elseif get("Stored")>0 then to="Collect" end
    local goal
    if to then goal=origin:PointToWorldSpace(Layout.Pads[to]) else
        local best=math.huge
        for _,c in workspace.Facilities[plot.Name].Crops:GetChildren() do local d=(c:GetPivot().Position-root.Position).Magnitude if d<best then best,goal=d,c:GetPivot().Position end end
        if not goal and get("ReadyPlants")>0 then goal=origin:PointToWorldSpace(Layout.Pads.Supply) end
    end
    if not goal then return end
    if (goal-root.Position).Magnitude<7 then return goal end
    local ok=pcall(path.ComputeAsync,path,root.Position-Vector3.new(0,2.8,0),goal)
    if ok and path.Status==Enum.PathStatus.Success then for _,w in path:GetWaypoints() do if flat(w.Position-root.Position).Magnitude>3.5 then return w.Position end end end
    return goal
end
local cue,since,goal,seen,lost=nil,0,nil,0,0
local done=0
while true do
    task.wait()
    local now=os.clock()
    local root=player.Character and player.Character:FindFirstChild("HumanoidRootPart")
    local hud=gui:FindFirstChild("Research")
    if not root or not hud or not hud.Enabled then dir=Vector3.zero cue=nil continue end
    local dock=hud.Controls
    local button=dock.Visible and dock.Actions.Visible and dock.Actions.Primary.Visible and dock.Actions.Primary.BackgroundTransparency<.4
    local text=button and dock.Actions.Primary.Main.Text or nil
    local kind=text and text:gsub("%d+","#")
    if kind~=cue then cue,since=kind,now end
    -- A big coloured button: stop and tap it.
    if kind and not kind:find("Titan Log") and not kind:find("Grow ") and not kind:find("Choose") and not kind:find("Open research") then
        dir=Vector3.zero
        if now-since>TAP then
            say(("tap '%s' #%d"):format(text,done)) done+=1
            action:Fire(true) task.wait(.08) action:Fire(false)
            since=now+.6
        end
        continue
    end
    -- Otherwise he runs after the arrows, or after the marker when there are none.
    local target=workspace.Terrain:FindFirstChild("GuideTarget")
    local marker=gui:FindFirstChild("GuideMarker")
    local best,far=nil,0
    if marker and marker.Enabled and target then
        if goal~=target.WorldPosition*Vector3.new(1,0,1) and (not goal or (goal-flat(target.WorldPosition)).Magnitude>12) then seen=now end
        goal=flat(target.WorldPosition)
        for _,a in workspace.Guide:GetChildren() do
            local d=flat(a.Position-root.Position).Magnitude
            if a.Transparency<.95 and onscreen(a.Position) and d<11 and d>far then best,far=a.Position,d end
        end
        if not best and onscreen(target.WorldPosition) then best=target.WorldPosition end
        if flat(target.WorldPosition-root.Position).Magnitude<9 then best=target.WorldPosition end
    end
    if best then
        lost=0
        if now-seen>SEE then
            local way=flat(best-root.Position)
            dir=way.Magnitude>1 and way.Unit or Vector3.zero
            say("follow")
        else dir=Vector3.zero say("looks") end
    else
        if lost==0 then lost=now end
        -- Nothing to follow for three seconds: he repeats what he has learned.
        if now-lost>3 then
            if not routine or now-routineAt>.6 then routine,routineAt=remember(root),now end
            local p=routine
            if p then
                local way=flat(p-root.Position)
                dir=way.Magnitude>1.2 and way.Unit or Vector3.zero
                say("NO CUE: repeats the routine")
            else dir=Vector3.zero say("NO CUE: waits") end
        else dir=Vector3.zero say("EN NU?") end
    end
end
