-- One plant, recovered material or energy as a small model.
local C=require(script.Parent.FeedingConfig)
-- The plant is a faceted mesh from ReplicatedStorage.FacilityArt. Without that folder the
-- plain parts below take over, so the game also runs in a place without the art.
local meshes = {Organic = "PlantOrganic"}
return function(kind)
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
        end
        piece(v(1,.58,1),CFrame.identity,"107746")
        for i=-1,1 do
            piece(v(.48,i==0 and 1.5 or 1,.54),CFrame.new(.5*i,.49,0)*CFrame.Angles(0,.6,-i*.58),resource.Color)
        end
        return model
    end
    -- One energy: a bright bar in a dark holder, the same on the belt, in the rack and in the pipe.
    assert(C.Food[kind],"Unknown energy")
    piece(v(.9,.62,.9),CFrame.identity,"9DFF7A",true)
    for _,side in {-1,1} do piece(v(.26,.8,1.06),CFrame.new(.52*side,0,0),"234874") end
    return model
end
