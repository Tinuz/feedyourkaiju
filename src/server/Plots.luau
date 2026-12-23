-- Four fixed slots around the lagoon. A slot is the island itself: its place in the world, its natural coast
-- and a small public object that every client can always read (ReplicatedStorage.FacilityPlots).
-- A place is one owner's stay on a slot. It is made new for every owner and closed for good when they leave,
-- so a late callback of the last owner can never touch the next one.
local shared = game.ReplicatedStorage.FeedYourKaijuShared
local Layout = require(shared.Layout)
local Facility = require(script.Parent.Facility)
local Plots = {slots = {}}
local serial = 0

local world = Instance.new("Folder")
world.Name = "Facilities"
world.Parent = workspace
local states = Instance.new("Folder")
states.Name = "FacilityPlots"

-- What everybody may see of an island, next to its modules. All other values only reach the owner.
local public = {Stage = true, XP = true, Look = true, Size = true, Species = true, Rarity = true, Guard = true, Mood = true, Goal = true, Busy = true, Nest = true}
local function isPublic(key) return public[key] == true or key:sub(1, 6) == "Module" end

for n = 1, Layout.Slots do
    local origin = Layout.slot(n)
    local state = Instance.new("Configuration")
    state.Name = "Plot_" .. n
    state:SetAttribute("Origin", origin)
    state:SetAttribute("Coast", Layout.Coasts[n])
    state:SetAttribute("OwnerId", 0)
    state:SetAttribute("Occupancy", 0)
    local remote = Instance.new("RemoteEvent")
    remote.Name = "Interaction"
    remote.Parent = state
    state.Parent = states
    local coast, wild = Facility.coast(origin, Layout.Coasts[n])
    coast.Name, wild.Name = "Coast_" .. n, "Wild_" .. n
    coast.Parent, wild.Parent = world, world
    Plots.slots[n] = {index = n, origin = origin, state = state, remote = remote, coast = coast, wild = wild}
end
states.Parent = game.ReplicatedStorage

-- Reserves a free slot. Runs without a pause, so two players who join together never get the same one.
function Plots.claim(player)
    for n, slot in Plots.slots do
        if slot.place then continue end
        serial += 1
        local state, remote, origin = slot.state, slot.remote, slot.origin
        local values = {}
        -- Attributes on a ScreenGui in PlayerGui replicate to this player only and survive a respawn.
        local own = Instance.new("ScreenGui")
        own.Name = "FacilityState"
        own.ResetOnSpawn = false
        own.Enabled = false
        local place = {slot = n, id = serial, player = player, closed = false, origin = origin, feed = origin * Layout.FeedFrame,
            coast = slot.coast, own = own, tiers = {}, modules = {}, sites = {}}
        function place.get(key) return values[key] end
        function place.set(key, value)
            if place.closed then return end
            values[key] = value
            local target = if isPublic(key) then state else own
            target:SetAttribute(key, value)
        end
        -- tell reaches the owner only, show is what the whole archipelago may see.
        function place.tell(...) if not place.closed then remote:FireClient(player, ...) end end
        function place.show(...) if not place.closed then remote:FireAllClients(...) end end
        -- Plot-local position to world and back.
        function place.world(point) return origin:PointToWorldSpace(point) end
        function place.point(position) return origin:PointToObjectSpace(position) end
        slot.place = place
        player:SetAttribute("Slot", n)
        task.spawn(function()
            local gui = player:WaitForChild("PlayerGui", 30)
            if gui and not place.closed then own.Parent = gui end
        end)
        return place
    end
end

-- The profile is loaded: the wild growth makes room for this owner's base.
function Plots.open(place)
    local model = Instance.new("Model")
    model.Name = "Plot_" .. place.slot
    for _, name in {"Modules", "Crops", "Buffer", "Stock", "Line"} do
        local folder = Instance.new("Folder")
        folder.Name = name
        folder.Parent = model
        place[name:lower() .. "Folder"] = folder
    end
    model.Parent = world
    place.model = model
    Plots.slots[place.slot].wild.Parent = nil
end

-- From here on clients show this owner's Kaiju. Called once everything they need to know is set.
function Plots.announce(place)
    local state = Plots.slots[place.slot].state
    state:SetAttribute("Occupancy", place.id)
    state:SetAttribute("OwnerId", place.player.UserId)
end

-- Safe to call twice, or for a reservation that never opened. Only ever touches its own stay.
function Plots.release(place)
    if not place or place.closed then return end
    place.closed = true
    local slot = Plots.slots[place.slot]
    assert(slot.place == place)
    slot.state:SetAttribute("OwnerId", 0)
    for key in slot.state:GetAttributes() do
        if isPublic(key) then slot.state:SetAttribute(key, nil) end
    end
    if place.model then place.model:Destroy() end
    place.own:Destroy()
    slot.wild.Parent = world
    slot.place = nil
end

function Plots.of(player)
    for _, slot in Plots.slots do
        if slot.place and slot.place.player == player then return slot.place end
    end
end

return Plots
