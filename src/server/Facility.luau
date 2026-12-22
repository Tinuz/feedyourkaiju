local Facility = {}
local navy = Color3.fromHex("192E50")
local steel = Color3.fromHex("426589")
local ice = Color3.fromHex("E6F5FF")
local sky = Color3.fromHex("139BEE")
local teal = Color3.fromHex("00E2CF")
local yellow = Color3.fromHex("FFBE21")
local orange = Color3.fromHex("F76125")
local neon = Enum.Material.Neon

local function block(parent, name, size, pos, color, solid, material)
    local p = Instance.new("Part")
    p.Name = name
    p.Anchored = true
    p.Size = size
    p.Position = pos
    p.Color = color
    p.CanCollide = solid == true
    p.CanTouch = false
    p.Material = material or Enum.Material.SmoothPlastic
    p.Parent = parent
    return p
end

local function disc(parent, name, pos, radius, depth, color, material)
    local p = block(parent, name, Vector3.new(depth, radius*2, radius*2), pos, color, false, material)
    p.Shape = Enum.PartType.Cylinder
    p.Orientation = Vector3.new(0, 0, 90)
    return p
end

local function folder(parent, name)
    local f = Instance.new("Folder")
    f.Name = name
    f.Parent = parent
    return f
end

local function sign(part, text, color)
    local gui = Instance.new("SurfaceGui")
    gui.Face = Enum.NormalId.Back
    gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
    gui.PixelsPerStud = 32
    gui.Parent = part
    local label = Instance.new("TextLabel")
    label.Name = "Display"
    label.Size = UDim2.fromScale(0.94, 0.84)
    label.Position = UDim2.fromScale(0.03, 0.08)
    label.BackgroundTransparency = 1
    label.TextScaled = true
    label.Text = text
    label.Font = Enum.Font.GothamBlack
    label.TextColor3 = color
    label.Parent = gui
end

local v = Vector3.new
function Facility.extendPen(plot)
    if plot:GetAttribute("ExtendedPen") then return end
    -- Clearance for the 40-stud evolved form and its tail.
    local function lengthen(part)
        part.Size+=v(0,0,18)
        part.Position-=v(0,0,9)
    end
    for _,part in plot:GetChildren() do
        if part.Name=="Deck" or part.Name=="Pontoon" or part.Name=="Trim" or
            (part.Name=="Edge" and part.Size.Z>5) then
            lengthen(part)
        elseif part.Name=="Edge" and part.Position.Z<0 then
            part.Position-=v(0,0,18)
        end
    end
    for _,part in plot.Enclosure:GetChildren() do
        if part.Name=="Floor" or part.Name=="Lining" or part.Name=="Rail" and part.Size.Z>5 then
            lengthen(part)
        elseif part.Name=="Pier" or part.Name=="Cap" or part.Name=="Beacon" then
            part.Position+=v(0,0,part.Position.Z*18/44)
        elseif part.Position.Z < -30 then
            part.Position-=v(0,0,18)
        end
    end
    plot:SetAttribute("ExtendedPen",true)
end

function Facility.build()
    local plot = Instance.new("Model")
    plot.Name = "ResearchPlot"
    local pads = folder(plot, "Pads")
    folder(plot, "Stock")
    block(plot, "Water", v(1200,1,1200), v(0,-5,0), Color3.fromHex("29BFEF"), false)
    block(plot, "Pontoon", v(68,4,66), v(0,-2.6,-14), navy, true)
    block(plot, "Trim", v(68.3,0.42,66.3), v(0,-1.25,-14), teal)
    local deck = block(plot, "Deck", v(68,1,66), v(0,-0.5,-14), Color3.fromHex("82D964"), true, Enum.Material.Plastic)
    deck.TopSurface = Enum.SurfaceType.Studs
    local walkway = block(plot, "Walkway", v(48,0.24,17), v(-4,0,8), Color3.fromHex("CADDE9"), true, Enum.Material.Plastic)
    walkway.TopSurface = Enum.SurfaceType.Studs
    for _,x in {-33.5,33.5} do
        block(plot,"Edge",v(1,2,66),v(x,0,-14),ice,true)
    end
    for _,z in {-46.5,18.5} do
        block(plot,"Edge",v(66,2,1),v(0,0,z),ice,true)
    end

    local pen = folder(plot,"Enclosure")
    block(pen,"Floor",v(43,0.4,44),v(7.5,0,-23),steel,true)
    block(pen,"Lining",v(41,0.43,42),v(7.5,0,-23),Color3.fromHex("5981A2"))
    for _,x in {-14,29} do
        for z=-44,0,11 do
            block(pen,"Pier",v(1.7,5,1.7),v(x,2.4,z),ice,true)
            block(pen,"Cap",v(1.9,1,1.9),v(x,5,z),sky)
            block(pen,"Beacon",v(1.3,0.34,1.3),v(x,5.67,z),teal,false,neon)
        end
        for _,y in {1,3.8} do
            block(pen,"Rail",v(0.65,0.55,44),v(x,y,-22),navy,true)
        end
    end
    for _,x in {-8,23} do
        for _,y in {0.6,2.5} do
            block(pen,"Rail",v(12,0.55,0.6),v(x,y,-0.7),ice,true)
        end
    end
    local barrier = block(pen,"Safety glass",v(43,10,0.4),v(7.5,5,-0.85),sky,true)
    barrier.Transparency = 1
    for _,x in {-2,17} do
        block(pen,"Gate",v(1.5,3.2,1.8),v(x,1.6,-0.6),navy,true)
        block(pen,"Gate light",v(1.65,0.38,1.94),v(x,3.25,-0.6),teal,false,neon)
    end
    for _,x in {-9,24} do
        block(pen,"Tower",v(4,12,4),v(x,6,-42),navy,true)
        block(pen,"Shield",v(3,10,1),v(x,6,-39.9),ice)
        block(pen,"Reactor",v(1,7,0.2),v(x,6,-39.3),teal,false,neon)
        block(pen,"Crown",v(4.5,1.3,4.5),v(x,12,-42),sky)
    end
    block(pen,"Rear",v(32,3,1),v(7.5,1.5,-43),ice,true)
    sign(block(pen,"Research",v(29,3.2,1),v(7.5,10,-42),navy),"KAIJU   /   RESEARCH LAB",ice)
    disc(plot,"Incubator",v(5,0.34,-5.5),4.5,0.26,navy)
    disc(plot,"HatchRing",v(5,0.5,-5.5),4.05,0.12,teal,neon)
    disc(plot,"Nest",v(5,0.61,-5.5),3.7,0.2,steel)

    for name,p in {Feed=v(5,0.23,3),Collect=v(-7,0.23,4),Upgrade=v(-18,0.23,5)} do
        local color = if name=="Feed" then teal elseif name=="Collect" then yellow else sky
        disc(plot,"Outline",p,3.25,0.16,navy)
        disc(pads,name,p+v(0,0.09,0),3,0.14,color)
        disc(plot,"Inset",p+v(0,0.17,0),2.6,0.09,navy)
        for _,d in {-1,1} do
            local arrow = block(plot,"Arrow",v(1.8,0.06,0.52),p+v(d*0.68,0.24,0),color)
            arrow.Orientation=v(0,-d*32,0)
        end
    end

    local line = folder(plot,"Production")
    block(line,"Belt frame",v(6,1.1,10),v(-7,0.61,-8),navy,true)
    for i=0,11 do
        block(line,"Roller",v(5,0.25,0.71),v(-7,1.22,-12.5+i*0.8),steel)
    end
    for _,x in {-9.7,-4.3} do
        block(line,"Guide",v(0.37,0.51,10),v(x,1.4,-8),yellow)
    end
    block(line,"Bin",v(8,0.85,4.5),v(-7,0.5,-1.48),navy,true)
    for _,x in {-11,-3} do
        block(line,"Bin edge",v(0.32,1.2,4.5),v(x,0.7,-1.48),yellow,true)
    end
    block(line,"Lip",v(8.3,0.36,0.28),v(-7,1,0.68),yellow)
    local console=folder(plot,"UpgradeStation")
    block(console,"Kiosk",v(4.4,3.7,3),v(-18,1.85,-0.3),sky,true)
    block(console,"Trim",v(4.95,0.5,3.3),v(-18,3.7,-0.3),ice)
    sign(block(console,"Screen",v(4.1,2.3,0.35),v(-18,2.33,1.22),navy),"↑  TIER 2",teal)
    disc(console,"Button",v(-18,4.2,0),1.2,0.53,yellow)
    local field=folder(plot,"BiomassField")
    for i=0,3 do
        local tile=block(field,"FieldTile",v(10,.5,8),v(17+i%2*10,.06,5+math.floor(i/2)*8),
            Color3.fromHex((i==0 or i==3) and "69DB58" or "55C953"),true,Enum.Material.Plastic)
        tile.MaterialVariant="Studs"
    end
    Facility.extendPen(plot)
    return plot
end

function Facility.machine(plot,tier)
    local line=plot.Production
    local machine=Instance.new("Model")
    machine.Name="Generator"
    local upgraded=tier>=2
    local paint=if tier==3 then Color3.fromHex('FF5723') elseif upgraded then Color3.fromHex("853DF4") else orange
    local h=if upgraded then 10 else 7
    local w=if upgraded then 10 else 8
    block(machine,"Body",v(w,h,6),v(-7,h/2,-15),paint,true)
    block(machine,"Roof",v(w+0.6,0.7,6.6),v(-7,h,-15),ice)
    block(machine,"Outlet",v(5.2,4,0.54),v(-7,2.7,-11.86),navy)
    block(machine,"Press",v(4.6,0.64,1.9),v(-7,4.22,-11.43),yellow)
    block(machine,"Lamp",v(4.7,0.28,0.62),v(-7,4.7,-11.7),teal,false,neon)
    sign(block(machine,"Nameplate",v(w-0.8,1.64,0.45),v(-7,h-1.23,-11.86),navy),
        if tier==3 then "THERMAL III" elseif upgraded then "ADVANCED II" else "BIOMASS  I",ice)
    for _,side in {-1,1} do
        local x=-7+side*(w/2-0.52)
        block(machine,"Post",v(0.68,h-0.6,0.64),v(x,h/2,-11.9),ice)
        if upgraded then
            disc(machine,"Tank",v(x,10.8,-15),1.43,5.4,navy)
            disc(machine,"Core",v(x,11.86,-15),1.49,2.23,teal,neon)
            disc(machine,"Cap",v(x,13.55,-15),1.62,0.53,yellow)
        end
    end
    if upgraded then
        for i=0,2 do
            block(machine,"Vent",v(4,0.29,0.4),v(-7,5.63+i*.61,-11.79),navy)
        end
    end
    for _,p in machine:GetChildren() do
        if p.Name=="Body" or p.Name=="Roof" or p.Name=="Post" then
            p.MaterialVariant=plot.BiomassField.FieldTile.MaterialVariant
        end
    end
    if line:FindFirstChild("Generator") then line.Generator:Destroy() end
    machine.Parent=line
    return machine
end

function Facility.intake(plot)
    if plot:FindFirstChild("Intake") then return end
    local intake=folder(plot,"Intake")
    folder(intake,"Buffer")
    local green=Color3.fromHex("62EB49")
    local function brick(name,size,position,color)
        local b=plot.BiomassField.FieldTile:Clone()
        b.Name,b.Size,b.Position,b.Color=name,size,position,color
        b.Parent=intake
        return b
    end
    brick("Hopper",v(5.5,2,3.8),v(-10.8,1,11),navy)
    brick("Lip",v(5.8,.4,4),v(-10.8,2.1,11),green)
    sign(brick("Screen",v(5.3,1.45,.16),v(-10.8,1.14,12.95),navy),"INPUT",green)
    disc(plot.Pads,"Supply",v(-5,.26,11),2.6,.25,green)
    disc(intake,"Inset",v(-5,.41,11),2.2,.09,navy)
    for i=0,2 do
        brick("Load",v(.52,.12,1.9-i*.53),v(-5.65+i*.7,.5,11),green)
    end
end

return Facility
