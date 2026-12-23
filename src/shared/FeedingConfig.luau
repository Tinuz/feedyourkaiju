-- Session pacing after the first Studio run. See design/P-D01.2/TEST-REPORT.md.
local adultXP, evolvedXP = 480, 1700
local Config = {
    -- Interval: seconds per meal. Turbo: the same with the Turbo Press.
    Machines = {
        {Name="Basic Processor",Interval=2.8,Turbo=1.6,Input=12,Capacity=10},
        {Name="Advanced Processor",Interval=1.95,Turbo=1.35,Input=17,Capacity=15,Cost={Scrap=3,Cell=1}},
        {Name="Thermal Processor",Interval=1.55,Turbo=1.15,Input=22,Capacity=20,Cost={Cell=3,Module=1}},
    },
    Cargo={"Scrap","Cell","Module","Core"},
    Food={
        Raw={Name="Basic Nutrition",XP=10,Credits=5},
        Enhanced={Name="Enhanced Nutrition",XP=26,Credits=10},
        ThermalMeal={Name="Thermal Nutrition",XP=48,Credits=16,Color="FF7426"},
        Charged={Name="Legacy Nutrition",XP=30,Credits=15},
    },
    -- Scale relative to each imported rig. Heights exclude the invisible root.
    Forms = {
        {Model = "Egg", Label = "Egg", Height = 6.38, Min = 1, Max = 1},
        {Model = "Hatchling", Label = "Hatchling", Height = 7.79, Min = 0.8, Max = 1.65, From = 0, Goal = adultXP},
        {Model = "Adult", Label = "Adult", Height = 20.96, Min = 0.72, Max = 1.22, From = adultXP, Goal = evolvedXP},
        {Model = "Riftbreaker", Label = "Evolved", Height = 35.9, Min = 0.81, Max = 1.13, From = evolvedXP, Goal = 3200},
    },
    Resources={
        Scrap={Name="Alloy Scrap",Short="Alloy",Rarity="Common",Color="BFD9E9",Use="Field / Processor II"},
        Cell={Name="Energy Cell",Short="Cell",Rarity="Uncommon",Color="3EC7FF",Use="Processor II–III / Field III"},
        Module={Name="Research Module",Short="Chip",Rarity="Rare",Color="DC91FF",Use="Thermal Processor"},
        Core={Name="Mech Core",Short="Core",Rarity="Epic",Color="FFAD29",Use="Thermal Field"},
        Organic={Name="Organic Biomass",Quality=1,Color="54DF47"},
        Mutated={Name="Mutated Biomass",Quality=2,Color="C843FF"},
        Thermal={Name="Thermal Biomass",Quality=3,Color="FF7626"},
    },
    Recipes={Organic="Raw",Mutated="Enhanced",Thermal="ThermalMeal"},
    Fields={
        {Name="Organic",Count=6,Respawn=13,Weights={Organic=100}},
        {Name="Mutated",Count=8,Respawn=9,Weights={Organic=20,Mutated=80},Cost={Scrap=1},Unlock="Mutated"},
        {Name="Thermal",Count=10,Respawn=7,Weights={Organic=5,Mutated=20,Thermal=75},Cost={Scrap=5,Cell=2,Core=1},Unlock="Thermal"},
    },
    ResourceLimit=10,
    -- Plants the processor cannot cook yet, in hand and on the field together.
    WaitingPlants=2,
    Field = {Radius=3.9},
    CarryLimit = 10,
    -- Paid with Research Credits from feeding, so the first improvements come before combat. The one a player
    -- notices at once is the first: a new player waits for food long before the hopper is full.
    SpeedCost={Credits=100}, StorageCost={Credits=200},
    StorageBonus=10,
    -- The very first bite of a new player: a tenth of the way to Adult, so it grows before their eyes.
    FirstBite = adultXP*.1,
    GrowthMilestone = 100,
    -- Seconds from the press to the rack, and what the Turbo Press leaves of them.
    BeltTime = .88, TurboBelt = .6,
    Flight = 0.42,
    Bite = 0.56,
    FeedInterval = 0.74,
    Radius = 7.5,
    NoticeRadius = 20,
    Behaviour = {
        Tick=.15, Satisfaction=.82, RoarCooldown=16, RestCooldown=11,
        RoarDuration=2, Cheer=1.6, Nest=22, RestExtra=1, CuriosityExtra=1, ApproachSpeed=1.65,
        [2]={Speed=5.8, Range=9, Tempo=8, Power=1.25, Pause={1,3}, Curiosity=.52, Roar=.07, Rest=.12, Wander=.67},
        [3]={Speed=4.4, Range=6, Tempo=5, Power=.88, Pause={2,4}, Curiosity=.32, Roar=.17, Rest=.16, Wander=.58},
        [4]={Speed=3, Range=3, Tempo=3.4, Power=.62, Pause={3,5}, Curiosity=.2, Roar=.26, Rest=.18, Wander=.48},
    },
}

for k,r in Config.Resources do
    r.Category=Config.Recipes[k] and "Biological" or "Combat"
    r.Use=r.Use or "Processor"
end
function Config.recipe(k,tier)
    local r=Config.Resources[k]
    if r and r.Category=="Biological" and r.Quality<=tier then return Config.Recipes[k] end
end

-- Growth and credits of one meal. The Thermal Processor cooks every plant rich, so a player who raises a
-- Kaiju on another diet than Thermal is a little slower instead of five times.
Config.Rich={Raw={XP=36,Credits=13},Enhanced={XP=42,Credits=14}}
function Config.meal(kind,tier)
    return tier>=3 and Config.Rich[kind] or Config.Food[kind]
end
-- What the field can be told to grow: every plant this base can cook, and an even mix once there are three.
function Config.seeds(field,tier)
    local list={}
    for i=math.min(field,tier),1,-1 do table.insert(list,Config.Fields[i].Name) end
    if #list>=3 then table.insert(list,"Mix") end
    return list
end

-- Lateral centre of the Kaiju in the feeding frame. Bigger forms move away from the south
-- wall, so the 40-stud evolved form and its tail keep clear of the Hatchery.
function Config.centerX(height)
    return 5-math.max(0,(height-8)*.3)
end

function Config.belt(speed) return Config.BeltTime*(speed and Config.TurboBelt or 1) end
function Config.machine(tier,speed,storage)
    local spec=table.clone(Config.Machines[tier])
    if speed then spec.Interval=spec.Turbo end
    spec.Belt=Config.belt(speed)
    if storage then spec.Input+=Config.StorageBonus spec.Capacity+=Config.StorageBonus end
    return spec
end

function Config.stage(xp)
    if xp >= Config.Forms[4].From then return 4 end
    if xp >= Config.Forms[3].From then return 3 end
    return 2
end

-- forms: the growth stages of a species, when it has its own.
function Config.growth(stage, xp, forms)
    local form = (forms or Config.Forms)[stage]
    if stage == 1 then return 0, 1 end
    local progress = math.clamp((xp - form.From) / (form.Goal - form.From), 0, 1)
    return progress, form.Min + (form.Max - form.Min) * progress
end

return Config
