-- Records real throws in the physics of Roblox, for shots.py mode "throw". During a playtest:
--   studio.py checks tools/army/throw.luau --json design/Leger/rig --module tools/army/Ragdoll.luau | tail -1 > throw.json
return function()
    local server = game.ServerScriptService.FeedYourKaijuServer
    local Ragdoll, out, v = require(server.Ragdoll), {}, Vector3.new
    local floor = Instance.new("Part")
    floor.Size, floor.Position, floor.Anchored, floor.Parent = v(200, 4, 200), v(0, 1498, 0), true, workspace
    for i, job in {{"Soldier", v(0, 26, -20)}, {"Rocketeer", v(6, 14, -16)}, {"Elite", v(-10, 32, -14)}} do
        local d = require(server[job[1]])
        local home = CFrame.new(i * 30 - 60, 1500, 0)
        local doll = Ragdoll.build(d, workspace, home)
        task.wait(.1)
        Ragdoll.fall(doll, d, job[2], 1)
        local clock, takes, times = 0, {}, {0, .12, .3, .5, .75, 1, 1.4, 5}
        while #takes < #times do
            if clock >= times[#takes + 1] then
                local take = {}
                for joint, fold in d.Ragdoll do
                    local rest = home * CFrame.new(v(table.unpack(fold.Box.Center)))
                    take[joint] = {(home:Inverse() * doll.Rig[joint].CFrame * rest:Inverse() * home):GetComponents()}
                end
                table.insert(takes, take)
            end
            clock += game:GetService("RunService").Heartbeat:Wait()
        end
        table.insert(out, {Name = job[1], Times = times, Takes = takes})
        doll:Destroy()
    end
    floor:Destroy()
    return game:GetService("HttpService"):JSONEncode(out)
end
