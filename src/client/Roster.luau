-- Everybody this player can send into an attack: the Kaiju at home once it is an Adult, and the Titans. After an
-- attack each of them rests for a while.
-- Read from the player's own state with the same rules the server uses.
local Http = game:GetService("HttpService")
local shared = game.ReplicatedStorage:WaitForChild("FeedYourKaijuShared")
local L = require(shared:WaitForChild("Lineage"))
local P = require(shared:WaitForChild("Progression"))
local T = require(shared:WaitForChild("Threat"))
local kaiju = shared:WaitForChild("Kaiju")
local Rarity = require(kaiju:WaitForChild("RarityConfig"))
local Species = require(kaiju:WaitForChild("SpeciesRegistry"))
local get = require(script.Parent.MyPlot).value
local Roster = {}

local function reader(key, convert)
    local text, value = nil, {}
    return function()
        local now = get(key) or "[]"
        if now ~= text then
            text = now
            local ok, data = pcall(Http.JSONDecode, Http, now)
            value = ok and type(data) == "table" and (convert and convert(data) or data) or {}
        end
        return value
    end
end
-- The Titan Log: {cell = {n = how often raised, list = Titans to choose from, strongest first}}.
Roster.log = reader("Titans", L.known)
-- What the player knows about the Kaiju at home, see Kaiju/Discovery.
Roster.kaiju = reader("Kaiju")

local function traits(list)
    local t = {}
    for i, key in P.Traits do t[key] = tonumber(list[i]) or 1 end
    return t
end
local function stats(xp, stage, t, copies, species)
    return P.stats(xp, stage, P.boost(t, copies, get("ResearchMight") or 0, get("ResearchArmor") or 0), species)
end
function Roster.name(titan) return L.title(titan.look, titan.sp) .. " Titan" end
function Roster.stats(titan, copies) return stats(titan.xp, 4, traits(titan.t), copies, titan.sp) end
-- The Kaiju at home, as it would fight in this form.
function Roster.current(stage)
    local strain = L.read(get("Look") or "") or "Tide"
    local entry = Roster.log()[L.cell(strain, get("Rarity") or "Common")]
    local text = get("Traits") or ""
    return stats(get("XP") or 0, stage or get("Stage") or 1, if text == "" then P.Plain else traits(text:split("/")), entry and entry.n + 1 or 1, get("Species"))
end
function Roster.species() return (Species.ById[get("Species")] or Species.List[1]).Name end

-- The Kaiju at home first, then the Titans from strong to weak. Of Titans of one species that look the same only the strongest.
function Roster.list()
    local list = {}
    for cell, entry in Roster.log() do
        local seen = {}
        local _, rarity = L.place(cell)
        for _, titan in entry.list do
            local kind = titan.look .. "/" .. (titan.sp or "")
            if seen[kind] then continue end
            seen[kind] = true
            table.insert(list, {id = titan.id, look = titan.look, rarity = rarity, name = Roster.name(titan), copies = entry.n, stats = Roster.stats(titan, entry.n)})
        end
    end
    table.sort(list, function(a, b)
        if a.stats.Score ~= b.stats.Score then return a.stats.Score > b.stats.Score end
        return a.id < b.id
    end)
    local stage, look = get("Stage") or 1, get("Look") or "Tide/Wild"
    if stage >= 3 then
        table.insert(list, 1, {id = "Current", look = look, rarity = get("Rarity") or "Common", name = #list > 0 and "Your " .. L.title(look, get("Species")) or Roster.species(),
            copies = 1, stats = Roster.current()})
    end
    return list
end
function Roster.marks(entry) return Rarity.marks(entry.rarity) end
local rests = reader("Rests")
-- Seconds this fighter still has to sleep off its last attack; 0 when it can go.
function Roster.rest(id) return math.max(0, math.ceil((rests()[id] or 0) - workspace:GetServerTimeNow())) end
function Roster.clock(seconds) return ("%d:%02d"):format(seconds // 60, seconds % 60) end
-- The highest threat level of a zone that suits this power. Never above what has been opened.
function Roster.advice(zone, power)
    local open = get("Threat" .. zone) or 1
    for level = open, 2, -1 do
        if power >= T.power(zone, level) then return level end
    end
    return 1
end

return Roster
