-- What the owner may see of their Kaiju, and the moments in its life that other systems can listen for.
-- Camera, sound, effects and messages hang on these events; none of them can change what happened.
-- Event(player, kaijuId, info): info holds only what the player may see by then.
local shared = game.ReplicatedStorage.FeedYourKaijuShared
local Http = game:GetService("HttpService")
local Discovery = require(shared.Kaiju.Discovery)
local Stats = require(shared.Kaiju.StatCalculator)
local P = require(shared.Progression)
local Service = {}

local events = {}
for _, name in Discovery.Events do
    local event = Instance.new("BindableEvent")
    event.Name, event.Parent = name, script
    events[name] = event
end
Service.Events = events

-- The threat class it has reached by itself: without research, copies or luck.
function Service.class(s)
    return Stats.class(s.kaiju.dna, s.stage, P.stats(s.xp, s.stage, Stats.traits(s.kaiju.dna, s.xp), s.kaiju.dna.species).Score)
end
local function fire(s, name, info)
    events[name]:Fire(s.player, s.kaiju.id, info)
    s.place.tell("Kaiju", name, info)
end
function Service.publish(s)
    s.class = Service.class(s)
    local view = Discovery.view(s.kaiju.dna, s.stage, s.class)
    view.Id = s.kaiju.id
    s.place.set("Kaiju", Http:JSONEncode(view))
    -- Neighbours see how rare a Kaiju is: its shell and its body show it anyway.
    s.place.set("Rarity", if Discovery.known("Rarity", s.stage) then s.kaiju.dna.rarity else "")
end

local milestone = {"EggAcquired", "EggHatched", "Matured", "Evolved"}
local reveals = {Species = "SpeciesDiscovered", Rarity = "RarityRevealed", Mutation = "MutationRevealed"}
-- Call when this Kaiju enters a growth stage. Order: the moment itself, then what it reveals.
function Service.entered(s)
    Service.publish(s)
    local dna, view = s.kaiju.dna, Discovery.view(s.kaiju.dna, s.stage, s.class)
    fire(s, milestone[s.stage], view)
    for _, trait in {"Species", "Rarity", "Mutation"} do
        if Discovery.At[trait] == s.stage and not (trait == "Mutation" and dna.mutation == "None") then
            fire(s, reveals[trait], {[trait] = view[trait]})
        end
    end
end
-- Call after it has grown. Only ever goes up for one Kaiju.
function Service.grown(s)
    local before = s.class or 1
    if Service.class(s) <= before then return end
    Service.publish(s)
    fire(s, "CategoryIncreased", {Class = s.class, Before = before})
end

return Service
