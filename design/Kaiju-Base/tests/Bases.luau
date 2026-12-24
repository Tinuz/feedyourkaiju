-- Automatic checks for the base models. Nothing has to be copied into src. Blender writes the answers for all nine to a folder:
--   ANSWERS=<folder> blender --background --factory-startup --python tools/kaiju-base/verify.py
-- Then during a playtest:  tools/studio/studio.py checks design/Kaiju-Base/tests/Bases.luau --json <folder>
-- place(model, clip, time) puts an anchored model in a pose without a playtest, for pictures.
local src, shared = game.ServerScriptService.FeedYourKaijuServer, game.ReplicatedStorage.FeedYourKaijuShared
local Bases, Clips = require(src.Kaiju.Bases), require(shared.Kaiju.Clips)
local Archetype, Generator = require(shared.Kaiju.ArchetypeRegistry), require(shared.Kaiju.Generator)
local Test = {}

-- Joint -> CFrame in the model's own space.
function Test.solve(name, clip, time)
    local pose, out, rest = Clips.pose(clip, time), {}, {}
    for _, joint in Bases.Manifest[name].Joints do
        local at = Vector3.new(table.unpack(joint.At))
        rest[joint.Name] = at
        out[joint.Name] = if joint.Parent then out[joint.Parent] * CFrame.new(at - rest[joint.Parent]) * (pose[joint.Name] or CFrame.identity) else CFrame.new(at)
    end
    return out
end
function Test.place(model, clip, time)
    local at, scale, rest = Test.solve(model:GetAttribute("Archetype"), clip, time), model:GetScale(), {}
    for _, joint in Bases.Manifest[model:GetAttribute("Archetype")].Joints do rest[joint.Name] = Vector3.new(table.unpack(joint.At)) end
    for _, mesh in model:GetDescendants() do
        if not mesh:IsA("MeshPart") then continue end
        local plate = nil
        for _, item in Bases.Manifest[model:GetAttribute("Archetype")].Meshes do if item.Name == mesh.Name then plate = item end end
        local cf = at[plate.Joint] * CFrame.new(Vector3.new(table.unpack(plate.Center)) - rest[plate.Joint])
        mesh.CFrame = model.Rig.Base.CFrame * (cf.Rotation + cf.Position * scale) * CFrame.Angles(0, math.pi, 0)
    end
end

function Test.run()
    local lines, bad, passed = {}, 0, 0
    local function check(what, ok, detail)
        if ok then passed += 1 else bad += 1 end
        table.insert(lines, (ok and "ok    " or "FAIL  ") .. what .. (detail and "   " .. detail or ""))
    end
    local names = {}
    for _, archetype in Archetype.List do table.insert(names, archetype.Id) end
    local missing = {}
    for _, name in names do if not Bases.Manifest[name] or not src.Kaiju.Bases:FindFirstChild(name) then table.insert(missing, name) end end
    check("all nine archetypes have a base model", #names == 9 and #missing == 0, table.concat(missing, ", "))

    local wrong = {}
    for _, name in names do
        local plan, row = Bases.Manifest[name], Archetype.ById[name]
        local lo, hi = Vector3.one * 1e9, Vector3.one * -1e9
        for _, plate in plan.Meshes do
            local at, size = Vector3.new(table.unpack(plate.Center)), Vector3.new(table.unpack(plate.Size))
            lo, hi = lo:Min(at - size / 2), hi:Max(at + size / 2)
        end
        local size = hi - lo
        for i, scale in plan.Scale do
            local axis = Archetype.outside(size.Y * scale, size.X * scale, size.Z * scale)
            if axis then table.insert(wrong, name .. " " .. axis) end
            if row.Scale[i] ~= scale then table.insert(wrong, name .. " scale in registry") end
        end
        if (Vector3.new(row.Rest[2], row.Rest[1], row.Rest[3]) - size).Magnitude > .15 then table.insert(wrong, name .. " Rest in registry") end
        if math.abs(lo.Y) > .05 then table.insert(wrong, name .. " floor") end
    end
    check("sizes within KAIJU_SCALE and equal to the registry", #wrong == 0, table.concat(wrong, ", "))

    wrong = {}
    for _, name in names do
        local joints = {}
        for _, joint in Bases.Manifest[name].Joints do joints[joint.Name] = true end
        for _, plate in Bases.Manifest[name].Meshes do if not joints[plate.Joint] then table.insert(wrong, name .. " " .. plate.Name) end end
        local set = Bases.clips(name)
        for _, id in Archetype.ById[name].Clips do
            local clip = set[id]
            if not clip then table.insert(wrong, name .. " " .. id) continue end
            for joint in clip.Joints do if not joints[joint] then table.insert(wrong, name .. " " .. joint) end end
            if clip.Loop == (id == "Attack") then table.insert(wrong, name .. " loop") end
            if id == "Attack" and not (clip.Hit and clip.Hit > .2 and clip.Hit < clip.Length) then table.insert(wrong, name .. " hit") end
            if id == "Walk" and clip.Speed < 3 then table.insert(wrong, name .. " speed") end
            -- Begin and end meet: a loop goes round without a jump, an attack ends where it began.
            local first, last = Test.solve(name, clip, 0), Test.solve(name, clip, if clip.Loop then clip.Length - 1e-4 else clip.Length)
            for joint in first do if (first[joint].Position - last[joint].Position).Magnitude > .06 then table.insert(wrong, name .. " " .. id .. " does not close at " .. joint) break end end
        end
    end
    check("three clips each, that fit the rig and close", #wrong == 0, table.concat(wrong, ", "))

    local worst, where, count = 0, "", 0
    for _, file in src:GetChildren() do
        if not file.Name:find("^_Answers") then continue end
        for name, clips in require(file) do
            for id, moments in clips do
                for time, joints in moments do
                    local solved = Test.solve(name, Bases.clips(name)[id], tonumber(time))
                    for joint, n in joints do
                        local cf = solved[joint]
                        count += 1
                        for i, arm in {Vector3.zero, Vector3.xAxis * 3, Vector3.yAxis * 3} do
                            local gap = (cf * arm - Vector3.new(n[i * 3 - 2], n[i * 3 - 1], n[i * 3])).Magnitude
                            if gap > worst then worst, where = gap, name .. " " .. id .. " " .. joint end
                        end
                    end
                end
            end
        end
    end
    check("joints stand where Blender puts them", count > 1000 and worst < .05, ("%d joint positions, largest gap %.3f studs %s"):format(count, worst, where))

    local seen = {}
    local pool = require(src.Kaiju.GenerationService).pool("Standard")
    for i = 1, 5000 do seen[Generator.roll(pool, i, 1, 1).species] = true end
    local kinds, strange = {}, 0
    for kind in seen do
        local species = require(shared.Kaiju.SpeciesRegistry).ById[kind]
        if not (species and species.Enabled) then strange += 1 end
        table.insert(kinds, kind)
    end
    table.sort(kinds)
    check("eggs give enabled species only, never a base model", #kinds > 0 and strange == 0, table.concat(kinds, ", "))

    local folder = game.ServerStorage:FindFirstChild("KaijuBases")
    if folder then
        wrong = {}
        for _, name in names do
            local model = folder:FindFirstChild(name)
            if not model then table.insert(wrong, name) continue end
            local plan, meshes, free = Bases.Manifest[name], 0, 0
            for _, part in model:GetDescendants() do
                if part:IsA("MeshPart") then
                    meshes += 1
                    if part.MeshId == "" then table.insert(wrong, part.Name .. " has no mesh") end
                    if not part:GetAttribute("Role") then table.insert(wrong, part.Name .. " has no role") end
                end
                if part:IsA("BasePart") and part.Anchored ~= (part.Name == "Base") then free += 1 end
                if part:IsA("BasePart") and part.CanCollide then table.insert(wrong, part.Name .. " collides") end
            end
            if meshes ~= #plan.Meshes or #model.Rig:GetChildren() ~= #plan.Joints or free > 0 then table.insert(wrong, ("%s: %d meshes, %d joints, %d anchored wrong"):format(name, meshes, #model.Rig:GetChildren(), free)) end
        end
        check("nine installed models are complete", #wrong == 0, table.concat(wrong, ", "))
    else
        table.insert(lines, "      ServerStorage.KaijuBases is not installed yet")
    end
    table.insert(lines, if bad == 0 then ("ALL PASS (%d)"):format(passed) else ("FAILED %d of %d"):format(bad, bad + passed))
    return table.concat(lines, "\n")
end

return Test
