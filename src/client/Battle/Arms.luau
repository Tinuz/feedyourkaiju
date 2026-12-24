-- What every enemy fires and how heavy it is in the picture. Only looks: damage, range and timing are the server's.
--   Style   Burst (tracers), Shell (one heavy round), Rockets (a salvo that is already on its way), Beam (an arc of energy)
--   Power   0 to 1: how much of a blast, a shake and a stagger it gives
--   Muzzles where it fires from, in the space of the model, nose to -Z. A modelled unit brings its own, see Arms.of.
--   Weight  0 to 1: its steps, its landing and its wreck
local v = Vector3.new
local Arms = {
    -- The enemies of today, drawn in blocks by DefenseView.
    Light = {Style = "Burst", Power = .32, Weight = .3, Muzzles = {v(0, 3.8, -4.8)}},
    Heavy = {Style = "Shell", Power = .75, Weight = .55, Muzzles = {v(0, 5, -6.2)}},
    Relay = {Style = "Beam", Power = .5, Weight = .45, Muzzles = {v(0, 8.4, 1)}},
    Guardian = {Style = "Rockets", Power = 1, Weight = 1, Muzzles = {v(-5, 16, -1), v(5, 16, -1)}},
}
-- The modelled army of design/Leger: the same recipes, ready for when those models stand in the game.
Arms.Army = {
    Soldier = {Style = "Burst", Power = .12, Weight = .05}, Rocketeer = {Style = "Rockets", Power = .45, Weight = .05, Salvo = 1},
    Elite = {Style = "Beam", Power = .3, Weight = .05},
    Car = {Style = "Burst", Power = .32, Weight = .3}, Tank = {Style = "Shell", Power = .75, Weight = .55},
    SiegeTank = {Style = "Shell", Power = .9, Weight = .7}, Relay = {Style = "Beam", Power = .5, Weight = .45},
    Launcher = {Style = "Rockets", Power = .8, Weight = .45, Salvo = 6},
    Helicopter = {Style = "Burst", Power = .35, Weight = .3}, Jet = {Style = "Rockets", Power = .7, Weight = .35, Salvo = 2},
    Gunship = {Style = "Rockets", Power = .85, Weight = .6, Salvo = 4}, Drone = {Style = "Burst", Power = .25, Weight = .15},
    Guardian1 = {Style = "Burst", Power = 1, Weight = 1, Rounds = 14}, Guardian2 = {Style = "Shell", Power = 1, Weight = 1},
    Guardian3 = {Style = "Beam", Power = 1, Weight = 1},
}
-- unit: name of a modelled unit. marks: the Marks of its file in design/Leger/rig; those look along +Z.
function Arms.of(unit, marks)
    local row = table.clone(Arms.Army[unit])
    row.Muzzles = {}
    for _, mark in marks or {} do table.insert(row.Muzzles, v(-mark.At[1], mark.At[2], -mark.At[3])) end
    if #row.Muzzles == 0 then row.Muzzles[1] = v(0, 2, -2) end
    return row
end
return Arms
