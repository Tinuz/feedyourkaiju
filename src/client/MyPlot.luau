-- The local player's own plot. Its public state (form, growth, mood, modules) is an object that everybody
-- can read; balances, stock and saves come over a private object that only this player receives.
-- State is always present; the model streams in and out.
local player = game.Players.LocalPlayer
local states = game.ReplicatedStorage:WaitForChild("FacilityPlots")
local MyPlot = {states = states}

local cached, own
-- Yields until the server has opened this player's facility.
function MyPlot.get()
    if cached then return cached end
    while not player:GetAttribute("Slot") do player:GetAttributeChangedSignal("Slot"):Wait() end
    local state = states:WaitForChild("Plot_" .. player:GetAttribute("Slot"))
    while state:GetAttribute("OwnerId") ~= player.UserId do state:GetAttributeChangedSignal("OwnerId"):Wait() end
    own = player:WaitForChild("PlayerGui"):WaitForChild("FacilityState")
    cached = state
    return state
end

-- One value of the own facility, private or public. Only valid after get().
function MyPlot.value(key)
    local value = own:GetAttribute(key)
    if value == nil then value = cached:GetAttribute(key) end
    return value
end

-- Streamed parts of a plot, or nil while they are not on this device.
function MyPlot.folder(state, name)
    local world = workspace:FindFirstChild("Facilities")
    local model = world and world:FindFirstChild(state.Name)
    return model and model:FindFirstChild(name)
end

return MyPlot
