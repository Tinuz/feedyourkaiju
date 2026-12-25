-- First-time moments with the active play time at which they happened. Used to find
-- confusion, long walks and waiting. Nothing in the game reads these values.
local Analytics = game:GetService("AnalyticsService")
local studio = game:GetService("RunService"):IsStudio()
local Milestones = {}
-- Roblox counts every earlier step of a funnel as done once a later one arrives. A funnel therefore only
-- holds steps nobody can skip. Upgrades, victories and research come in any order and are only sent as a
-- Milestone event, and so are FirstFight, FirstElement, FirstConvert and FirstRest from the charging station.
-- After the first release: append only, the step number is part of the report.
Milestones.Funnels = {
    Onboarding = {
        "PlayerReady", "FirstEggInteraction", "FirstHatch", "FirstFeeding", "FirstResource", "FirstProcessorInput",
        "FirstFood", "FirstFight", "FirstAdult", "FirstEvolved", "FirstTitan", "SecondHatch",
    },
    Attack = {"FirstDeployment", "FirstLoot", "FirstCombatExpansion"},
}
local place = {}
for funnel, names in Milestones.Funnels do
    for i, name in names do place[name] = {funnel, i} end
end

local function played(s)
    return s.playtime + (os.clock() - s.joined)
end
Milestones.played = played

function Milestones.start(s, data)
    s.marks = table.clone(data.marks or {})
    s.playtime = data.playtime or 0
    s.joined = os.clock()
    -- Progress from before this instrumentation counts as done at an unknown time (0),
    -- so it never shows up as a fast first time.
    local function past(name, done)
        if done and s.marks[name] == nil then s.marks[name] = 0 end
    end
    -- Until the charging station the first growth came from a bite, and the names of the steps are older than it.
    local bitten = s.xp > 0
    past("PlayerReady", bitten or s.stage > 1)
    past("FirstEggInteraction", s.stage > 1)
    past("FirstHatch", s.stage > 1)
    -- The first charge is free. Whoever left right after it still has to pick a first plant.
    local before = bitten and s.marks.FirstFeeding == nil
    for _, name in {"FirstFeeding", "FirstResource", "FirstProcessorInput", "FirstFood"} do past(name, before) end
    past("FirstFacilityUpgrade", s.speed or s.storage or s.field > 1 or s.tier > 1)
    past("FirstFight", s.fought or s.stage >= 3)
    past("FirstAdult", s.stage >= 3)
    past("FirstEvolved", s.stage >= 4)
    local looted = false
    for key, value in data.cargo or {} do looted = looted or value > 0 or data["Seen" .. key] == true end
    past("FirstElement", s.gen > 1 or s.strain ~= nil and looted)
    past("FirstDeployment", looted)
    past("FirstLoot", looted)
    past("FirstCombatExpansion", s.field > 1 or s.tier > 1)
end

function Milestones.mark(s, name)
    if not s.marks or s.marks[name] ~= nil then return end
    local seconds = math.floor(played(s) * 10 + .5) / 10
    local previous = 0
    for _, at in s.marks do previous = math.max(previous, at) end
    s.marks[name] = seconds
    s.dirty = true
    if studio then print(("[Milestone] %-22s %7.1f s  (+%.1f s)"):format(name, seconds, seconds - previous)) end
    task.spawn(function()
        local ok, message = pcall(function()
            local at = place[name]
            if at and at[1] == "Onboarding" then Analytics:LogOnboardingFunnelStepEvent(s.player, at[2], name)
            elseif at then Analytics:LogFunnelStepEvent(s.player, at[1], "First", at[2], name) end
            Analytics:LogCustomEvent(s.player, "Milestone", seconds, {
                [Enum.AnalyticsCustomFieldKeys.CustomField01.Name] = name,
                [Enum.AnalyticsCustomFieldKeys.CustomField02.Name] = "Gap" .. math.min(600, math.ceil((seconds - previous) / 15) * 15),
            })
        end)
        if not ok and studio then warn("Analytics skipped", message) end
    end)
end

-- The long game: every Titan, research level and beaten threat level, with its number.
function Milestones.count(s, event, value, detail)
    task.spawn(pcall, function()
        Analytics:LogCustomEvent(s.player, event, value, {[Enum.AnalyticsCustomFieldKeys.CustomField01.Name] = detail})
    end)
end

-- Which modules players actually reach, separate from the first-time funnel.
function Milestones.module(s, id, tier)
    task.spawn(pcall, function()
        Analytics:LogCustomEvent(s.player, "FacilityModule", played(s), {
            [Enum.AnalyticsCustomFieldKeys.CustomField01.Name] = id,
            [Enum.AnalyticsCustomFieldKeys.CustomField02.Name] = "T" .. tier,
        })
    end)
end

return Milestones
