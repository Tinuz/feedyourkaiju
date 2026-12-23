-- The base models: one body with a rig, an Idle, a Walk and an Attack for each of the nine archetypes. A new species
-- starts from one of these; ordinary eggs never contain them, because no row in SpeciesRegistry points here.
-- The models stand in ServerStorage.KaijuBases, so they cost a player nothing until a species uses them. This module
-- knows how they fit together. Manifest.json and the clips are written by tools/kaiju-base/build.py.
local Clips = require(game.ReplicatedStorage.FeedYourKaijuShared.Kaiju.Clips)
local Manifest = require(script.Manifest)
local Bases = {Manifest = Manifest}
local half = CFrame.Angles(0, math.pi, 0)

local loaded = {}
function Bases.raw(name) return require(script[name]) end
function Bases.clips(name)
    loaded[name] = loaded[name] or Clips.load(Bases.raw(name))
    return loaded[name]
end
function Bases.get(name)
    local folder = game.ServerStorage:FindFirstChild("KaijuBases")
    return folder and folder:FindFirstChild(name)
end

-- Builds one model from its loose meshes. find: name -> MeshPart, as the importer made it: half a circle turned
-- around its own centre. Same build as the Voltide models: Rig holds one small part per joint with its Motor.
-- plan: the joints and meshes of a stage of a species, see tools/kaiju-species. Without one it is a base model.
function Bases.assemble(name, find, plan)
    plan = plan or assert(Manifest[name], name)
    local model, rig = Instance.new("Model"), Instance.new("Folder")
    model.Name, rig.Name = name, "Rig"
    rig.Parent = model
    local folders = {}
    for _, id in {"Body", "Swappable"} do
        local folder = Instance.new("Folder")
        folder.Name, folder.Parent = id, model
        folders[id] = folder
    end
    local joints, at = {}, {}
    for _, joint in plan.Joints do
        local part = Instance.new("Part")
        part.Name, part.Size, part.Transparency = joint.Name, Vector3.one * .4, 1
        part.CanCollide, part.CanTouch, part.CanQuery, part.CastShadow, part.Massless = false, false, false, false, true
        at[joint.Name] = Vector3.new(table.unpack(joint.At))
        part.Anchored, part.CFrame = joint.Parent == nil, CFrame.new(at[joint.Name])
        if joint.Parent then
            local motor = Instance.new("Motor6D")
            motor.Name, motor.Part0, motor.Part1 = "Motor", joints[joint.Parent], part
            motor.C0 = CFrame.new(at[joint.Name] - at[joint.Parent])
            motor.Parent = part
        end
        part.Parent = rig
        joints[joint.Name] = part
    end
    for _, plate in plan.Meshes do
        local mesh = assert(find(plate.Name), plate.Name):Clone()
        mesh:ClearAllChildren()
        mesh.Name, mesh.Size = plate.Name, Vector3.new(table.unpack(plate.Size))
        mesh.CFrame = CFrame.new(table.unpack(plate.Center)) * half
        mesh.Color = Color3.fromHex(plate.Color)
        mesh.Material = if plate.Role == "Energy" or plate.Role == "Spark" then Enum.Material.Neon else Enum.Material.SmoothPlastic
        mesh.Anchored, mesh.CanCollide, mesh.CanTouch, mesh.CanQuery, mesh.Massless = false, false, false, false, true
        mesh:SetAttribute("Role", plate.Role)
        if plate.Extra then mesh:SetAttribute("Extra", true) end
        local weld = Instance.new("WeldConstraint")
        weld.Part0, weld.Part1, weld.Parent = joints[plate.Joint], mesh, mesh
        mesh.Parent = if plate.Extra then folders.Swappable else folders.Body
    end
    model.PrimaryPart = joints.Base
    model.WorldPivot = CFrame.identity
    model:SetAttribute("Archetype", name)
    model:SetAttribute("FirstScale", plan.Scale[1])
    model:SetAttribute("FullScale", plan.Scale[2])
    return model
end

return Bases
