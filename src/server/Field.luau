local shared=game.ReplicatedStorage.FeedYourKaijuShared
local C=require(shared.FeedingConfig)
local F=C.Field
local resource=require(shared.Biomass)
local rng=Random.new()
local Field={}

function Field.apply(s,plot,tier)
    local spec=C.Fields[tier]
    s.field=tier
    plot:SetAttribute("FieldTier",tier)
    for _,tile in plot.BiomassField:GetChildren() do
        if tile:IsA("BasePart") then
            local light=tile.Position.X>22
            tile.Color=Color3.fromHex(if tier==3 then (light and "FFA13E" or "D45528") elseif tier==1 then (light and "69DB58" or "55C953") else (light and "9567ED" or "6F4DBF"))
        end
    end
    -- Refresh unharvested growth only. Inventory and the processor are independent.
    for _,item in s.crops do item:Destroy() end
    s.crops,s.respawn={},{}
    s.first=spec.Unlock
end

local function sample(spec)
    local total=0
    for _,w in spec.Weights do total+=w end
    local roll=rng:NextInteger(1,total)
    for kind,w in spec.Weights do
        roll-=w
        if roll<=0 then return kind end
    end
end

local function spawnResource(plot,s,slot,spec)
    local kind=s.first or (slot==1 and 'Organic' or slot==2 and s.field==3 and 'Mutated' or sample(spec))
    s.first=nil
    local item=resource(kind)
    local cols=math.ceil(spec.Count/2)
    local x=F.MinX+((slot-1)%cols+rng:NextNumber(.16,.84))*(F.MaxX-F.MinX)/cols
    local z=F.MinZ+(math.floor((slot-1)/cols)+rng:NextNumber(.15,.85))*(F.MaxZ-F.MinZ)/2
    item:PivotTo(CFrame.new(x,.68,z))
    item.Parent=plot.BiomassField
    return item
end

function Field.update(s,plot,t,collect)
    if s.stage==1 then return end
    local spec=C.Fields[s.field]
    local char=s.player.Character
    local root=char and char:FindFirstChild("HumanoidRootPart")
    local hum=char and char:FindFirstChildOfClass("Humanoid")
    for slot=1,spec.Count do
        local item=s.crops[slot]
        if not item and t>=(s.respawn[slot] or 0) then
            s.crops[slot]=spawnResource(plot,s,slot,spec)
        elseif item and not s.busy and root and hum and hum.Health>0 and
            (root.Position-item:GetPivot().Position).Magnitude<F.Radius and collect(s,char,item) then
            s.crops[slot]=nil
            s.respawn[slot]=t+spec.Respawn
        end
    end
end
return Field
