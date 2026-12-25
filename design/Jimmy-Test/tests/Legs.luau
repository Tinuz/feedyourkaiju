-- TEMPORARY. Plays like a child: only reacts to what is on the screen, with a human delay. JimmyMode: "play".
-- Copy to src/client/_JimmyLegs.client.luau, with design/Core-Loop/Fight.luau beside it as _JimmyFight.luau, and
-- Recorder.luau as _JimmyRecorder.client.luau. Remove all three afterwards. Workspace attributes: ProgressTest (a new
-- name), JimmyMode, JimmySee and JimmyTap (seconds), JimmyMash (seconds between two taps on a button that stays).
if workspace:GetAttribute("JimmyMode")~="play" then return end
local Run=game:GetService("RunService")
local player=game.Players.LocalPlayer
local SEE,TAP=workspace:GetAttribute("JimmySee") or 1.2,workspace:GetAttribute("JimmyTap") or 1.0
local MASH=workspace:GetAttribute("JimmyMash") or .38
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
    if get("Materials")>=3 then to="Supply" end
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
local turned,TURN=0,.8
local held,heldAt,walked=nil,0,0
local done=0
local mashing
-- An attack: he reads the buttons for two seconds, takes the first place that is open and fights like a beginner.
-- A script cannot press these buttons, so it sends what they send.
local shared=game.ReplicatedStorage.FeedYourKaijuShared
local RC,Arena,L,Z=require(shared.RampageConfig),require(shared.AttackWorlds.Arena),require(shared.Lineage),require(shared.Zones)
local Fight=require(script.Parent:WaitForChild("_JimmyFight"))
local raid=game.ReplicatedStorage:WaitForChild("Rampage")
local round
raid.OnClientEvent:Connect(function(op,id,a,b,c,d,e,f,species)
    if op=="Begin" then
        local form,field=RC.profile(a,b,species),Arena.of(d)
        round={id=id,pos=field.Start,yaw=field.Yaw,reach=form.Reach,body=form.Radius,hp=c,max=c,key=d,trait=L.read(e),threat=f,down={},drops={},units={},started=os.clock()}
    elseif round and id==round.id then
        if op=="Pose" then if not round.moved then round.moved,round.started=true,os.clock() end round.pos,round.yaw=a,b
        elseif op=="Defense" then
            local boss=false
            for _,u in a do boss=boss or u.kind=="Guardian" end
            if round.boss and not boss then round.guardian=true end
            round.boss=round.boss or boss round.units,round.hp=a,b
        elseif op=="Drop" then round.drops[a]=c
        elseif op=="Pickup" then round.drops[a]=nil
        elseif op=="Impact" then for _,h in b do if h.hp<=0 then round.down[h.id]=true end end
        elseif op=="Scorch" then for _,h in a do if h.hp<=0 then round.down[h.id]=true end end
        elseif op=="End" then round.result=a end
    end
end)
local function find(name)
    for _,g in gui:GetChildren() do local o=g:IsA("ScreenGui") and g:FindFirstChild(name,true) if o then return o end end
end
local function button(text)
    for _,g in gui:GetChildren() do
        for _,o in g.Name:find("^Rampage") and g:GetDescendants() or {} do
            if o:IsA("TextButton") and o.Text:find(text,1,true) and o.Visible and o.Parent.Visible and o.AbsoluteSize.X>0 then return o end
        end
    end
end
local function attack()
    say("looks at the list of cities") task.wait(2.2)
    local go=button("GO!")
    if not go then say("NO CITY TO TAP") task.wait(2) return end
    local zone
    for _,k in Z.Order do if go.Text:find(Z.ById[k].Name,1,true) then zone=k end end
    say("tap city "..tostring(zone))
    round=nil
    find("Zones").Parent.Visible=false
    raid:FireServer("Deploy",0,zone,{threat=1,fighter="Current"})
    local limit=os.clock()+8
    while not round and os.clock()<limit do task.wait(.05) end
    if not round then say("ATTACK DID NOT START") return end
    local s=round
    while not s.moved and os.clock()<limit+12 do task.wait(.1) end
    say("fights")
    while not s.result and os.clock()-s.started<240 do
        Fight.act(s,os.clock(),function(op,...) raid:FireServer(op,s.id,...) end,Fight.Skills.beginner,"win")
        task.wait(.066)
    end
    local x=s.result
    say(x and ("result %s guardian=%s $%d Lava %d Volt %d Slime %d Alloy %d in %.0f s"):format(tostring(x.reason),tostring(x.guardian),x.cash+x.extraCash,x.total.Core,x.total.Cell,x.total.Module,x.total.Scrap,os.clock()-s.started) or "NO RESULT")
    task.wait(3.5)
    local home=button("Go home")
    say(home and "tap 'Go home'" or "NO BUTTON TO GO HOME")
    if home then home.Parent.Visible=false end
    task.wait(.5)
end
while true do
    task.wait()
    local now=os.clock()
    local root=player.Character and player.Character:FindFirstChild("HumanoidRootPart")
    local hud=gui:FindFirstChild("Research")
    local places=find("Zones")
    if places and places.Parent.Visible then dir=Vector3.zero attack() cue=nil continue end
    if not root or not hud or not hud.Enabled then dir=Vector3.zero cue=nil continue end
    local dock=hud.Controls
    local button=dock.Visible and dock.Actions.Visible and dock.Actions.Primary.Visible and dock.Actions.Primary.BackgroundTransparency<.4
    local text=button and dock.Actions.Primary.Main.Text or nil
    local kind=text and text:gsub("%d+","#")
    if kind~=cue then
        cue,since=kind,now
        if kind then mashing=nil end
    end
    -- A big coloured button: stop and tap it.
    if kind and not kind:find("Titan Log") and not kind:find("Grow ") and not kind:find("Choose") and not kind:find("Open research") then
        dir=Vector3.zero
        -- The first tap takes a moment, the next ones on the same button follow at once.
        if now-since>(mashing==kind and MASH or TAP) then
            mashing=kind
            say(("tap '%s' #%d"):format(text,done)) done+=1
            action:Fire(true) task.wait(.08) action:Fire(false)
            since=now+.08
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
        -- The marker sticks to the side of the screen: the goal is behind him. He turns around, sees the arrows
        -- there and follows them. That costs him as long as something new.
        local rim=gui:FindFirstChild("GuideEdge")
        if not best and rim and rim.Enabled then
            if turned==0 then turned=now end
            for _,a in workspace.Guide:GetChildren() do
                local d=flat(a.Position-root.Position).Magnitude
                if a.Transparency<.95 and d<11 and d>far then best,far=a.Position,d end
            end
            if now-turned<TURN then best=nil dir=Vector3.zero say("turns to the marker at the edge") continue end
        else turned=0 end
    end
    if best then
        lost=0
        if now-seen>SEE then
            local way=flat(best-root.Position)
            dir=way.Magnitude>1 and way.Unit or Vector3.zero
            -- Against something: he steps aside, first to one side and then to the other.
            if not held or now-walked>.2 or flat(root.Position-held).Magnitude>1 or dir.Magnitude==0 then held,heldAt=root.Position,now end
            walked=now
            local stuck=now-heldAt
            if stuck>.7 then
                dir=dir:Cross(Vector3.yAxis)*(stuck%2.8<1.4 and 1 or -1)
                say("BUMPS INTO SOMETHING") continue
            end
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
