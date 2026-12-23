-- One raw material, recovered part or portion as a small model.
local C=require(script.Parent.FeedingConfig)
-- Plants and food are faceted meshes from ReplicatedStorage.FacilityArt. Without that folder the
-- plain parts below take over, so the game also runs in a place without the art.
local meshes = {
    Organic = "PlantOrganic", Mutated = "PlantMutated", Thermal = "PlantThermal",
    Raw = "MealBasic", Enhanced = "MealEnhanced", ThermalMeal = "MealThermal",
}
return function(kind)
    local charged = kind == "Charged"
    local model = Instance.new("Model")
    model.Name = kind
    local function piece(size,offset,color,glow)
        local part = Instance.new("Part")
        part.Size = size
        part.CFrame = offset
        part.Material = if glow then Enum.Material.Neon else Enum.Material.SmoothPlastic
        part.Color = Color3.fromHex(color)
        part.CanCollide,part.CanTouch,part.CanQuery,part.Massless = false,false,false,true
        part.Parent = model
        if not model.PrimaryPart then
            model.PrimaryPart = part
            part.Anchored = true
        else
            local weld = Instance.new("WeldConstraint")
            weld.Part0, weld.Part1 = model.PrimaryPart,part
            weld.Parent = part
        end
    end
    local v = Vector3.new
    local art = game.ReplicatedStorage:FindFirstChild("FacilityArt")
    local mesh = art and meshes[kind] and art:FindFirstChild(meshes[kind])
    if mesh then
        local part = mesh:Clone()
        part.CFrame = CFrame.identity
        part.Anchored, part.Massless = true, true
        part.CanCollide,part.CanTouch,part.CanQuery = false,false,false
        part.Parent = model
        model.PrimaryPart = part
        return model
    end
    local resource=C.Resources[kind]
    if resource then
        if kind=="Cell" then
            piece(v(.84,1.34,.84),CFrame.identity,resource.Color,true)
            for _,y in {-1,1} do piece(v(1.05,.32,1.05),CFrame.new(0,.68*y,0),"234874") end
            piece(v(.3,1.2,1.06),CFrame.identity,"FFFFFF")
            return model
        elseif kind=="Core" then
            piece(v(1.15,1.15,1.15),CFrame.Angles(0,.75,.75),"FF920E",true)
            for i=0,3 do
                piece(v(.36,1.4,1.4),CFrame.Angles(0,0,i*math.pi/2)*CFrame.new(.97,0,0),"FFA722")
            end
            return model
        elseif kind=="Module" then
            piece(v(1.38,1.45,.38),CFrame.identity,"523778")
            piece(v(.86,.86,.54),CFrame.identity,resource.Color,true)
            for _,side in {-1,1} do piece(v(.42,.9,.42),CFrame.new(.8*side,-.23,0)*CFrame.Angles(0,0,-side*.6),"8234D8") end
            return model
        elseif kind=="Scrap" then
            for i=-1,1 do piece(v(1.55,.33,.83),CFrame.new(0,.35*i,0)*CFrame.Angles(0,i*.22,0),i==0 and "4B6994" or resource.Color) end
            piece(v(.26,1.14,1.22),CFrame.identity,"FDBB33")
            return model
        elseif kind=="Thermal" then
            piece(v(1,.6,1),CFrame.identity,"753327")
            for i=-1,1 do piece(v(.39,1.25,.42),CFrame.new(i*.42,.65,0)*CFrame.Angles(0,0,-i*.45),i==0 and "FFDA33" or resource.Color,true) end
            return model
        end
        local rare=resource.Quality>1
        piece(v(1,.58,1),CFrame.identity,rare and "612B9B" or "107746")
        for i=-1,1 do
            piece(v(.48,i==0 and 1.5 or 1,.54),CFrame.new(.5*i,.49,0)*CFrame.Angles(0,.6,-i*.58),resource.Color,rare)
        end
        if rare then piece(v(.55,.55,.55),CFrame.new(0,1.27,0)*CFrame.Angles(0,.5,.75),"FF8DFF",true) end
        return model
    end
    assert(C.Food[kind],"Unknown food")
    piece(v(1.12,.74,.96),CFrame.identity,charged and "FF9700" or "ED2545")
    piece(v(1.16,.19,1),CFrame.new(0,-.12,0),charged and "48FFFF" or "FFB5A2",charged)
    piece(v(.34,.34,1.37),CFrame.new(.18,.09,0),"FFF3CF")
    if C.Food[kind].Color then
        piece(v(1.27,.38,1.12),CFrame.new(0,.25,0),C.Food[kind].Color,true)
        piece(v(.42,.39,.45),CFrame.new(0,.55,0),"FFDB67")
    end
    if kind=="Enhanced" then
        piece(v(1.22,.5,1.04),CFrame.new(0,.52,0),"FF8423")
        piece(v(.3,1.52,1.07),CFrame.new(0,.3,0),"FFDF4E")
        model:ScaleTo(1.24)
    end
    if charged then
        for _,side in {-1,1} do
            piece(v(.28,.99,.32),CFrame.new(side*.53,.46,0)*CFrame.Angles(0,0,-side*.54),"43FFFF",true)
        end
        piece(v(.55,.55,.55),CFrame.new(0,.39,0)*CFrame.Angles(0,.6,.78),"FFEB20",true)
        model:ScaleTo(1.14)
    end
    return model
end
