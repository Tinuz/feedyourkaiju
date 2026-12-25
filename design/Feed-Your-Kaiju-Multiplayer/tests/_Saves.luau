-- What four players have when a scene of _Scenes begins. multi.py writes it to a new test save before the round.
-- These are saves of version 3 on purpose, with food in the hands (bag): every run also shows that an old save still loads.
local function titans(list) local log = {} for look, n in list do log[look] = {n = n, xp = 3200} end return log end
local mixed = {
    {xp = 640, stage = 3, credits = 11, speed = true, storage = true, cargo = {Scrap = 1}, materials = {"Organic", "Organic"}, bag = {"Raw", "Raw"}},
    {xp = 640, stage = 3, credits = 22, speed = true, storage = true, cargo = {Scrap = 2}, stock = {"Raw", "Raw", "Raw"}},
    {xp = 470, stage = 2, credits = 33, storage = true, bag = {"Raw", "Raw", "Raw", "Raw"}, stock = {"Raw", "Raw", "Raw"}},
    {xp = 900, stage = 3, credits = 4440, speed = true, storage = true, cargo = {Scrap = 30, Cell = 20, Module = 6, Core = 2}, bag = {"Raw"}},
}
local function rich(d) d.speed, d.storage, d.field, d.tier, d.credits, d.cargo = true, true, 3, 3, 100, {Scrap = 5} return d end
local Saves = {
    mixed = mixed,
    reuse = {
        {xp = 640, stage = 3, credits = 11, storage = true, materials = {"Organic", "Organic", "Organic"}, cargo = {Scrap = 1}},
        {xp = 640, stage = 3, credits = 22, speed = true, storage = true, cargo = {Scrap = 2}},
        {xp = 470, stage = 2, credits = 33, storage = true, bag = {"Raw"}},
        {xp = 900, stage = 3, credits = 444, speed = true, storage = true, cargo = {Scrap = 30}},
    },
    storage = {
        {xp = 640, stage = 3, field = 2, tier = 2, credits = 11, speed = true, storage = true, cargo = {Scrap = 1}, materials = {"Organic", "Organic"}, bag = {"Raw", "Raw"}},
        {xp = 3200, stage = 4, field = 3, tier = 3, credits = 22, speed = true, storage = true, cargo = {Scrap = 2}, stock = {"Raw", "Raw", "Raw"}, gen = 4, gene = "Golden", strain = "Rift",
            log = {["Tide/Wild"] = {n = 2, xp = 3200}, ["Rift/Crystal"] = {n = 1, xp = 3200}}, guard = "Rift/Crystal", research = {Growth = 3, Night = 2}, threat = {Village = 5, Town = 3}, pity = 1, seed = "Mutated", pantry = 6},
        {xp = 900, stage = 3, credits = 33, storage = true, bag = {"Raw", "Raw"}},
        {xp = 900, stage = 3, credits = 444, speed = true, storage = true, cargo = {Scrap = 3}, bag = {"Raw"}},
    },
    views = {
        {xp = 0, stage = 1}, {xp = 60, stage = 2, credits = 5}, {xp = 470, stage = 2, credits = 33, storage = true, bag = {"Raw", "Raw", "Raw", "Raw"}},
        {xp = 3290, stage = 4, field = 3, tier = 3, credits = 50, speed = true, storage = true}, {xp = 640, stage = 3, credits = 11, speed = true, storage = true},
    },
    -- One island of every size: the gate and the yard open at Adult.
    paths = {
        {xp = 0, stage = 1}, {xp = 300, stage = 2, credits = 5, speed = true}, {xp = 900, stage = 3, field = 2, tier = 2, speed = true, storage = true},
        rich {xp = 3200, stage = 4, gen = 3, log = titans {["Tide/Wild"] = 2}, guard = "Tide/Wild"},
    },
    lineage = {
        rich {xp = 0, stage = 1, gen = 2, gene = "Crystal", log = titans {["Tide/Wild"] = 1}, guard = "Tide/Wild"},
        rich {xp = 900, stage = 3, gen = 5, gene = "Golden", diet = {Raw = 200, Enhanced = 200, ThermalMeal = 200}, log = titans {["Rift/Crystal"] = 1, ["Tide/Wild"] = 3}, guard = "Rift/Crystal"},
        rich {xp = 3200, stage = 4, gen = 2, gene = "Cosmic", strain = "Aurora", hunt = 3, log = titans {["Tide/Wild"] = 1}, guard = "Tide/Wild", research = {Growth = 2}},
        rich {xp = 2400, stage = 4, gen = 8, gene = "Glowing", strain = "Magma", log = titans {["Magma/Golden"] = 1, ["Tide/Wild"] = 6}, guard = "Magma/Golden"},
    },
}
return function(scene, name)
    local store = game:GetService("DataStoreService"):GetDataStore("FYK_QA_" .. name)
    for id, d in Saves[scene] or {} do
        d.version, d.species, d.SeenModule = 3, "Voltide", true
        d.field, d.tier, d.credits, d.cargo = d.field or 1, d.tier or 1, d.credits or 0, d.cargo or {}
        d.speed, d.storage = d.speed or false, d.storage or false
        for _, key in {"materials", "input", "stock", "bag"} do d[key] = d[key] or {} end
        store:SetAsync("User_-" .. id, d)
    end
    return "saves written"
end
