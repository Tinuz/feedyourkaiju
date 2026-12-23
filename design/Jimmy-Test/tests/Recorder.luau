-- TEMPORARY passive recorder for the Jimmy test. Reads only.
local Run,Input,Stats,Gui=game:GetService("RunService"),game:GetService("UserInputService"),game:GetService("Stats"),game:GetService("GuiService")
local player=game.Players.LocalPlayer
local box=Instance.new("Folder") box.Name="JimmyLog"
box:SetAttribute("Loaded",game:IsLoaded())
box.Parent=player
local lines,chunk={},nil
local t0=os.clock()
box:SetAttribute("Zero",t0) box:SetAttribute("Unix",DateTime.now().UnixTimestampMillis) box:SetAttribute("GameTime",time()) box:SetAttribute("Dist",workspace.DistributedGameTime)
local function put(text)
    local line=("%6.2f %s"):format(os.clock()-t0,text)
    if not chunk or #chunk.Value>60000 then chunk=Instance.new("StringValue") chunk.Name=("%03d"):format(#box:GetChildren()) chunk.Parent=box end
    chunk.Value..=line.."\n"
end
local last={}
local function track(key,value)
    value=tostring(value)
    if last[key]~=value then last[key]=value put(key.." = "..value) end
end
put("recorder start  loaded="..tostring(game:IsLoaded()).." time()="..("%.2f"):format(time()))
if not game:IsLoaded() then task.spawn(function() game.Loaded:Wait() put("game.Loaded") end) end
Input.InputBegan:Connect(function(i,g) put("INPUT "..i.UserInputType.Name.." "..(i.KeyCode~=Enum.KeyCode.Unknown and i.KeyCode.Name or "").." "..math.floor(i.Position.X)..","..math.floor(i.Position.Y).." ui="..tostring(g)) end)
local frames,worst=0,0
Run.PreRender:Connect(function(dt) frames+=1 worst=math.max(worst,dt) end)
local function shown(o)
    while o and o~=player.PlayerGui do
        if o:IsA("GuiObject") and not o.Visible then return false end
        if o:IsA("LayerCollector") then return o.Enabled end
        if o:IsA("CanvasGroup") and o.GroupTransparency>.9 then return false end
        o=o.Parent
    end
    return true
end
local function onscreen(p)
    local cam=workspace.CurrentCamera
    local s,ok=cam:WorldToViewportPoint(p)
    local size=cam.ViewportSize
    return ok and s.X>0 and s.Y>0 and s.X<size.X and s.Y<size.Y,s
end
local function plot()
    local f=game.ReplicatedStorage:FindFirstChild("FacilityPlots")
    return f and player:GetAttribute("Slot") and f:FindFirstChild("Plot_"..player:GetAttribute("Slot"))
end
local function get(k)
    local own=player:FindFirstChild("PlayerGui") and player.PlayerGui:FindFirstChild("FacilityState")
    local v=own and own:GetAttribute(k)
    if v==nil and plot() then v=plot():GetAttribute(k) end
    return v
end
local clock=0
local prev
while true do
    local char=player.Character
    local root=char and char:FindFirstChild("HumanoidRootPart")
    local hum=char and char:FindFirstChildOfClass("Humanoid")
    local cam=workspace.CurrentCamera
    track("BOT",player:GetAttribute("JimmySays") or "") track("Character",root~=nil) track("Camera",cam.CameraType.Name) track("Input",Input.PreferredInput.Name) track("TouchControls",Gui.TouchControlsEnabled)
    if hum then track("State",hum:GetState().Name) track("Health",math.floor(hum.Health)) end
    local pg=player:FindFirstChild("PlayerGui")
    if pg then
        track("Slot",player:GetAttribute("Slot"))
        for _,k in {"Stage","XP","Credits","Materials","ReadyPlants","Input","Processing","Stored","Carried","Busy"} do track("#"..k,get(k)) end
        local r=pg:FindFirstChild("Research")
        if r then
            track("HUD",r.Enabled)
            local d=r:FindFirstChild("Controls")
            if d and d:FindFirstChild("Hint") then
                track("Hint",d.Hint.Text.Text)
                local a=d:FindFirstChild("Actions")
                if a then
                    track("Button1",a.Visible and a.Primary.Visible and a.Primary.Main.Text or "-")
                    track("Button2",a.Visible and a.Secondary.Visible and a.Secondary.Main.Text or "-")
                end
            end
            local an=r:FindFirstChild("Announcement")
            if an then track("Toast",an.Visible and an.Title.Text.." | "..an.Text.Text or "-") end
        end
        local g=pg:FindFirstChild("GuideMarker")
        local at=workspace.Terrain:FindFirstChild("GuideTarget")
        local mark="none"
        local rim=pg:FindFirstChild("GuideEdge")
        if g and g.Enabled and at then mark=rim and rim.Enabled and "AT THE EDGE" or onscreen(at.WorldPosition) and "ON SCREEN" or "off screen" end
        if mark=="ON SCREEN" and r then
            local s=cam:WorldToViewportPoint(at.WorldPosition)
            local x,y=s.X/cam.ViewportSize.X*r.AbsoluteSize.X,s.Y/cam.ViewportSize.Y*338-(338-r.AbsoluteSize.Y)
            for _,c in {"Growth","Facility","Announcement"} do local f=r:FindFirstChild(c) for _,q in f and f.Visible and f:GetChildren() or {} do
                if q:IsA("GuiObject") and q.Visible and q.AbsoluteSize.X>20 and x>q.AbsolutePosition.X-6 and x<q.AbsolutePosition.X+q.AbsoluteSize.X+6 and y>q.AbsolutePosition.Y-6 and y<q.AbsolutePosition.Y+q.AbsoluteSize.Y+6 then mark="BEHIND "..c end end end
        end
        track("Marker",mark)
        local n=0
        local folder=workspace:FindFirstChild("Guide")
        for _,p in folder and folder:GetChildren() or {} do if p.Transparency<.95 and onscreen(p.Position) then n+=1 end end
        -- Why there are none: nothing to point at, the goal is so close that its marker is enough, or no route.
        local near=mark~="none" and root and ((at.WorldPosition-root.Position)*Vector3.new(1,0,1)).Magnitude<9.5
        track("Arrows",n>0 and "shown" or mark=="none" and "no goal" or near and "goal close" or "none")
        local list={}
        for _,s in pg:GetChildren() do if s:IsA("ScreenGui") and s.Enabled and #s:GetChildren()>0 then table.insert(list,s.Name) end end
        table.sort(list) track("Screens",table.concat(list,","))
        track("RevealUI",(function() local x={} for _,o in pg:GetChildren() do if o.Name:find("^Reveal") then table.insert(x,o.Name) end end return table.concat(x,",") end)())
    end
    if os.clock()-clock>=1 then
        local span=os.clock()-clock
        clock=os.clock()
        local words,seen=0,{}
        for _,o in pg and pg:GetDescendants() or {} do
            if o:IsA("TextLabel") or o:IsA("TextButton") then
                if o.Text~="" and o.TextTransparency<.9 and shown(o) then
                    local lc=o:FindFirstAncestorWhichIsA("LayerCollector")
                    local ok=lc and lc:IsA("ScreenGui")
                    if lc and lc:IsA("BillboardGui") and lc.Adornee then
                        local p=lc.Adornee:IsA("Attachment") and lc.Adornee.WorldPosition or lc.Adornee:IsA("BasePart") and lc.Adornee.Position
                        ok=p and onscreen(p) and (lc.MaxDistance==0 or lc.MaxDistance==math.huge or (p-cam.CFrame.Position).Magnitude<lc.MaxDistance)
                    end
                    if ok and lc:IsA("ScreenGui") and not o.TextScaled then
                        local size,up=o.TextSize,o
                        while up and up~=lc do local k=up:FindFirstChildOfClass("UIScale") if k then size*=k.Scale end up=up.Parent end
                        track("Smallest text",math.min(tonumber(last["Smallest text"]) or 99,math.floor(size*10+.5)/10))
                    end
                    if ok then
                        for _ in o.Text:gmatch("%S+") do words+=1 end
                        table.insert(seen,o.Text)
                    end
                end
            end
        end
        table.sort(seen)
        local key=table.concat(seen," / ")
        if last.words~=key then last.words=key put("TEXT("..words.." words) "..key) end
        local where="-"
        if root and plot() then
            local p=plot():GetAttribute("Origin"):PointToObjectSpace(root.Position)
            local moved=prev and (root.Position-prev).Magnitude or 0
            prev=root.Position
            where=("%.0f,%.0f,%.0f moved=%.0f move=%.1f"):format(p.X,p.Y,p.Z,moved,hum and hum.MoveDirection.Magnitude or 0)
        end
        put(("~ pos %s fps=%.0f worst=%.0fms draws=%d tris=%dk mem=%.0f"):format(where,frames/span,worst*1000,Stats.SceneDrawcallCount or 0,(Stats.SceneTriangleCount or 0)/1000,Stats:GetTotalMemoryUsageMb()))
        frames,worst=0,0
    end
    task.wait()
end
