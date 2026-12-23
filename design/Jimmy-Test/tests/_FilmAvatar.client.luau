-- Test tool, never part of the game: copy to src/client for a playtest and remove it afterwards.
-- Measures how much of the picture the own avatar covers in every film, from several places to stand.
-- RevealAvatar(stage, look, rarity, places) walks through one film per place, with the root at each place in
-- plot space. Per shot: H = the avatar is hidden, otherwise the percentage of the picture its box covers. P is a
-- shot that keeps the player on purpose. "was" is the same with the old rule (hidden within 6.5 studs).
-- BACK is the way back to the player in ten steps: what the avatar covers x how solid it is.
local player = game.Players.LocalPlayer
local Reveal = require(script.Parent.Reveal)
local C = require(game.ReplicatedStorage.FeedYourKaijuShared.FeedingConfig)
local probe = Instance.new("BindableFunction")
probe.Name = "RevealAvatar"
probe.Parent = player
local function area(b) return math.max(0, b[3] - b[1]) * math.max(0, b[4] - b[2]) end
local function meet(a, b) return {math.max(a[1], b[1]), math.max(a[2], b[2]), math.min(a[3], b[3]), math.min(a[4], b[4])} end
local screen = {-1, -1, 1, 1}
local function box(eye, tan, wide, frame, size)
    local out = {9, 9, -9, -9}
    for i = 0, 7 do
        local p = eye:PointToObjectSpace(frame * (size / 2 * Vector3.new(i % 2 * 2 - 1, math.floor(i / 2) % 2 * 2 - 1, math.floor(i / 4) * 2 - 1)))
        local z = math.max(-p.Z, .1)
        if p.Z <= 0 then out.front = true end
        local x, y = p.X / z / tan / wide, p.Y / z / tan
        out[1], out[2], out[3], out[4] = math.min(out[1], x), math.min(out[2], y), math.max(out[3], x), math.max(out[4], y)
    end
    return out
end
function probe.OnInvoke(stage, look, rarity, places, origin)
    local out = {}
    local form = C.Forms[stage]
    local root = player.Character.HumanoidRootPart
    local start = root.CFrame
    for _, place in places do
        root.CFrame = CFrame.new(origin:PointToWorldSpace(Vector3.new(place[1], 3.2, place[2])))
        task.wait(.2)
        Reveal.Freeze = 0
        Reveal.play(stage, {look = look, short = false, rarity = rarity, height = form.Height * form.Min, before = stage > 2 and C.Forms[stage - 1].Height * C.Forms[stage - 1].Max or nil, oldLook = look, generation = 2})
        for _ = 1, 6 do task.wait() end
        local r = Reveal.now()
        if not r or not r.seq then table.insert(out, "did not start") continue end
        local line = {}
        for i, shot in r.seq.shots do
            local worst, was, hidden = 0, 0, 0
            for k = 0, 4 do
                Reveal.Freeze = shot.from + (shot.to - shot.from) * (.02 + .24 * k)
                task.wait() task.wait()
                if Reveal.now() ~= r then break end
                pcall(Reveal.film)
                local eye, fov = r.rig.look(r.t)
                local tan = math.tan(math.rad(fov / 2))
                local wide = workspace.CurrentCamera.ViewportSize.X / workspace.CurrentCamera.ViewportSize.Y
                local frame, size = player.Character:GetBoundingBox()
                local me = box(eye, tan, wide, frame, size)
                local covers = me.front and area(meet(me, screen)) / 4 or 0
                local gone = player.Character.Head.LocalTransparencyModifier == 1
                if gone then hidden += 1 else worst = math.max(worst, covers) end
                if (root.Position - eye.Position).Magnitude >= 6.5 then was = math.max(was, covers) end
            end
            table.insert(line, ("%d%s %s (was %.0f)"):format(i, shot.player and "P" or "", hidden == 5 and "H" or ("%.0f%s"):format(worst * 100, hidden > 0 and " MIXED" .. hidden or ""), was * 100))
        end
        local back = {}
        for k = 0, 10 do
            Reveal.Freeze = r.seq.length + r.back * k / 10
            task.wait() task.wait()
            if Reveal.now() ~= r then break end
            pcall(Reveal.film)
            local camera = workspace.CurrentCamera
            local frame, size = player.Character:GetBoundingBox()
            local me = box(camera.CFrame, math.tan(math.rad(camera.FieldOfView / 2)), camera.ViewportSize.X / camera.ViewportSize.Y, frame, size)
            table.insert(back, ("%.0f%%x%.1f"):format(me.front and area(meet(me, screen)) * 25 or 0, 1 - player.Character.Head.LocalTransparencyModifier))
        end
        table.insert(line, "BACK " .. table.concat(back, " "))
        table.insert(out, ("%s %s at %g,%g | %s"):format(r.kind, look, place[1], place[2], table.concat(line, "  ")))
        Reveal.Freeze = nil
        Reveal.stop()
        task.wait(.1)
    end
    root.CFrame = start
    return table.concat(out, "\n")
end
