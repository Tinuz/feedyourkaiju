local player = game.Players.LocalPlayer
local C = require(game.ReplicatedStorage:WaitForChild("FeedYourKaijuShared"):WaitForChild("FeedingConfig"))
local P=require(game.ReplicatedStorage.FeedYourKaijuShared.Progression)
local plot = workspace:WaitForChild("ResearchPlot")
local remote = plot:WaitForChild("Interaction")
local height = require(script.Parent.FeedingMotion)(plot,C)
require(script.Parent.FeedingCamera)(plot,height,C)
local function get(key) return plot:GetAttribute(key) end
local gui = Instance.new("ScreenGui")
gui.Name = "Research"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")
local ink,white,mint,gold = "122545","FFFFFF","45F8D1","FFCF43"
local function box(parent,name,x,y,w,h,bg,fg,size,button)
    local label = Instance.new(button and "TextButton" or "TextLabel")
    label.Name = name
    label.BackgroundColor3 = Color3.fromHex(bg)
    label.TextColor3 = Color3.fromHex(fg)
    label.Font = Enum.Font.GothamBold
    label.TextSize = size
    label.Text = ""
    label.Size = UDim2.fromOffset(w,h)
    label.Position = UDim2.fromOffset(x,y)
    label.Parent = parent
    Instance.new("UICorner",label).CornerRadius = UDim.new(0,10)
    return label
end
local function panel(name,x,y,width,h)
    local p = Instance.new("Frame")
    p.Name = name
    p.AnchorPoint = Vector2.new(x,y)
    p.Position = UDim2.new(x,(.5-x)*24,y,y==1 and -18 or 8)
    p.Size = UDim2.fromOffset(width,h)
    p.BackgroundTransparency = 1
    Instance.new("UIScale",p)
    p.Parent = gui
    return p
end
local left = panel("Growth",0,0,290,142)
local right = panel("Factory",1,0,300,130)
local dock = panel("Controls",.5,1,404,94)
local name = box(left,"Name",0,0,290,46,ink,mint,19)
local xp = box(left,"XP",0,41,290,35,ink,white,16)
local track = box(left,"Track",0,77,290,10,"456083",white,12)
local bar = box(track,"Progress",0,0,0,10,mint,ink,12)
local bag = box(left,"Bag",0,94,290,38,ink,gold,17)
local machine = box(right,"Machine",0,0,300,41,ink,gold,17)
local status = box(right,"Stock",0,37,300,34,ink,white,16)
local cost = box(right,"Benefits",0,76,300,49,ink,mint,15)
local hint = box(dock,"Hint",0,0,404,39,ink,white,17)
local one = box(dock,"Single",0,45,195,49,mint,ink,18,true)
local many = box(dock,"Batch",207,45,197,49,gold,ink,18,true)
local pad,notice,expiry = nil,"",0
local labels = {}
for key,color in {Supply="89FF54",Feed=mint,Collect=gold,Upgrade="80DAFF"} do
    labels[key] = box(gui,key,0,0,94,26,ink,color,14)
    labels[key].AnchorPoint = Vector2.new(.5,.5)
    Instance.new("UIScale",labels[key])
    labels[key].Text = string.upper(key)
end
game:GetService("RunService").RenderStepped:Connect(function()
    for key,label in labels do
        local point,visible = workspace.CurrentCamera:WorldToScreenPoint(plot.Pads[key].Position+Vector3.new(0,1.5,-1))
        label.Visible = visible and point.Z<40 and point.Y>128*left.UIScale.Scale
            and point.Y<gui.AbsoluteSize.Y-110*dock.UIScale.Scale and key~=pad and not get("Busy") and (key=="Feed" or get("Stage")~=1)
        label.UIScale.Scale = left.UIScale.Scale
        label.Position = UDim2.fromOffset(point.X,point.Y)
    end
end)
labels.Collect.Text="FOOD OUT"
labels.Supply.Text="INPUT"
local field=box(left,"Field",0,169,290,48,ink,"A1FA66",14)
local buyField=box(dock,"FieldUpgrade",0,-103,404,47,"ABF476",ink,16,true)
local function fieldUpgrade()
    if pad=="Upgrade" and buyField.Visible then remote:FireServer(pad,false,"Field",get("FieldTier")) end
end
buyField.Activated:Connect(fieldUpgrade)
local shop=box(dock,"Industrial",0,-51,404,46,gold,ink,16,true)
local nextFood=box(left,"Next",0,136,290,29,ink,mint,14)
local toast=box(right,"Milestones",0,129,300,58,ink,gold,15)
local queue={}
toast.Visible=false
local function announce(message)
    table.insert(queue,message)
    if toast.Visible then return end
    toast.Visible=true
    task.spawn(function()
        while #queue>0 do
            toast.Text=table.remove(queue,1)
            task.wait(2.4)
        end
        toast.Visible=false
    end)
end
local function identify(kind)
    local f=C.Food[kind]
    return ("%s  •  %gx  •  %d XP"):format(f.Name,f.XP/C.Food.Raw.XP,f.XP)
end
local function major()
    if pad=="Upgrade" and shop.Visible then remote:FireServer(pad,false,"Processor",get("Tier")) end
end
shop.Activated:Connect(major)
local function act(batch)
    if pad and (if batch then many.Visible else one.Visible) then remote:FireServer(pad,batch,batch and "Storage" or "Speed",get("Tier")) end
end
one.Activated:Connect(function() act(false) end)
many.Activated:Connect(function() act(true) end)
game:GetService("UserInputService").InputBegan:Connect(function(input,used)
    if used or player:GetAttribute("Deployed") then return end
    if input.KeyCode==Enum.KeyCode.Q then fieldUpgrade() elseif input.KeyCode==Enum.KeyCode.E then act(false)
    elseif input.KeyCode==Enum.KeyCode.F then act(true) elseif input.KeyCode==Enum.KeyCode.R then major() end
end)
local function flash(text)
    notice,expiry = text,time()+1.45
end
local playUpgrade=require(script.Parent.KaijuFX).soundBank(gui,{Up={77174423806230,.34,1.3}})
remote.OnClientEvent:Connect(function(event,kind)
    if event=="Level" then announce("LEVEL "..kind.."  •  Power increased")
    elseif event=="Unlock" then announce("CAT II  •  Breakwater unlocked!")
    elseif event=="Upgrade" then
        announce(kind.." upgraded!\nField "..get("FieldTier").."  •  Processor "..get("Tier"))
        playUpgrade("Up")
    elseif event=="Supply" then flash(kind.." resources loaded")
    elseif event=="Resource" then
        local f=C.Food[C.Recipes[kind]]
        announce(kind.."   •   Take to INPUT\nMakes "..f.Name.."  +"..f.XP.." XP")
    elseif event=="Discovery" then
        announce("NEW FOOD   •   Feed it to Voltide\n"..identify(kind))
    elseif event=="Pickup" then flash(identify(kind))
    elseif event=="Special" then flash("Overcharged Biomass!   3x nutrition")
    elseif event=="Reward" then
        local f = C.Food[kind]
        flash(f.Name.."   +"..f.XP.." XP   +"..f.Credits.." RC")
    end
end)
local previousStage=get("Stage")
plot:GetAttributeChangedSignal("Stage"):Connect(function()
    local stage=get("Stage")
    local previous=previousStage
    previousStage=stage
    if previous and stage==previous+1 and get("OwnerId")==player.UserId and stage>1 then announce(({"","HATCHED!\nGather plants on the green field →","ADULT!\nA stronger roar and a longer stride","EVOLVED!\nHeavy steps and a dominant stance"})[stage]) end
end)
local oldXP=get("XP") or 0
plot:GetAttributeChangedSignal("XP"):Connect(function()
    local x=get("XP")
    if get("OwnerId")~=player.UserId then oldXP=x return end
    if oldXP==0 and x>0 and x<=C.Food.ThermalMeal.XP then announce("FIRST BITE   •   Research credits!\nUpgrade field or machine on blue")
    elseif oldXP>0 and oldXP<C.GrowthMilestone and x>=C.GrowthMilestone then
        announce("GROWTH   •   "..C.GrowthMilestone.." XP\n"..("Now %.1f studs tall"):format(C.Forms[2].Height*select(2,C.growth(2,x))))
    end
    oldXP=x
end)
for _,key in {"Speed","Storage"} do
    plot:GetAttributeChangedSignal(key):Connect(function()
        if get(key) then announce(key.." upgraded!\n"..(key=="Storage" and "Extra storage walls installed" or "Turbo press online")) end
    end)
end
local markers={}
local function fieldTags(root)
    for obj,label in markers do
        if not obj.Parent then label:Destroy() markers[obj]=nil end
    end
    for _,obj in plot.BiomassField:GetChildren() do
        if not obj:IsA("Model") then continue end
        local label=markers[obj]
        if not label then
            label=box(gui,"Crop",0,0,124,25,ink,obj.Name=="Mutated" and "FF91FF" or "A1FA66",13)
            label.AnchorPoint=Vector2.new(.5,1)
            label.Text=obj.Name.."  →  Input"
            markers[obj]=label
        end
        label.Text=obj.Name..(C.recipe(obj.Name,get("Tier")) and " → Input" or " • Press T"..C.Resources[obj.Name].Quality)
        local pt,visible=workspace.CurrentCamera:WorldToScreenPoint(obj:GetPivot().Position+Vector3.yAxis*1.35)
        label.Visible=visible and root~=nil and (root.Position-obj:GetPivot().Position).Magnitude<17 and pt.Y>135
            and pt.Y<gui.AbsoluteSize.Y-104*dock.UIScale.Scale and not get("Busy")
        label.Position=UDim2.fromOffset(pt.X,pt.Y)
    end
end
local vault=box(right,"Vault",0,192,300,52,ink,gold,14)
local goal=box(left,"Goal",0,221,290,54,ink,mint,14)
local function owned(k) return player:GetAttribute("Cargo"..k) or 0 end
local function price(offer)
    local list={}
    for _,k in C.Cargo do
        local n=offer.Cost[k]
        if n then
            local miss=math.max(0,n-owned(k))
            table.insert(list,C.Resources[k].Short.." "..owned(k).."/"..n..(miss>0 and " (-"..miss..")" or " ✓"))
        end
    end
    return table.concat(list,"   ")
end
local function update()
    gui.Enabled=not player:GetAttribute("Deployed")
    if not gui.Enabled then return end
    local stage = get("Stage")
    if not stage or not get("Tier") or not get("FieldTier") then return end
    local scale = math.min(1,gui.AbsoluteSize.X/640,gui.AbsoluteSize.Y/410)
    for _,p in {left,right,dock} do p.UIScale.Scale=scale end
    dock.UIScale.Scale=math.max(scale,math.min(.83,gui.AbsoluteSize.X/415))
    local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
    pad = root and C.nearest(plot,root.Position)
    local xpNow,tier,n,stock,rc = get("XP"),get("Tier"),get("Carried"),get("Stored"),get("Credits")
    local speed,storage=get("Speed"),get("Storage")
    local spec,m = C.Forms[stage],C.machine(tier,speed,storage)
    
    fieldTags(root)
    nextFood.Visible=n>0
    nextFood.Text=C.Food[get("NextFood")] and "Next   "..identify(get("NextFood")) or ""
    local ft=get("FieldTier")
    local raw=get("Materials")
    local input=get("Input")
    local stats=P.stats(xpNow,stage)
    local parts={}
    for _,k in C.Cargo do table.insert(parts,C.Resources[k].Short.." "..owned(k)) end
    vault.Text="UPGRADE MATERIALS  •  Blue pad\n"..table.concat(parts,"   ")
    field.Text=("Field %d  •  %s  •  Pack %d/%d\n%s"):format(ft,C.Fields[ft].Name,raw,C.ResourceLimit,
        ft>tier and "Store advanced crops • upgrade press" or tier>ft and "Upgrade field for better crops" or "Plants → green INPUT")
    goal.Text=("Power %d  •  CAT %s\n%s"):format(stats.Score,stats.Category==2 and "II" or "I",
        stage<3 and "Deploy at "..C.Forms[3].From.." XP" or stats.Category==1 and "Town at "..P.TownPower.." power" or "Town open • hunt Research Modules")
    local hintOffer=P.offer(ft<tier and "Field" or "Processor",ft,tier,speed,storage)
    if stage>=3 and (ft<2 or tier<2) then
        local first=ft<2 and C.Fields[2] or C.Machines[2]
        goal.Text=("CAT %s • %d/%d • %s II\n%s"):format(stats.Category==2 and "II" or "I",stats.Score,P.TownPower,ft<2 and "Field" or "Press",price(first))
    elseif stats.Category==2 and hintOffer then
        goal.Text=("Power %d • CAT II • %s\n%s"):format(stats.Score,ft<tier and "Field III" or "Press III",price(hintOffer))
    elseif ft==3 and tier==3 then
        goal.Text=("CAT II • Power %d • %d HP\nNext level in %d XP"):format(stats.Score,stats.HP,stats.Next-xpNow)
    end
    buyField.Visible=false
    shop.Visible=false
    name.Text = ("Voltide   /   %s   ·   %.1f studs"):format(spec.Label,height())
    xp.Text=stage==1 and "Ready to hatch" or ("Lv %d  •  %d / %d XP%s"):format(stats.Level,xpNow,stats.Next,xpNow>=C.Forms[4].Goal and " • size cap" or "")
    bar.Size=UDim2.fromScale((xpNow-P.threshold(stats.Level))/(stats.Next-P.threshold(stats.Level)),1)
    bag.Text = ("%d RC     |     Food   %d / %d"):format(rc,n,C.CarryLimit)
    machine.Text = "T"..tier.."   /   "..m.Name
    local remaining = math.max(0,get("NextAt")-workspace:GetServerTimeNow())
    local processing=get("Processing")
    local state=get("Status") or "Ready"
    status.Text=("%s   •   In %d/%d   Out %d/%d"):format(state,input,m.Input,stock,m.Capacity)
    status.TextSize=14
    local maxed=tier==#C.Machines and speed and storage and ft==#C.Fields
    local recipes={}
    for i,r in C.Fields do
        table.insert(recipes,r.Name.." "..(i<=tier and C.Food[C.Recipes[r.Name]].XP.."xp" or "T"..i))
    end
    cost.Text=(C.Recipes[processing] and ("%s → %s   %.1fs"):format(processing,get("Result") or "",remaining)
        or ("%gs / portion   •   %s"):format(m.Interval,get("Mood"))).."\n"..table.concat(recipes," · ")
    cost.TextSize=12
    labels.Feed.Text = stage==1 and "HATCH" or "FEED"
    labels.Upgrade.Text = maxed and "MAX" or "UPGRADE"
    local tip,a,b
    if get("OwnerId")~=player.UserId then tip="Observing research plot"
    elseif stage==1 then
        tip="Walk onto the turquoise pad to hatch"
        if pad=="Feed" then a="Hatch egg" end
    elseif get("Busy") then tip="Feeding   •   Stay on the pad"
    elseif pad=="Upgrade" then
        tip=maxed and "Fully upgraded" or "Alloy / Cell / Core • Village     Chip • Town"
        a=not speed and ("Speed −"..C.SpeedBonus.."s\n"..price({Cost=C.SpeedCost})) or nil
        b=not storage and ("Storage +"..C.StorageBonus.."\n"..price({Cost=C.StorageCost})) or nil
        local f=C.Fields[ft+1]
        local t=C.Machines[tier+1]
        buyField.Visible=f~=nil
        if f then buyField.Text=("[Q] %s Field • %d crops / %ds • press T%d\n%s"):format(f.Name,f.Count,f.Respawn,ft+1,price(f)) end
        shop.Visible=t~=nil
        if t then
            local nextSpec=C.machine(tier+1,speed,storage)
            shop.Text=("[R] %s • %gs • In %d / Out %d\n%s"):format(t.Name,nextSpec.Interval,nextSpec.Input,nextSpec.Capacity,price(t))
        end
    elseif pad=="Supply" and raw>0 and get("ReadyPlants")==0 then tip="Advanced crops stored • upgrade press"
    elseif pad=="Supply" and raw>0 and input<m.Input then
        tip="Load plants   •   Machine makes food"
        a,b="Load 1","Load "..math.min(get("ReadyPlants") or raw,m.Input-input,C.ResourceLimit)
    elseif pad=="Collect" and stock>0 and n<C.CarryLimit then
        tip="Collect biomass and take it to Voltide"
        a,b="Collect 1","Take "..math.min(stock,C.CarryLimit-n)
    elseif pad=="Feed" and n>0 then tip="Voltide is hungry!" a,b="Feed 1","Feed "..n
    elseif n>0 then tip="Return to turquoise   •   F feeds the stack"
    elseif pad=="Feed" and raw>0 and n==0 then tip="Resources need processing   •   Go to INPUT"
    elseif stock>=m.Capacity then tip="Output full   •   Collect food at yellow"
    elseif raw>0 and input<m.Input then tip="Take plants to green INPUT   •   F loads all"
    elseif stock>0 then tip="Collect finished food on yellow"
    elseif input>=m.Input then tip="Input full   •   Check yellow output"
    elseif ft==1 and owned("Scrap")>=C.Fields[2].Cost.Scrap then tip="Blue upgrades   •   Field or machine?"
    else tip="Run over plants on the field to the right →" end
    if pad~="Upgrade" then one.BackgroundTransparency=0 many.BackgroundTransparency=0 end
    hint.Text = player:GetAttribute("SaveStatus")=="Retrying" and "Save delayed • retrying" or time()<expiry and notice or tip
    one.Visible,many.Visible = a~=nil,b~=nil
    if a then one.Text="[E]   "..a end
    if b then many.Text="[F]   "..b end
    one.Size=UDim2.fromOffset(b and 195 or 404,49)
end
while gui.Parent do update() task.wait(.075) end
