-- What the owner reads on their own machines: numbers on the screens, and the recovered loot as crates in the
-- Loot Intake. Drawn on this client only, so nobody can read a balance from the neighbour's wall.
local shared = game.ReplicatedStorage:WaitForChild("FeedYourKaijuShared")
local C = require(shared:WaitForChild("FeedingConfig"))
local MyPlot = require(script.Parent.MyPlot)
local World = require(script.Parent.Island.World)
local L = require(shared:WaitForChild("Lineage"))
local Roster = require(script.Parent.Roster)
local v = Vector3.new
-- One bay per material.
local bays = {Scrap = v(49.6, .15, -33), Cell = v(55.4, .15, -33), Module = v(74.6, .15, -33), Core = v(80.4, .15, -33)}
local folder = Instance.new("Folder")
folder.Name = "LootCrates"
folder.Parent = workspace
local stacks = {}

local function write(plot, id, name, text)
    local modules = MyPlot.folder(plot, "Modules")
    local model = modules and modules:FindFirstChild(id)
    local screen = model and model:FindFirstChild(name)
    for _, gui in screen and screen:GetChildren() or {} do
        local display = gui:IsA("SurfaceGui") and gui:FindFirstChild("Display")
        if display and display.Text ~= text then display.Text = text end
    end
end

local function stack(origin, kind, count)
    if (stacks[kind] and stacks[kind].count or 0) == count then return end
    if stacks[kind] then stacks[kind].folder:Destroy() end
    local group = Instance.new("Folder")
    group.Name = kind
    for i = 1, count do
        local at = bays[kind] + v(0, (i - 1) % 2 * 2.5, math.floor((i - 1) / 2) * 3.4)
        local crate, offset = World.mesh(group, "Crate", v(.77, 1.08, 1.17))
        crate.CFrame = origin * CFrame.new(at) * offset
        crate.CanCollide = i <= 2
        crate.CastShadow = true
        local band = Instance.new("Part")
        band.Name = "Band"
        band.Anchored = true
        band.CanCollide, band.CanTouch, band.CanQuery, band.CastShadow = false, false, false, false
        band.Material = Enum.Material.SmoothPlastic
        band.Color = Color3.fromHex(C.Resources[kind].Color)
        band.Size = v(.8, 2.56, 3.06)
        band.CFrame = crate.CFrame
        band.Parent = crate
    end
    group.Parent = folder
    stacks[kind] = {count = count, folder = group}
end

-- Called a few times a second: a screen may have streamed in again with its printed text.
return function(plot)
    local get = MyPlot.value
    local origin = plot:GetAttribute("Origin")
    return function()
        local tier, field, speed, storage = get("Tier") or 1, get("FieldTier") or 1, get("Speed") == true, get("Storage") == true
        write(plot, "Processor", "InputScreen", ("INPUT %d/%d"):format(get("Input") or 0, C.machine(tier, speed, storage).Input))
        write(plot, "Processor", "ConsoleScreen", speed and storage and "ADD-ONS COMPLETE"
            or ("ADD-ONS\n%s\n%s"):format(speed and "TURBO OK" or ("TURBO %d RC"):format(C.SpeedCost.Credits), storage and "STORAGE OK" or ("STORAGE %d RC"):format(C.StorageCost.Credits)))
        write(plot, "Workshop", "UpgradeScreen", ("FIELD %s\nPROCESSOR %s"):format(("I"):rep(field), ("I"):rep(tier)))
        local seeds = C.seeds(field, tier)
        local seed = get("Seed")
        if not table.find(seeds, seed) then seed = seeds[1] end
        write(plot, "Field", "SeedScreen", #seeds > 1 and "GROWS\n" .. seed:upper() or "SEEDS\nPROCESSOR II")
        write(plot, "Hatchery", "TitanScreen", ("TITAN HATCHERY\n%d / %d TITANS"):format(L.entries(Roster.log()), L.Total))
        local built = (get("ModuleIntake") or 0) > 0
        local text = {}
        for _, kind in C.Cargo do
            local owned = get("Cargo" .. kind) or 0
            table.insert(text, C.Resources[kind].Short .. " " .. owned)
            stack(origin, kind, built and math.min(4, math.ceil(owned / 2)) or 0)
        end
        if built then write(plot, "Intake", "LootBoard", table.concat(text, "   ")) end
    end
end
