-- Makes the genetics of a new Kaiju. The only place in the game where a roll happens, and only on the server.
-- A result is stored whole and never made again: loading, hatching, growing and leaving all read the save.
local Http = game:GetService("HttpService")
local storage = game:GetService("ReplicatedStorage")
local shared = storage.FeedYourKaijuShared.Kaiju
local Generator = require(shared.Generator)
local Species = require(shared.SpeciesRegistry)
local Profiles = require(shared.GenerationProfiles)
local Service = {}
local rng = Random.new()

local function available(species) return #Species.missing(species, storage) == 0 end
for _, problem in Generator.audit() do warn("Kaiju configuration: " .. problem) end

-- What a profile can give, worked out once. Content without assets is left out and reported, never rolled.
local pools = {}
function Service.pool(id)
    local pool = pools[id]
    if not pool then
        pool = Generator.compile(assert(Profiles.ById[id], "unknown profile"), nil, available)
        for _, problem in pool.Problems do warn("Kaiju generation: " .. problem) end
        pools[id] = pool
    end
    return pool
end
function Service.seed() return rng:NextInteger(0, 2 ^ 21 - 1) * 2 ^ 32 + rng:NextInteger(0, 2 ^ 32 - 1) end

-- One new individual, or nil when this profile has nothing to give. seed: the one kept in the save, so an egg
-- that was lost with a crashed server comes back the same.
function Service.create(profile, owner, seed, luck, floor)
    local dna = Generator.roll(Service.pool(profile), seed or Service.seed(), luck, floor)
    if not dna then return end
    local problems = Generator.check(dna)
    if #problems > 0 then warn("Kaiju refused: " .. table.concat(problems, ", ")) return end
    return {id = Http:GenerateGUID(false), owner = owner, created = os.time(), dna = dna}
end
-- The first egg of a new player.
function Service.starter(owner) return Service.create("Starter", owner) end

return Service
