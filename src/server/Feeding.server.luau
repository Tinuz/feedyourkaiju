local Players = game:GetService("Players")
local Tween = game:GetService("TweenService")
local shared = game.ReplicatedStorage:WaitForChild("FeedYourKaijuShared")
local C = require(shared.FeedingConfig)
local food = require(shared.Biomass)
local Facility = require(script.Parent.Facility)
local plot = workspace:FindFirstChild("ResearchPlot") or Facility.build()
Facility.extendPen(plot)
Facility.intake(plot)
local Processor=require(script.Parent.Processor)
plot.Parent = workspace
if plot:FindFirstChild("Egg") then plot.Egg:Destroy() end
local remote = Instance.new("RemoteEvent")
remote.Name = "Interaction"
local events = {}
for stage,name in {[2]="Hatched",[3]="Matured",[4]="Evolved"} do
    local event = Instance.new("BindableEvent")
    event.Name,event.Parent = name,script
    events[stage] = event
end
local function set(key,value) plot:SetAttribute(key,value) end
local now = function() return workspace:GetServerTimeNow() end
local think = require(script.Parent.Behaviour)
local Field=require(script.Parent.Field)
local gather
local Profiles=require(script.Parent.Profile)
local Progress=require(shared.Progression)
local current,loading,shutdown
local carry
local function ready(s)
    local n=0
    for _,k in s.materials do if C.recipe(k,s.tier) then n+=1 end end
    set("ReadyPlants",n)
end
local function machine(s,tier)
    s.tier = tier
    ready(s)
    s.spec=C.machine(tier,s.speed,s.storage)
    set("Speed",s.speed)
    set("Storage",s.storage)
    s.generator = Facility.machine(plot,tier)
    if s.speed then
        s.generator.Press.Material=Enum.Material.Neon
        s.generator.Press.Color=Color3.fromHex("08FDFF")
    end
    if s.storage then
        for _,side in {-1,1} do
            local wall=plot.BiomassField.FieldTile:Clone()
            wall.Name="Bin extension"
            wall.Size=Vector3.new(.45,3.8,4.4)
            wall.Position=Vector3.new(-7+side*4,2,-1.48)
            wall.Color=Color3.fromHex("FFAE22")
            wall.Parent=s.generator
        end
    end
    plot.UpgradeStation.Screen.SurfaceGui.Display.Text = if tier==1 then "UPGRADE" else (s.speed and s.storage and "MAX" or "UPGRADE")
    set("Tier",tier)
end
local function credits(s,delta)
    if s.balance + delta < 0 then return false end
    s.balance += delta
    set("Credits",s.balance)
    return true
end
local function stage(s,nextStage)
    s.stage = nextStage
    set("Stage",nextStage)
    if events[nextStage] then events[nextStage]:Fire(s.player,plot,s.xp) end
end
local function start(player)
    if current or loading or shutdown then return end
    loading=true
    local s,err=Profiles.open(player)
    loading=false
    if not s then
        player:Kick(err=="locked" and "Profile still active. Retry shortly." or "Save unavailable. Your data was not reset.")
        return
    end
    current=s
    for k,v in {OwnerId=0,XP=s.xp,Materials=#s.materials,Mutated=0,NextFood=s.bag[#s.bag] or '',Stored=0,Carried=#s.bag,Busy=false,NextAt=0} do set(k,v) end
    credits(s,0)
    set("Mood","Idle")
    set("Goal",Vector3.zero)
    Field.apply(s,plot,s.field)
    stage(s,s.stage)
    machine(s,s.tier)
    Processor.restore(s,plot,s.data)
    Profiles.activate(s)
    if shutdown or not player.Parent then
        Profiles.close(s)
        plot.Intake.Buffer:ClearAllChildren()
        plot.Stock:ClearAllChildren()
        current=nil
        return
    end
    if player.Character then carry(s,player.Character) carry(s,player.Character,nil,true) end
    set("OwnerId",player.UserId)
    task.spawn(function()
        while current==s do
            think(s,plot,now())
            if not player:GetAttribute("Deployed") then Field.update(s,plot,now(),gather) end
            task.wait(C.Behaviour.Tick)
        end
    end)
    task.spawn(function()
        while current==s do
            Processor.tick(s,plot,remote)
            task.wait(.035)
        end
    end)
end
carry=function(s,character,from,raw)
    local root = character:FindFirstChild("HumanoidRootPart")
    if not root then return end
    local name=raw and "ResourceStack" or "CarryStack"
    local stack = character:FindFirstChild(name) or Instance.new("Folder")
    stack.Name=name
    local items=raw and s.materials or s.bag
    for i,kind in items do
        if stack:FindFirstChild(tostring(i)) then continue end
        local item = food(kind)
        item:ScaleTo(item:GetScale()*.61)
        local offset = CFrame.new((i%2==1 and -1 or 1)*1.68,-1.12+math.floor((i-1)/2)*1.01,.92)
        if raw then
            item:ScaleTo(.47)
            offset=CFrame.new(((i-1)%3-1)*.84,-1+math.floor((i-1)/3)*.95,1.35)
        end
        local initial=from and root.CFrame:ToObjectSpace(CFrame.new(from)) or offset
        item:PivotTo(root.CFrame*initial)
        local weld = Instance.new("Weld")
        weld.Part0,weld.Part1,weld.C0 = root,item.PrimaryPart,initial
        weld.Parent = item
        item.PrimaryPart.Anchored = false
        item.Name = tostring(i)
        item.Parent = stack
        if from then
            Tween:Create(weld,TweenInfo.new(.24,Enum.EasingStyle.Back,Enum.EasingDirection.Out),{C0=offset}):Play()
        end
    end
    stack.Parent = character
    ready(s)
    set("Materials",#s.materials)
    local mutated=0
    for _,kind in s.materials do if kind=="Mutated" then mutated+=1 end end
    set("Mutated",mutated)
    set("Carried",#s.bag)
end
gather=function(s,char,item)
    local kind=item.Name
    if C.Resources[kind] then
        if #s.materials>=C.ResourceLimit or not C.Recipes[kind] then return false end
        if not C.recipe(kind,s.tier) and #s.materials>=C.ResourceLimit-2 then return false end
        table.insert(s.materials,kind)
        carry(s,char,item:GetPivot().Position,true)
        item:Destroy()
        if not s.seen[kind] then
            remote:FireClient(s.player,"Resource",kind)
            s.seen[kind]=true
        end
        return true
    end
    if item.Parent~=plot.Stock or not C.Food[kind] or #s.bag>=C.CarryLimit then return false end
    table.insert(s.bag,kind)
    set("NextFood",kind)
    remote:FireClient(s.player,if s.seen[kind] then "Pickup" else "Discovery",kind)
    s.seen[kind]=true
    carry(s,char,item:GetPivot().Position)
    item:Destroy()
    return true
end
local function location(s)
    local char = s.player.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    local humanoid = char and char:FindFirstChildOfClass("Humanoid")
    if root and humanoid and humanoid.Health>0 then return C.nearest(plot,root.Position),char end
end
local function feed(s,count)
    s.busy = true
    set("Busy",true)
    for i=1,count do
        if current~=s then return end
        local pad,char = location(s)
        if pad~="Feed" then break end
        local stack = char:FindFirstChild("CarryStack")
        local item = stack and stack:FindFirstChild(tostring(#s.bag))
        if not item then break end
        local kind = table.remove(s.bag)
        s.bite=kind
        set("NextFood",s.bag[#s.bag] or "")
        local hand=char:FindFirstChild("RightHand") or char:FindFirstChild("Right Arm")
        remote:FireAllClients("Throw",kind,hand and hand.Position or item:GetPivot().Position,now())
        item:Destroy()
        set("Carried",#s.bag)
        task.wait(C.Bite)
        if current~=s then return end
        local value = C.Food[kind]
        s.bite=nil
        local before=Progress.stats(s.xp,s.stage)
        s.xp += value.XP
        set("XP",s.xp)
        credits(s,value.Credits)
        local nextStage = C.stage(s.xp)
        if nextStage~=s.stage then stage(s,nextStage) end
        local after=Progress.stats(s.xp,s.stage)
        if after.Level>before.Level then remote:FireClient(s.player,"Level",after.Level,before.Level) end
        if after.Category>before.Category then remote:FireClient(s.player,"Unlock") end
        s.dirty=true
        remote:FireAllClients("Reward",kind)
        if i<count then task.wait(C.FeedInterval-C.Bite) end
    end
    if current==s then
        s.happy=now()+C.Behaviour.Satisfaction
        s.busy = false
        set("Busy",false)
    end
end
remote.OnServerEvent:Connect(function(player,action,batch,upgrade,expected)
    local s = current
    if player:GetAttribute("Deployed") or not s or player~=s.player or s.closing or s.lost or s.busy or now()-s.last<.14 then return end
    s.last = now()
    local pad,char = location(s)
    if not pad or pad~=action or typeof(batch)~="boolean" then return end
    if s.stage==1 then
        if pad=="Feed" then stage(s,2) end
    elseif pad=="Supply" then
        local n=Processor.deposit(s,plot,batch)
        if n>0 then
            local stack=char:FindFirstChild("ResourceStack")
            if stack then stack:Destroy() end
            carry(s,char,nil,true)
            Processor.refresh(s,plot)
            remote:FireClient(player,"Supply",n)
        end
    elseif pad=="Collect" then
        local count = math.min(batch and C.CarryLimit or 1,#s.stock,C.CarryLimit-#s.bag)
        if count<=0 then return end
        for _=1,count do
            local item = table.remove(s.stock)
            gather(s,char,item)
        end
        set("Stored",#s.stock)
        Processor.refresh(s,plot)
    elseif pad=="Feed" and #s.bag>0 then
        feed(s,batch and #s.bag or 1)
    elseif pad=="Upgrade" then
        local offer=Progress.offer(upgrade,s.field,s.tier,s.speed,s.storage)
        if not offer or expected~=(upgrade=="Field" and s.field or s.tier) then return end
        for k,n in offer.Cost do
            if (player:GetAttribute("Cargo"..k) or 0)<n then return end
        end
        for k,n in offer.Cost do
            player:SetAttribute("Cargo"..k,player:GetAttribute("Cargo"..k)-n)
        end
        if upgrade=="Field" then Field.apply(s,plot,s.field+1)
        else
            if upgrade=="Speed" then s.speed=true
            elseif upgrade=="Storage" then s.storage=true
            else s.tier+=1 end
            machine(s,s.tier)
            Processor.refresh(s,plot)
        end
        s.dirty=true
        remote:FireClient(player,"Upgrade",upgrade)
    end
end)
local function join(player)
    player.CharacterAdded:Connect(function(char)
        if char:WaitForChild("HumanoidRootPart",10) and current and current.player==player then carry(current,char) carry(current,char,nil,true) end
    end)
    start(player)
end
Players.PlayerRemoving:Connect(function(player)
    if not current or current.player~=player then return end
    Profiles.close(current)
    if current.job then current.job.model:Destroy() end
    plot.Intake.Buffer:ClearAllChildren()
    for _,crop in current.crops do crop:Destroy() end
    plot.Stock:ClearAllChildren()
    current = nil
    set("OwnerId",0)
    for _,other in Players:GetPlayers() do if other~=player then start(other) break end end
end)
game:BindToClose(function()
    shutdown=true
    while loading do task.wait(.1) end
    if current then Profiles.close(current) end
    while next(Profiles.active) do task.wait(.1) end
end)
Players.PlayerAdded:Connect(join)
for _,player in Players:GetPlayers() do join(player) end
remote.Parent = plot
