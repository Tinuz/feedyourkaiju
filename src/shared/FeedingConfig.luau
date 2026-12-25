-- The charging loop: plants go through the press and become energy, a pipe takes the energy to the station, and there
-- the Kaiju charges by itself. An element from a city makes a charge much stronger and decides what the Kaiju becomes.
-- Pacing: design/Core-Loop/Simulate.luau. Building costs dollars and alloy, charging costs energy and elements.
local adultXP, evolvedXP = 480, 1700
local Config = {
    -- Interval: seconds the press needs for one energy. Turbo: the same with the Turbo Press. Energy: growth of one charge.
    Machines = {
        {Name="Basic Press",Interval=2.8,Turbo=1.6,Input=12,Capacity=10,Energy=10},
        {Name="Strong Press",Interval=1.95,Turbo=1.35,Input=17,Capacity=15,Energy=14,Cost={Credits=250,Scrap=3}},
        {Name="Power Press",Interval=1.55,Turbo=1.15,Input=22,Capacity=20,Energy=20,Cost={Credits=900,Scrap=8}},
    },
    Cargo={"Scrap","Cell","Core","Module"},
    -- What a charge can carry, in the order of the station. Boost: how much stronger it is than plain energy.
    -- Own: the same for an Evolved Kaiju that gets its own element.
    Elements={"Cell","Core","Module"}, Boost=4, Own=6,
    Food={Raw={Name="Energy"}},
    -- Older saves hold cooked meals. What each of them is worth in energy.
    Meals={Raw=1,Enhanced=2,ThermalMeal=3,Charged=2},
    -- Scale relative to each imported rig. Heights exclude the invisible root.
    Forms = {
        {Model = "Egg", Label = "Egg", Height = 6.38, Min = 1, Max = 1},
        {Model = "Hatchling", Label = "Hatchling", Height = 7.79, Min = 0.8, Max = 1.65, From = 0, Goal = adultXP},
        {Model = "Adult", Label = "Adult", Height = 20.96, Min = 0.72, Max = 1.22, From = adultXP, Goal = evolvedXP},
        {Model = "Riftbreaker", Label = "Evolved", Height = 35.9, Min = 0.81, Max = 1.13, From = evolvedXP, Goal = 3200},
    },
    Resources={
        Scrap={Name="Alloy",Short="Alloy",Rarity="Common",Color="BFD9E9",Use="Builds your base"},
        Cell={Name="Volt",Short="Volt",Rarity="Uncommon",Color="3EC7FF",Use="Charges an electric Kaiju"},
        Core={Name="Lava",Short="Lava",Rarity="Uncommon",Color="FF7A2A",Use="Charges a volcanic Kaiju"},
        Module={Name="Slime",Short="Slime",Rarity="Uncommon",Color="DC91FF",Use="Charges a mutant Kaiju"},
        Organic={Name="Energy Plant",Short="Plant",Color="54DF47",Use="Becomes energy in the press"},
    },
    -- What a plant becomes. The other two plants only exist in older saves and count as this one.
    Recipes={Organic="Raw"}, OldPlants={Mutated=true,Thermal=true},
    Fields={
        {Name="Plant Field",Count=6,Respawn=13},
        {Name="Greenhouse",Count=8,Respawn=9,Cost={Credits=150,Scrap=2}},
        {Name="Power Garden",Count=10,Respawn=7,Cost={Credits=700,Scrap=6}},
    },
    -- Plants the player can carry.
    ResourceLimit=10,
    Field = {Radius=3.9},
    -- The one a player notices at once is the first: a new player waits for energy long before the hopper is full.
    SpeedCost={Credits=100}, StorageCost={Credits=200},
    StorageBonus=10,
    -- What the converter asks for and gives, per level of its research.
    Converter={{3,1},{2,1},{3,2}},
    -- Rest after an attack in seconds, by the number of Kaiju that can fight. Short with one, so nobody waits long;
    -- with more of them another one can go. Never for sale.
    Rest={60,90,150,210,270,300},
    -- The first fight of every young Kaiju: a training mech. XP: when it comes. Swing: seconds between two hits.
    -- Prize: dollars, only for the very first one. Later ones get the growth of a first charge.
    Duel={XP=100,Hits=9,Swing=.42,Prize=100},
    -- The very first charge of a new Kaiju, free: a tenth of the way to Adult, so it grows before the eyes of the player.
    FirstCharge = adultXP*.1,
    -- Energy that waits in the station for the very first element.
    Primer = 3,
    -- Seconds from the press to the rack, and what the Turbo Press leaves of them.
    BeltTime = .88, TurboBelt = .6,
    -- One charge: seconds between two of them, and how long the energy is on its way through the pipe.
    Charge = 1.1, Flow = .8,
    Radius = 7.5,
    NoticeRadius = 20,
    Behaviour = {
        Tick=.15, RoarCooldown=16, RestCooldown=11,
        RoarDuration=2, Cheer=1.6, Stay=3.4, RestExtra=1, CuriosityExtra=1, ApproachSpeed=1.65,
        [2]={Speed=5.8, Range=9, Tempo=8, Power=1.25, Pause={1,3}, Curiosity=.52, Roar=.07, Rest=.12, Wander=.67},
        [3]={Speed=4.4, Range=6, Tempo=5, Power=.88, Pause={2,4}, Curiosity=.32, Roar=.17, Rest=.16, Wander=.58},
        [4]={Speed=3, Range=3, Tempo=3.4, Power=.62, Pause={3,5}, Curiosity=.2, Roar=.26, Rest=.18, Wander=.48},
    },
}

function Config.element(kind) return table.find(Config.Elements,kind)~=nil end
-- Growth of one charge, before research. element: what it carries, own: the element this Kaiju already is.
function Config.charge(tier,element,own)
    return Config.Machines[tier].Energy*(if not element then 1 elseif own then Config.Own else Config.Boost)
end
-- Seconds of rest after an attack. fighters: how many Kaiju this player can send. quick: 1 or more, from research.
function Config.rest(fighters,quick)
    return math.floor(Config.Rest[math.clamp(fighters,1,#Config.Rest)]/(quick or 1)+.5)
end
-- One turn of the converter: which element it takes, how many, and how many it gives. have(kind) is the stock.
-- It takes the element there is most of, and about a quarter of it at once, so a large stock needs few turns.
function Config.convert(have,wanted,level)
    if not Config.element(wanted) then return end
    local take,give=table.unpack(Config.Converter[math.clamp((level or 0)+1,1,#Config.Converter)])
    local from,most=nil,take-1
    for _,k in Config.Elements do
        if k~=wanted and have(k)>most then from,most=k,have(k) end
    end
    if not from then return nil,take,give end
    local turns=math.max(1,math.floor(most/4/take))
    return from,take*turns,give*turns
end
-- What the station takes for the next charge. choice: an element, "Mix" or nothing. diet: growth per element so far.
-- A mix takes one of each in turn and only starts a round when all three are there, or else it would end as whatever the
-- player had most of. final: the Kaiju has evolved, and nothing it gets can change it any more.
function Config.next(choice,have,diet,final)
    if choice~="Mix" then return if choice and Config.element(choice) and have(choice)>0 then choice else nil end
    local best,most,all=nil,0,true
    for _,k in Config.Elements do
        local n=diet[k] or 0
        most=math.max(most,n)
        if have(k)<=0 then all=false elseif not best or n<(diet[best] or 0) then best=k end
    end
    return if best and (all or final or (diet[best] or 0)<most-1) then best else nil
end
function Config.money(n)
    local text=tostring(math.floor(n))
    while true do
        local new,k=text:gsub("^(-?%d+)(%d%d%d)","%1,%2")
        text=new
        if k==0 then return "$"..text end
    end
end
-- The price of something in words: dollars first, then the material.
function Config.price(cost)
    local list={}
    if cost.Credits then table.insert(list,Config.money(cost.Credits)) end
    for _,k in Config.Cargo do if cost[k] then table.insert(list,cost[k].." "..Config.Resources[k].Short) end end
    return table.concat(list,"  +  ")
end

-- Lateral centre of the Kaiju in the feeding frame: at every size straight in front of the pad. So the head of the
-- largest one stays between the two pylons, and the widest one still fits inside the wall of the habitat.
Config.CenterX = 5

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

-- The most growth this stage can hold. The next one starts when the player says so at the station.
function Config.limit(stage)
    if stage==1 then return 0 end
    return Config.Forms[stage].Goal-(stage<4 and 1 or 0)
end

-- forms: the growth stages of a species, when it has its own.
function Config.growth(stage, xp, forms)
    local form = (forms or Config.Forms)[stage]
    if stage == 1 then return 0, 1 end
    local progress = math.clamp((xp - form.From) / (form.Goal - form.From), 0, 1)
    return progress, form.Min + (form.Max - form.Min) * progress
end

return Config
