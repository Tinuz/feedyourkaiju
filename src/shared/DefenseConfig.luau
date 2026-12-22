local C={
    Health={210,325}, Tick=.1, Extract=3.2, Pickup=5,
    Kinds={
        Relay={HP=126,Speed=14,Range=32,Wind=1.45,Radius=7,Damage=18,Rest=2.4,Size=2.6,Color="A367FF",Armor={1,.55,.95},Aura=32},
        Guardian={HP=460,Speed=11,Range=31,Wind=1.8,Radius=10,Damage=30,Rest=2.7,Size=4.5,Color="FFCF56",Armor={.8,.66,1.05},Punch={Range=14,Wind=.98,Radius=8,Damage=22}},
        Light={HP=42,Speed=17,Range=31,Wind=1.05,Radius=5,Damage=11,Rest=2.2,Size=2,Color="27C7CF",Armor={1,.58,.67}},
        Heavy={HP=116,Speed=9,Range=37,Wind=1.85,Radius=10,Damage=26,Rest=3.3,Size=3,Color="EF8143",Armor={.54,.6,1.22}},
    },
    BuildingPoints=4,KillPoints=9,TimeRate=.42,TimeCap=44,
    Levels={
        {0,"Detected",1,0,{}},
        {9,"Local Emergency",1.1,2,{"Light","Light"}},
        {45,"Heavy Response",1.25,3,{"Heavy","Light"}},
        {88,"Critical Threat",1.5,4,{"Heavy","Light","Light","Heavy"}},
        {160,"Kaiju Emergency",2,5,{"Guardian","Heavy","Light"}},
    },
    Loot={
        Barn={"Scrap",1},Mill={"Scrap",1},Cottage={"Scrap",.04},Shop={"Scrap",.06},
        Tower={"Cell",1},Hall={"Cell",1},Light={"Cell",.30},Heavy={"Cell",1},
        Guardian={"Core",1},
    },
    Bonus={Scrap=true},
    SpawnDelay=3.8, Strike={48,58,100}, Vulnerable=1.55,
}
function C.bonus(k,n,level,levels)
    return C.Bonus[k] and math.floor(n*((levels or C.Levels)[level][3]-1)+.5) or 0
end
return C
