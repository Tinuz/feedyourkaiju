local shared = game.ReplicatedStorage.FeedYourKaijuShared
local C = require(shared.FeedingConfig)
local Layout = require(shared.Layout)
local build = require(shared.Biomass)
local tween = game:GetService("TweenService")
local clock = function() return workspace:GetServerTimeNow() end
local Processor = {}

-- Plants go in, energy comes out and waits on the rack at the mouth of the pipe.
local function buffer(s)
    s.place.set("Input", #s.input)
    for i, item in s.input do
        item:PivotTo(s.place.origin * CFrame.new(Layout.buffer(i)))
    end
end

function Processor.deposit(s, batch)
    local n = 0
    local capacity = math.min(s.spec.Input - #s.input, batch and C.ResourceLimit or 1)
    for _ = 1, math.min(capacity, #s.materials) do
        local item = build(table.remove(s.materials))
        item:ScaleTo(.5)
        n += 1
        table.insert(s.input, item)
        item.Parent = s.place.bufferFolder
    end
    buffer(s)
    return n
end

local function machine(s, name)
    local model = s.place.modules.Processor
    return model and model:FindFirstChild(name)
end

function Processor.refresh(s)
    buffer(s)
    local state = if s.job then "Processing" elseif #s.stock >= s.spec.Capacity then "Output full"
        elseif #s.input > 0 then "Ready" else "Awaiting resources"
    local set = s.place.set
    set("Status", state)
    set("NextAt", s.job and s.job.finish or 0)
    set("Processing", s.job and s.job.input or "")
    set("Result", s.job and s.job.output or "")
    local lamp = machine(s, "Lamp")
    if lamp then lamp.Color = Color3.fromHex(if s.job then "00E2CF" elseif state == "Output full" then "FF473B" else "FFBD40") end
end

-- A plant that arrives without the player: the Harvest Drone drops it in the hopper.
function Processor.receive(s, kind)
    if #s.input >= s.spec.Input or not C.Recipes[kind] then return false end
    local item = build(kind)
    item:ScaleTo(.5)
    table.insert(s.input, item)
    item.Parent = s.place.bufferFolder
    Processor.refresh(s)
    return true
end
-- The station takes one energy off the rack. False when there is none.
function Processor.draw(s)
    local item = table.remove(s.stock)
    if not item then return false end
    item:Destroy()
    s.place.set("Stored", #s.stock)
    Processor.refresh(s)
    return true
end
-- Energy from the Night Charger goes on the rack when there is room for it.
function Processor.serve(s)
    if #s.stock + (s.job and 1 or 0) >= s.spec.Capacity then return false end
    if s.job and s.job.landing then return false end
    local item = build("Raw")
    table.insert(s.stock, item)
    item:PivotTo(s.place.origin * CFrame.new(Layout.rack(#s.stock)))
    item.Parent = s.place.stockFolder
    s.place.set("Stored", #s.stock)
    Processor.refresh(s)
    return true
end

-- One worker and one reserved output slot per plot. An upgrade never restarts a job.
function Processor.tick(s)
    local job = s.job
    local t = clock()
    local place = s.place
    if not job then
        local input = s.input[1]
        if not input or #s.stock >= s.spec.Capacity then return end
        local kind = input.Name
        local result = C.Recipes[kind]
        local token = table.remove(s.input, 1)
        s.job = {input = kind, output = result, finish = t + s.spec.Interval, model = token}
        token.Parent = place.lineFolder
        -- Route the selected plant visibly from the hopper into the press.
        local prep = s.spec.Interval - s.spec.Belt
        local transfer = math.min(.65, prep * .6)
        tween:Create(token.PrimaryPart, TweenInfo.new(transfer, Enum.EasingStyle.Sine),
            {Position = place.world(Layout.PressIn)}):Play()
        local press = machine(s, "Press")
        if press then
            press.Position = place.world(Layout.PressRest)
            tween:Create(press, TweenInfo.new((prep - transfer) / 2, Enum.EasingStyle.Quad,
                Enum.EasingDirection.Out, 0, true, transfer / 2), {Position = place.world(Layout.PressDown)}):Play()
        end
        Processor.refresh(s)
    elseif not job.onBelt and t >= job.finish - s.spec.Belt then
        job.model:Destroy()
        local item = build(job.output)
        job.model, job.onBelt = item, true
        item:PivotTo(place.origin * CFrame.new(Layout.BeltStart))
        item.Parent = place.lineFolder
        tween:Create(item.PrimaryPart, TweenInfo.new(s.spec.Belt * .78, Enum.EasingStyle.Linear), {Position = place.world(Layout.BeltEnd)}):Play()
    elseif job.onBelt and not job.landing and t >= job.finish - s.spec.Belt * .22 then
        job.landing = true
        tween:Create(job.model.PrimaryPart, TweenInfo.new(s.spec.Belt * .22), {Position = place.world(Layout.rack(#s.stock + 1))}):Play()
    elseif job.landing and t >= job.finish then
        local item = job.model
        table.insert(s.stock, item)
        item:PivotTo(place.origin * CFrame.new(Layout.rack(#s.stock)))
        item.Parent = place.stockFolder
        s.job = nil
        place.set("Stored", #s.stock)
        if s.onFood then s.onFood() end
        Processor.refresh(s)
    end
end

function Processor.restore(s, data)
    for _, k in data.input do
        local item = build(k)
        item:ScaleTo(.5)
        item.Parent = s.place.bufferFolder
        table.insert(s.input, item)
    end
    for i, k in data.stock do
        local item = build(k)
        item:PivotTo(s.place.origin * CFrame.new(Layout.rack(i)))
        item.Parent = s.place.stockFolder
        table.insert(s.stock, item)
    end
    s.place.set("Stored", #s.stock)
    Processor.refresh(s)
end
return Processor
