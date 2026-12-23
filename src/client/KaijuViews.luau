-- One Kaiju on screen for every island with an owner. A view belongs to one stay: when the owner leaves it
-- is taken down completely, and the next owner gets a new one. Input, HUD and camera live elsewhere.
local shared = game.ReplicatedStorage:WaitForChild("FeedYourKaijuShared")
local C = require(shared:WaitForChild("FeedingConfig"))
local Motion = require(script.Parent.FeedingMotion)
local states = require(script.Parent.MyPlot).states
local Views = {}
local shown = {}

local function watch(state)
    if shown[state] then return end
    local entry = {id = 0}
    shown[state] = entry
    local function follow()
        local id = if (state:GetAttribute("OwnerId") or 0) ~= 0 then state:GetAttribute("Occupancy") else 0
        if id == entry.id then return end
        entry.id = id
        if entry.view then entry.view.destroy() end
        entry.view = if id ~= 0 then Motion(state, C) else nil
    end
    state:GetAttributeChangedSignal("OwnerId"):Connect(follow)
    state:GetAttributeChangedSignal("Occupancy"):Connect(follow)
    follow()
end

function Views.start()
    states.ChildAdded:Connect(watch)
    for _, state in states:GetChildren() do watch(state) end
end

-- Height of the Kaiju of one plot, and its position while it is drawn.
function Views.height(state)
    local entry = shown[state]
    if entry and entry.view then return entry.view.height() end
    return 0, nil
end

return Views
