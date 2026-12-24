-- Pieces of a wrecked vehicle that fly off, bounce and fade. The buildings have their own, see AttackWorlds/Panic/Wreck.
local C=require(game.ReplicatedStorage.FeedYourKaijuShared.RampageConfig)
local v=Vector3.new
local B={}
function B.scatter(s,part,direction,lift)
    if #s.debris>=C.DebrisLimit then table.remove(s.debris,1).part:Destroy() end
    part.LocalTransparencyModifier=0
    part.CanCollide=false
    part.Parent=s.effects
    local impulse=direction+v(math.random(-8,8),lift+math.random(3,10),math.random(-8,8))
    table.insert(s.debris,{part=part,velocity=impulse,spin=Vector3.new(math.random(),math.random(),math.random())*8,age=0,floor=s.stage:Floor(part.Position)+.42})
end
function B.step(s,dt)
    for i=#s.debris,1,-1 do
        local d=s.debris[i]
        d.age+=dt
        if d.age>C.DebrisTime then
            d.part:Destroy()
            table.remove(s.debris,i)
        else
            local p=d.part
            d.velocity-=v(0,65*dt,0)
            local cf=p.CFrame*CFrame.Angles(d.spin.X*dt,d.spin.Y*dt,d.spin.Z*dt)+d.velocity*dt
            if cf.Y<d.floor then
                cf+=v(0,d.floor-cf.Y,0)
                d.velocity*=v(.64,-.26,.64)
                d.spin*=.6
            end
            p.CFrame=cf
            p.Transparency=math.clamp((d.age/C.DebrisTime-.72)/.28,0,1)
        end
    end
end
return B
