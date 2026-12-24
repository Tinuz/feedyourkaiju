-- Throws the soldiers around during a playtest, high above the world on a floor of their own:
--   studio.py checks design/Leger/tests/Ragdoll.luau --json design/Leger/rig --module tools/army/Ragdoll.luau
return function()
    local server = game.ServerScriptService.FeedYourKaijuServer
    local Ragdoll = require(server.Ragdoll)
    local Clips = require(game.ReplicatedStorage.FeedYourKaijuShared.Kaiju.Clips)
    local RunService = game:GetService("RunService")
    local out, v = {}, Vector3.new
    local function check(ok, text, ...) table.insert(out, (if ok then "PASS " else "FAIL ") .. text:format(...)) end
    local home, stage = v(0, 1500, 0), Instance.new("Folder")
    stage.Name, stage.Parent = "ArmyTest", workspace
    local function block(size, at)
        local p = Instance.new("Part")
        p.Size, p.Position, p.Anchored, p.Color, p.Parent = size, home + at, true, Color3.fromRGB(150, 155, 150), stage
        return p
    end
    block(v(300, 4, 300), v(0, -2, 0))
    local function data(name) return require(server[name]) end
    local function lowest(model)
        local low = math.huge
        for _, p in model.Rig:GetChildren() do
            if p.Name == "Base" then continue end
            local h, r = p.Size / 2, p.CFrame
            low = math.min(low, p.Position.Y - math.abs(r.RightVector.Y) * h.X - math.abs(r.UpVector.Y) * h.Y - math.abs(r.LookVector.Y) * h.Z)
        end
        return low - home.Y
    end
    -- How far the two ends of a joint are apart, and how far a hinge or a ball is past its limit.
    local function strain(model)
        local gap, past = 0, 0
        for _, p in model.Rig:GetChildren() do
            local fold = p:FindFirstChild("Fold")
            if not fold then continue end
            gap = math.max(gap, (fold.Attachment0.WorldPosition - fold.Attachment1.WorldPosition).Magnitude)
            if fold:IsA("HingeConstraint") then past = math.max(past, fold.LowerAngle - fold.CurrentAngle, fold.CurrentAngle - fold.UpperAngle)
            else
                local angle = math.deg(math.acos(math.clamp(fold.Attachment0.WorldAxis:Dot(fold.Attachment1.WorldAxis), -1, 1)))
                past = math.max(past, angle - fold.UpperAngle)
            end
        end
        return gap, past
    end
    local ok, trouble = xpcall(function()
        for n, name in {"Soldier", "Rocketeer", "Elite"} do
            local d = data(name)
            -- 1. standing: the rig in Roblox is the rig of Blender
            local at = CFrame.new(home + v(n * 8 - 16, 0, 0))
            local man = Ragdoll.build(d, stage, at)
            task.wait(.2)
            local off = 0
            for joint, fold in d.Ragdoll do off = math.max(off, (man.Rig[joint].Position - (at * v(table.unpack(fold.Box.Center)))).Magnitude) end
            check(off < .01, "%s stands as in Blender: %.4f studs off", name, off)
            -- 2. the clips move him, on the ground and in one piece
            local player = Clips.player(man, Clips.load(d.Clips))
            for _, clip in {"Idle", "Walk", "Run", "Attack"} do
                player:play(clip)
                local low, high, moved, first = math.huge, -math.huge, 0, man.Rig.ShinL.CFrame
                local clock = 0
                while clock < player.Clip.Length do
                    local _, dt = RunService.Stepped:Wait()
                    clock += dt
                    player:step(dt)
                    RunService.Heartbeat:Wait()
                    local y = lowest(man)
                    low, high = math.min(low, y), math.max(high, y)
                    moved = math.max(moved, (man.Rig.ShinL.Position - first.Position).Magnitude, (man.Rig.Gun.Position - (at * v(table.unpack(d.Ragdoll.Gun.Box.Center)))).Magnitude)
                end
                check(low > -.2 and high < .3 and moved > .01, "%s %s: feet between %.2f and %.2f, limbs move %.2f", name, clip, low, high, moved)
            end
            for _, motor in player.Motors do motor.Transform = CFrame.identity end
            task.wait(.1)
            man:Destroy()
        end
        -- 3. thrown: a stomp beside him, a blast from below, a tail against a wall. All at once, each on his own strip.
        -- A hard blow bends a joint past its limit for a frame or two; nobody sees that. What counts is how long it lasts
        -- and how he ends up.
        local busy, lane = 0, 0
        for _, name in {"Soldier", "Rocketeer", "Elite"} do
            local d = data(name)
            for kind, push in {["knocked over"] = v(0, 12, -22), ["blown up"] = v(14, 55, 8), ["thrown at the wall"] = v(0, 16, -75), ["dropped"] = v(0, 0, 0)} do
                lane += 1
                busy += 1
                local spot = home + v((lane - 6.5) * 20, 0, 0)
                task.spawn(function()
                    local fine, message = xpcall(function()
                        block(v(8, 14, 2), spot + v(0, 7, -34) - home)
                        local doll = Ragdoll.build(d, stage, CFrame.new(spot))
                        task.wait(.1)
                        Ragdoll.fall(doll, d, push, 1)
                        local from, gap, past, long, low, clock = doll.Rig.Hips.Position, 0, 0, 0, math.huge, 0
                        while clock < 5 do
                            local dt = RunService.Heartbeat:Wait()
                            clock += dt
                            local g, p = strain(doll)
                            gap, past, low = math.max(gap, g), math.max(past, p), math.min(low, lowest(doll))
                            if p > 15 then long += dt end
                        end
                        local speed, wide = 0, 0
                        for joint in d.Ragdoll do speed = math.max(speed, doll.Rig[joint].AssemblyLinearVelocity.Magnitude) end
                        for joint in d.Ragdoll do if joint ~= "Gun" then wide = math.max(wide, (doll.Rig[joint].Position - doll.Rig.Hips.Position).Magnitude) end end
                        local lies, _, bent = doll.Rig.Head.Position.Y - home.Y, strain(doll)
                        local under = lowest(doll)
                        check(gap < .25 and long < .25 and bent < 5 and under > -.06 and speed < 1 and wide < 1.6 and lies < 1.2,
                            "%s %s: at the end %.0f degrees past a limit, lowest %.2f, speed %.2f, head at %.2f, thrown %.1f. On the way: joints %.2f apart, %.0f degrees for %.2f s, lowest %.2f",
                            name, kind, math.max(0, bent), under, speed, lies, (doll.Rig.Hips.Position - from).Magnitude, gap, past, long, low)
                        -- 4. and up again
                        Ragdoll.rise(doll, d, .5)
                        task.wait(.9)
                        local rest, wrong = doll.Rig.Base.CFrame, 0
                        for joint, fold in d.Ragdoll do wrong = math.max(wrong, (doll.Rig[joint].Position - rest * v(table.unpack(fold.Box.Center))).Magnitude) end
                        check(wrong < .03 and not doll:GetAttribute("Down") and math.abs(lowest(doll)) < .1, "%s gets up after being %s: %.3f studs off, feet at %.2f", name, kind, wrong, lowest(doll))
                        doll:Destroy()
                    end, debug.traceback)
                    if not fine then table.insert(out, "ERROR " .. tostring(message)) end
                    busy -= 1
                end)
            end
        end
        while busy > 0 do task.wait(.1) end
        -- 5. a whole company at once
        local d, dolls = data("Soldier"), {}
        for i = 0, 23 do table.insert(dolls, Ragdoll.build(d, stage, CFrame.new(home + v(i % 6 * 3 - 8, 0, i // 6 * 3)))) end
        task.wait(.3)
        for _, doll in dolls do Ragdoll.fall(doll, d, v(math.random(-20, 20), math.random(30, 60), math.random(-20, 20)), 1) end
        local clock, frames, worst = 0, 0, 0
        while clock < 3 do
            local dt = RunService.Heartbeat:Wait()
            clock += dt
            frames += 1
            worst = math.max(worst, dt)
        end
        check(frames / clock > 40, "24 soldiers thrown at once: %.0f frames a second on this computer, slowest frame %.0f ms", frames / clock, worst * 1000)
    end, debug.traceback)
    if not ok then table.insert(out, "ERROR " .. tostring(trouble)) end
    stage:Destroy()
    return out
end
