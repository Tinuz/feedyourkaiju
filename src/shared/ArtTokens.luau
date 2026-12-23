-- Feed Your Kaiju! | Art direction v1.0
local Color = {
    Ink = Color3.fromRGB(12, 28, 48), -- #0C1C30
    Hull = Color3.fromRGB(32, 54, 76), -- #20364C
    Steel = Color3.fromRGB(82, 106, 128), -- #526A80
    Rim = Color3.fromRGB(152, 175, 194), -- #98AFC2
    Ceramic = Color3.fromRGB(244, 234, 212), -- #F4EAD4
    Paper = Color3.fromRGB(245, 250, 255), -- #F5FAFF
    Mist = Color3.fromRGB(194, 212, 225), -- #C2D4E1
    Shadow = Color3.fromRGB(17, 39, 57), -- #112739
    Charge = Color3.fromRGB(40, 228, 242), -- #28E4F2
    Ice = Color3.fromRGB(155, 248, 255), -- #9BF8FF
    Build = Color3.fromRGB(255, 183, 46), -- #FFB72E
    Feed = Color3.fromRGB(255, 132, 45), -- #FF842D
    Bio = Color3.fromRGB(165, 223, 69), -- #A5DF45
    Lab = Color3.fromRGB(185, 129, 255), -- #B981FF
    Danger = Color3.fromRGB(255, 83, 98), -- #FF5362
    Safe = Color3.fromRGB(91, 229, 175), -- #5BE5AF
    Ocean = Color3.fromRGB(16, 88, 150), -- #105896
    Lagoon = Color3.fromRGB(24, 187, 196), -- #18BBC4
    Foam = Color3.fromRGB(217, 250, 241), -- #D9FAF1
    Sand = Color3.fromRGB(244, 220, 164), -- #F4DCA4
    Basalt = Color3.fromRGB(55, 71, 96), -- #374760
    Shelf = Color3.fromRGB(113, 133, 155), -- #71859B
    Canopy = Color3.fromRGB(22, 100, 82), -- #166452
    Leaf = Color3.fromRGB(101, 172, 63), -- #65AC3F
    Sunleaf = Color3.fromRGB(194, 229, 81), -- #C2E551
    Bloom = Color3.fromRGB(211, 98, 207), -- #D362CF
    Sky = Color3.fromRGB(117, 197, 236), -- #75C5EC
    Haze = Color3.fromRGB(177, 217, 229), -- #B1D9E5
    ScaleDeep = Color3.fromRGB(13, 50, 75), -- #0D324B
    Scale = Color3.fromRGB(17, 104, 118), -- #116876
    ScaleLight = Color3.fromRGB(33, 143, 153), -- #218F99
    Belly = Color3.fromRGB(234, 201, 147), -- #EAC993
    Iris = Color3.fromRGB(255, 209, 75), -- #FFD14B
    Shell = Color3.fromRGB(26, 66, 107), -- #1A426B
    Barn = Color3.fromRGB(185, 76, 61), -- #B94C3D
    Wheat = Color3.fromRGB(232, 184, 83), -- #E8B853
    Clay = Color3.fromRGB(181, 123, 75), -- #B57B4B
    Sage = Color3.fromRGB(130, 170, 128), -- #82AA80
    Porch = Color3.fromRGB(241, 229, 204), -- #F1E5CC
    River = Color3.fromRGB(69, 136, 171), -- #4588AB
    Peach = Color3.fromRGB(243, 153, 116), -- #F39974
    Mint = Color3.fromRGB(116, 214, 188), -- #74D6BC
    Lilac = Color3.fromRGB(184, 154, 218), -- #B89ADA
    Brick = Color3.fromRGB(168, 78, 60), -- #A84E3C
    Bridge = Color3.fromRGB(215, 98, 61), -- #D7623D
    Rail = Color3.fromRGB(243, 192, 70), -- #F3C046
    Dusk = Color3.fromRGB(37, 38, 89), -- #252659
    Twilight = Color3.fromRGB(108, 97, 168), -- #6C61A8
    Window = Color3.fromRGB(255, 213, 140), -- #FFD58C
    Lava = Color3.fromRGB(183, 65, 40), -- #B74128
    LavaCore = Color3.fromRGB(255, 176, 77), -- #FFB04D
}

local Role = {
    Harvest = Color.Bio,
    Food = Color.Feed,
    Power = Color.Charge,
    Upgrade = Color.Build,
    Research = Color.Lab,
    Warning = Color.Danger,
    Extraction = Color.Safe,
    Text = Color.Paper,
    Panel = Color.Ink,
}

return { Color = Color, Role = Role }
