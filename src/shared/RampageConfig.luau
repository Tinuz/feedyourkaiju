local C={
    -- Every client draws its own battlefield here, far outside the facility grid.
    Origin=Vector3.new(0,65,-3000), Start=Vector3.new(0,0,66), Limit=94,
    Acceleration=112, Brake=151, Turn=6.4, SendRate=.045,
    Fov=62, Zoom=2.42, Pitch=.76,
    -- Per species the forms that fight: Adult and Evolved. Height and Radius are measured on the model at scale 1.
    -- Damage and Power are the same for every species, so the power that opens a zone means the same for all.
    Forms={
        Voltide={
            {Name="Adult",Model="Adult",Height=21,Damage=1,Reach=1,Speed=26,Radius=4.8,Power=1},
            {Name="Evolved",Model="Riftbreaker",Height=36,Damage=1.65,Reach=1.38,Speed=29,Radius=7.1,Power=1.85},
        },
        -- Its legs stand wide on the ground, so Radius follows them and not the trunk: it never steps through a wall
        -- beside an opening that is too narrow (scale test S6). Trunk is what a car, a lamp or a fence stops: those pass
        -- between its legs. Without a Trunk everything stops the whole Radius.
        Mantyx={
            {Name="Adult",Model="Adult",Height=20,Damage=1,Reach=1,Speed=26,Radius=8.6,Trunk=5.2,Power=1},
            {Name="Evolved",Model="Evolved",Height=28.9,Damage=1.65,Reach=1.24,Speed=27.5,Radius=11,Trunk=7,Power=1.85},
        },
        -- The redesign. View: how tall the camera takes it to be, for a body that is much longer than it is high.
        Basalgor={
            {Name="Adult",Model="Adult",Height=18.5,Damage=1,Reach=1,Speed=26,Radius=8.2,Trunk=5.1,Power=1},
            {Name="Evolved",Model="Evolved",Height=31.5,Damage=1.65,Reach=1.38,Speed=29,Radius=10,Trunk=6.2,Power=1.85},
        },
        Scarabrax={
            {Name="Adult",Model="Adult",Height=18.6,View=18.7,Damage=1,Reach=1,Speed=26,Radius=9.2,Trunk=5.7,Power=1},
            {Name="Evolved",Model="Evolved",Height=32.5,Damage=1.65,Reach=1.38,Speed=29,Radius=9.5,Trunk=5.9,Power=1.85},
        },
        Lanthorn={
            {Name="Adult",Model="Adult",Height=14.4,View=23.4,Damage=1,Reach=1,Speed=26,Radius=9.2,Trunk=5.7,Power=1},
            {Name="Evolved",Model="Evolved",Height=27,Damage=1.65,Reach=1.38,Speed=29,Radius=10.6,Trunk=6.6,Power=1.85},
        },
        Razorok={
            {Name="Adult",Model="Adult",Height=22,Damage=1,Reach=1,Speed=26,Radius=6.6,Trunk=5.6,Power=1},
            {Name="Evolved",Model="Evolved",Height=35.4,Damage=1.65,Reach=1.38,Speed=29,Radius=8.8,Trunk=7.5,Power=1.85},
        },
        Krakshell={
            {Name="Adult",Model="Adult",Height=15.6,View=20.1,Damage=1,Reach=1,Speed=26,Radius=9.2,Trunk=5.7,Power=1},
            {Name="Evolved",Model="Evolved",Height=28,Damage=1.65,Reach=1.38,Speed=29,Radius=10.6,Trunk=6.6,Power=1.85},
        },
        Eldroot={
            {Name="Adult",Model="Adult",Height=20.6,Damage=1,Reach=1,Speed=26,Radius=8.3,Trunk=5.1,Power=1},
            {Name="Evolved",Model="Evolved",Height=35.6,Damage=1.65,Reach=1.38,Speed=29,Radius=10.6,Trunk=6.6,Power=1.85},
        },
        Oculon={
            {Name="Adult",Model="Adult",Height=21.4,Damage=1,Reach=1,Speed=26,Radius=9.1,Trunk=5.6,Power=1},
            {Name="Evolved",Model="Evolved",Height=34.4,Damage=1.65,Reach=1.38,Speed=29,Radius=10.6,Trunk=6.6,Power=1.85},
        },
        Cyberox={
            {Name="Adult",Model="Adult",Height=20.6,Damage=1,Reach=1,Speed=26,Radius=5.9,Trunk=5,Power=1},
            {Name="Evolved",Model="Evolved",Height=35,Damage=1.65,Reach=1.38,Speed=29,Radius=8.2,Trunk=7,Power=1.85},
        },
    },
    DebrisLimit=64, DebrisTime=1.55,
    Classes={
        Lab={330,17,14,18},Grid={235,10,10,13},Flats={185,14,13,16},Spire={430,16,16,27},
        Fence={10,10,1,2}, Lamp={10,1,1,5}, Tree={20,4,4,7}, Car={20,3,6,2},
        Cottage={60,10,9,6}, Shop={60,11,9,7}, Villa={120,13,11,11},
        Barn={180,16,13,10}, Mill={180,12,12,14}, Tower={300,10,10,20}, Hall={300,16,14,16},
    },
    Attacks={
        {Name="Claw Rift",Move=1,Damage=25,Range=14,Width=5,Wind=.18,Duration=.48,Cool=.49,Slow=.65},
        {Name="Quake Slam",Move=3,Damage=60,Range=6,Width=21,Wind=.46,Duration=.97,Cool=2.3,Slow=.18},
        {Name="Stormbreuk",Move=4,Damage=100,Range=68,Width=3.3,Wind=.54,Duration=1.19,Cool=5,Slow=.25},
    },
    Sites={
        {"Fence",0,53},{"Cottage",-11,47},{"Cottage",11,44},{"Car",3,34},
        {"Villa",-24,34},{"Tree",19,34},{"Shop",13,23},{"Shop",26,23},
        {"Lamp",-7,19},{"Cottage",-12,26},{"Barn",-47,42},{"Mill",-69,21},
        {"Tree",-39,23},{"Barn",-62,-8},{"Cottage",-42,-4},{"Villa",-26,-13},
        {"Hall",0,-13},{"Lamp",14,-9},{"Tower",46,2},{"Shop",31,-5},
        {"Villa",65,23},{"Cottage",53,26},{"Car",43,12},{"Tree",70,7},
        {"Cottage",64,-27},{"Barn",40,-40},{"Shop",20,-42},
        {"Villa",-6,-55},{"Tree",-29,-46},{"Cottage",-46,-53},
    },
}

-- species: without one it is Voltide, as in every save from before there were more.
function C.form(index,species) return (C.Forms[species] or C.Forms.Voltide)[index] end
function C.profile(index,scale,species)
    local f=table.clone(C.form(index,species))
    f.Scale=scale
    f.Height*=scale
    f.Radius*=scale
    f.View=(f.View or f.Height/scale)*scale
    f.Trunk=if f.Trunk then f.Trunk*scale else f.Radius
    f.Damage*=scale
    f.Power*=scale
    f.Reach*=scale
    f.Speed*=math.sqrt(scale)
    return f
end

function C.forward(angle)
    return Vector3.new(math.sin(angle),0,-math.cos(angle))
end
return C
