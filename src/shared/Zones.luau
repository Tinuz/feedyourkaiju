local D=require(script.Parent.DefenseConfig)
local R=require(script.Parent.RampageConfig)
local town={
    {"Grid",-29,36},{"Grid",33,-21},
    {"Lab",-51,16,1},{"Lab",58,-42,2},{"Spire",0,-36,2},
    {"Car",0,46},{"Shop",-15,54},{"Shop",-30,56},{"Car",19,49},{"Car",27,49},
    {"Lamp",9,39},{"Flats",56,59},{"Flats",76,59},{"Villa",74,36},
    {"Flats",-71,56},{"Flats",-52,56},{"Shop",-71,35},{"Tree",-47,35},
    {"Shop",20,21},{"Flats",41,19},{"Flats",63,14},{"Lamp",-10,12},
    {"Shop",-24,9},{"Tower",-75,9},{"Car",3,-7},{"Shop",-18,-13},
    {"Villa",-45,-21},{"Villa",-71,-21},{"Tree",-52,-41},{"Flats",-34,-49},
    {"Flats",-70,-65},{"Shop",-48,-68},{"Tower",74,-10},{"Tree",53,-13},
    {"Shop",22,-62},{"Flats",44,-70},{"Flats",69,-70},{"Lamp",6,-63},
}
local Z={
    Village={Name="Harborfields",Category=1,Description="Village • evade vehicles",Sites=R.Sites,
        Reserve={At=24,Group={"Heavy","Light"}},Levels=D.Levels,Loot=D.Loot,Extract=D.Extract,Delay=D.SpawnDelay},
    Town={Name="Breakwater",Category=2,Description="Town • destroy shield grids",Sites=town,
        Reserve={At=31,Group={"Relay","Heavy"}},Extract=3.8,Delay=3.1,
        Levels={
            {0,"Perimeter",1,1,{"Light"}},
            {14,"Relay patrol",1.1,3,{"Relay","Heavy"}},
            {56,"Armored cordon",1.25,4,{"Heavy","Light","Relay"}},
            {114,"Lockdown",1.5,4,{"Heavy","Relay","Light","Heavy"}},
            {195,"Last stand",2,5,{"Guardian","Relay","Heavy"}},
        },
        Loot={Grid={"Cell",1},Lab={"Module",1},Spire={"Module",1},Flats={"Scrap",.75},
            Shop={"Scrap",.5},Tower={"Cell",1},Relay={"Module",1},Guardian={"Core",1},
            Heavy={"Cell",1},Light={"Cell",.55},Car={"Scrap",1}}},
}
return Z
