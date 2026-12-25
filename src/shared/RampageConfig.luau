local C={
    -- Where the middle of the attacked world lies. Only the client uses it, and sets it when a round begins: every place
    -- in a round is counted from there.
    Origin=Vector3.zero,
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
    -- What a building can take follows from its size, see C.strength. A landmark is built to last.
    Strength={Grid=2.7,Hall=1.8,Tower=1.8,Mill=1.5,Terminal=1.5,Pavilion=1.5},
    Attacks={
        {Name="Claw Rift",Move=1,Damage=25,Range=14,Width=5,Wind=.18,Duration=.48,Cool=.49,Slow=.65},
        {Name="Quake Slam",Move=3,Damage=60,Range=6,Width=21,Wind=.46,Duration=.97,Cool=2.3,Slow=.18},
        {Name="Storm Break",Move=4,Damage=100,Range=68,Width=3.3,Wind=.54,Duration=1.19,Cool=5,Slow=.25},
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

-- site: a target of AttackWorlds/Arena. A cottage of 10 x 9 x 6 takes 60.
function C.strength(site)
    local size=(site.w*site.d*site.height)^(1/3)
    return math.round(60*(size/8.1)^1.25*(C.Strength[site.class] or 1)/5)*5
end

function C.forward(angle)
    return Vector3.new(math.sin(angle),0,-math.cos(angle))
end
return C
