-- Developer test panel, server half. It only exists in Studio: a published server removes this script before the
-- remote is made, so there is nothing a player could call. What it makes is answered and forgotten. It has no
-- reference to a profile, a plot or a DataStore, and owner 0 makes every save refuse the result.
if not game:GetService("RunService"):IsStudio() then script:Destroy() return end
local folder = game.ReplicatedStorage.FeedYourKaijuShared.Kaiju
local Generator = require(folder.Generator)
local Profiles = require(folder.GenerationProfiles)
local Stats = require(folder.StatCalculator)
local Species = require(folder.SpeciesRegistry)
local F = require(folder.Parent.FeedingConfig)
local P = require(folder.Parent.Progression)
local Service = require(script.Parent.GenerationService)
local Bases = require(script.Parent.Bases)
local World = Generator.World
local MOST = 1000000

local remote = Instance.new("RemoteFunction")
remote.Name = "KaijuTestPanel"

local function number(value, low, high, default)
    if type(value) ~= "number" or value ~= value then return default end
    return math.clamp(value, low, high)
end
-- What may be forced, and whether the tables know the value at all. Known is enough: a combination that ordinary
-- generation could never make is shown, with the reasons.
local known = {
    species = function(v) return World.Species.ById[v] end, rarity = function(v) return World.Rarity.ById[v] end,
    category = function(v) return World.Category.List[v] end, element = function(v) return World.Traits.Elements[v] end,
    origin = function(v) return World.Traits.Origins[v] end, mutation = function(v) return World.Mutation.ById[v] end,
}
local actions = {}
function actions.Generate(ask)
    local seed = math.floor(number(ask.seed, 0, Generator.MaxSeed, Service.seed()))
    local luck = number(ask.luck, 1, 20, 1)
    local profile = Profiles.ById[ask.profile] and ask.profile or "Standard"
    local dna = Generator.roll(Service.pool(profile), seed, luck, 1)
    if not dna then return {error = "Nothing can come out of " .. profile} end
    local forced = {}
    for key, knows in known do
        local value = type(ask.force) == "table" and ask.force[key]
        if value and knows(value) and dna[key] ~= value then
            dna[key] = value
            table.insert(forced, key)
        end
    end
    table.sort(forced)
    local full = F.Forms[4].Goal
    local stats = P.stats(full, 4, Stats.traits(dna, full), dna.species)
    local size, species = Stats.size(dna), Species.ById[dna.species]
    local height = species.SizeProfile.Height * species.Stages[4].Max * size
    return {
        id = "TEST-" .. string.format("%x", seed), owner = 0, dna = dna, forced = forced, problems = Generator.check(dna),
        size = size, height = height, mass = Stats.mass(dna, height), appetite = Stats.appetite(dna),
        power = stats.Score, hp = stats.HP, class = Stats.class(dna, 4, stats.Score),
        archetype = species.Archetype,
    }
end
function actions.Simulate(ask)
    local count = math.floor(number(ask.count, 1000, MOST, 100000))
    local luck = number(ask.luck, 1, 20, 1)
    local profile = Profiles.ById[ask.profile] and ask.profile or "Standard"
    local pool = Service.pool(profile)
    local start = os.clock()
    local result = Generator.simulate(pool, count, Service.seed(), luck, 1, function() task.wait() end)
    return {count = count, seconds = os.clock() - start, invalid = result.Invalid, seen = result.Seen, odds = Generator.odds(pool, luck, 1), problems = pool.Problems}
end
-- Hands out one base model with its clips. Only a copy to look at: it belongs to nobody.
local shown
function actions.Base(ask)
    if type(ask.name) ~= "string" or not Bases.Manifest[ask.name] then return {error = "Unknown base model"} end
    local model = Bases.get(ask.name)
    if not model then return {error = "Not installed: run tools/kaiju-base/install_bases.luau"} end
    if shown then shown:Destroy() end
    shown = model:Clone()
    shown.Name = "KaijuTestBase"
    shown.Parent = game.ReplicatedStorage
    return {clips = Bases.raw(ask.name), parts = #shown:GetDescendants()}
end

local busy = false
remote.OnServerInvoke = function(_, action, ask)
    if busy or not actions[action] or type(ask) ~= "table" then return {error = "Busy"} end
    busy = true
    local ok, answer = pcall(actions[action], ask)
    busy = false
    return if ok then answer else {error = tostring(answer)}
end
remote.Parent = game.ReplicatedStorage
