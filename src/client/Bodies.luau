-- The body of a species: its models, its growth stages and how it moves. Everything that draws a Kaiju asks
-- here, so a new species is a row in Kaiju/SpeciesRegistry, a folder of models and a motion module beside this one.
-- A motion module gives pose(stage, seconds, charge, reveal) for the joints of its rig, and smooth(x).
local storage = game:GetService("ReplicatedStorage")
local shared = storage:WaitForChild("FeedYourKaijuShared")
local C = require(shared:WaitForChild("FeedingConfig"))
local Species = require(shared:WaitForChild("Kaiju"):WaitForChild("SpeciesRegistry"))
local Bodies = {}
Bodies.Default = Species.List[1].Id

local cache = {}
function Bodies.of(id)
    local species = Species.ById[id] or Species.ById[Bodies.Default]
    local body = cache[species.Id]
    if not body then
        body = {Id = species.Id, Name = species.Name, Stages = species.Stages, Models = storage:WaitForChild(species.Models),
            Motion = require(script.Parent:WaitForChild(species.AnimationSet))}
        cache[species.Id] = body
    end
    return body
end
-- Height in studs at this growth. size: what its genetics make of it, 1 for a plain one.
function Bodies.height(body, stage, xp, size)
    local spec = body.Stages[stage]
    if stage == 1 then return spec.Height end
    return spec.Height * select(2, C.growth(stage, xp, body.Stages)) * (size or 1)
end

return Bodies
