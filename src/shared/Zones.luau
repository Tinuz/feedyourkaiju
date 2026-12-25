-- The places a Kaiju can attack, in the order in which they open. What stands there is in AttackWorlds: its streets, its
-- people and the buildings of Fields, whose classes come back here in Loot.
-- Loot: what falls out of a class, the chance of it, and how many. "Element" is a card from the deck of that place: over a
-- whole deck every player gets the same, so nobody is unlucky for long. "Main" is always the element of the place.
-- Cash: dollars for every point of strength of a building. Vehicles have their own, see Zones.Bounty.
local D=require(script.Parent.DefenseConfig)
-- How tough its army is, is in Threat. Points: how much every ruin raises the alarm.
-- Reserve: a last group once At buildings are down. Delay: seconds between two arrivals. Extract: seconds of standing still.
local Z={
    Village={Name="Harborfields",Access=1,Description="Village • evade vehicles",Points=7,
        Reserve={At=13,Group={"Heavy","Light"}},Levels=D.Levels,Extract=D.Extract,Delay=D.SpawnDelay,
        Main="Core",Deck={"Core","Core","Core","Cell","Module"},Cash=.2,
        Loot={Barn={"Scrap",1},Mill={"Element",1,2},Silo={"Element",1},Greenhouse={"Element",1},House={"Scrap",.2},Villa={"Scrap",.25},Kiosk={"Scrap",.3},
            Hall={"Element",1,2},Light={"Element",.5},Heavy={"Element",1},Guardian={"Main",1,3}}},
    Town={Name="Willow Creek",Access=2,Description="Town • destroy shield grids",Points=4,
        Reserve={At=31,Group={"Relay","Heavy"}},Extract=3.8,Delay=3.1,
        Levels={
            {0,"Perimeter",1,1,{"Light"}},
            {14,"Relay patrol",1.1,3,{"Relay","Heavy"}},
            {56,"Armored cordon",1.25,4,{"Heavy","Light","Relay"}},
            {114,"Lockdown",1.5,4,{"Heavy","Relay","Light","Heavy"}},
            {195,"Last stand",2,5,{"Guardian","Relay","Heavy"}},
        },
        Main="Cell",Deck={"Cell","Cell","Cell","Core","Module"},Cash=.2,
        Loot={Grid={"Element",1,2},Hall={"Element",1,2},Tower={"Element",1},House={"Scrap",.3},Garage={"Scrap",1},Shop={"Scrap",.35},
            Relay={"Element",1},Guardian={"Main",1,3},Heavy={"Element",1},Light={"Element",.5}}},
    Palmshore={Name="Palmshore",Access=2,After="Town",Description="Seaside city • knock down the hotels",Points=4,
        Reserve={At=26,Group={"Heavy","Heavy"}},Extract=3.8,Delay=3,
        Levels={
            {0,"Beach patrol",1,2,{"Light","Light"}},
            {14,"Coast road closed",1.15,3,{"Heavy","Light"}},
            {58,"Boulevard barricade",1.3,4,{"Relay","Heavy","Light"}},
            {118,"Curfew",1.6,5,{"Heavy","Relay","Heavy","Light"}},
            {200,"Last stand",2.1,5,{"Guardian","Heavy","Relay"}},
        },
        Main="Module",Deck={"Module","Module","Module","Cell","Core"},Cash=.1,
        Loot={Grid={"Element",1,2},Hall={"Element",1,2},Pavilion={"Element",1},Tower={"Element",1},Hotel={"Scrap",.4},Shop={"Scrap",.3},Kiosk={"Scrap",.3},
            Relay={"Element",1},Guardian={"Main",1,3},Heavy={"Element",1},Light={"Element",.5}}},
    Ironhaven={Name="Ironhaven",Access=2,After="Palmshore",Description="Harbour city • containers full of alloy",Points=4,
        Reserve={At=28,Group={"Relay","Heavy"}},Extract=4,Delay=2.8,
        Levels={
            {0,"Harbour guard",1,2,{"Light","Light"}},
            {14,"Docks sealed",1.2,3,{"Heavy","Relay"}},
            {60,"Steel cordon",1.35,4,{"Heavy","Heavy","Light"}},
            {122,"Port lockdown",1.7,5,{"Relay","Heavy","Heavy","Light"}},
            {205,"Last stand",2.2,6,{"Guardian","Relay","Heavy","Heavy"}},
        },
        Main="Core",Deck={"Core","Core","Core","Cell","Module"},Cash=.1,
        Loot={Grid={"Element",1,2},Terminal={"Element",1,2},Warehouse={"Element",.7},Tank={"Element",1},Containers={"Scrap",.5},Block={"Scrap",.5},Office={"Scrap",.6},Kiosk={"Scrap",.3},
            Relay={"Element",1},Guardian={"Main",1,3},Heavy={"Element",1},Light={"Element",.5}}},
    NovaPrime={Name="Nova Prime",Access=2,After="Ironhaven",Description="Metropolis • bring down the skyline",Points=6,
        Reserve={At=20,Group={"Relay","Heavy"}},Extract=4,Delay=2.6,
        Levels={
            {0,"Drone watch",1,2,{"Light","Relay"}},
            {16,"District sealed",1.25,4,{"Heavy","Light","Relay"}},
            {64,"City shield",1.4,5,{"Heavy","Relay","Heavy","Light"}},
            {128,"Metropolis lockdown",1.8,5,{"Heavy","Relay","Heavy","Heavy"}},
            {210,"Last stand",2.4,6,{"Guardian","Relay","Relay","Heavy"}},
        },
        Deck={"Cell","Core","Module"},Cash=.05,
        Loot={Grid={"Element",1,2},Hall={"Element",1,2},Lift={"Element",1},Spire={"Scrap",1},
            Relay={"Element",1},Guardian={"Main",1,3},Heavy={"Element",1},Light={"Element",.6}}},
}
local Zones={Order={"Village","Town","Palmshore","Ironhaven","NovaPrime"},ById=Z}
-- Dollars for a wrecked vehicle. Soldiers and people never pay anything.
Zones.Bounty={Light=12,Heavy=30,Relay=30,Guardian=120}
-- Where a player finds most of an element, among the places they can go to.
function Zones.source(element,open)
    local first
    for _,key in Zones.Order do
        if Z[key].Main==element then
            if open(key) then return key end
            first=first or key
        end
    end
    return first
end
-- Is this zone open? strong: a Kaiju with Progression.TownPower. threat: gives the level that is open in a zone, and
-- level 2 means that its first Guardian was beaten.
function Zones.open(key,strong,threat)
    local zone=Z[key]
    if not zone or zone.Access>1 and not strong then return false end
    return not zone.After or (threat(zone.After) or 1)>1 and Zones.open(zone.After,strong,threat)
end
return Zones
