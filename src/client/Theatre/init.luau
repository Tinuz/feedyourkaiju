-- The stage of a raid, on the screen of the player who fights: the attacked world with its light, its people, its cars and
-- its wind. It is set up behind a dark veil before a round and put away after it. It only draws. What breaks, and how hard,
-- the server says; see Rampage.server and AttackWorlds/Arena for the same world as numbers.
--   Theatre.open(key, threat, alive)   waits for the world and sets the stage. nil when it did not come or alive() turned false
--   stage:Begin(s)                     s is the round of Rampage.client; from here the street belongs to the attack
--   stage:Step(dt, s, camera)          every frame, after the camera has its place
--   stage:Blow(s, index, hits, from)   an attack of the Kaiju landed. hits: what the server made of it
--   stage:Close()                      everything as it was, also the light of the island
local Content = game:GetService("ContentProvider")
local storage = game:GetService("ReplicatedStorage")
local shared = storage:WaitForChild("FeedYourKaijuShared")
local worlds = shared:WaitForChild("AttackWorlds")
local C = require(shared.RampageConfig)
local Tokens = require(shared.ArtTokens)
local Threat = require(shared.Threat)
local Zones = require(shared.Zones)
local Arena = require(worlds.Arena)
local Plans = require(worlds.Worlds)
local Life = require(worlds.Life)
local Look = require(worlds.Look)
local Panic = require(worlds.Panic)
local Sight = require(worlds.Sight)
local Daylight = require(script.Daylight)
local Veil = require(script.Veil)

local Theatre = {}
Theatre.__index = Theatre
local up, flat = Vector3.yAxis, Vector3.new(1, 0, 1)
local PATIENCE = 35 -- seconds to wait for a world. The server starts the round by itself before that.
local FETCH = 3 -- seconds to wait for its meshes: what is not in by then appears while you play
-- How high a blow reaches up a building, at reach 1.
local HIGH = {15, 12, 20}

-- The clock of everything that moves by itself in a world.
local function clock(): number return workspace:GetServerTimeNow() % 86400 end

-- Meshes of people and cars, before the first attack.
function Theatre.preload()
    task.spawn(function()
        local cast = storage:WaitForChild("WorldCast", 30)
        if cast then pcall(Content.PreloadAsync, Content, {cast}) end
    end)
end

local function arrived(key: string, alive: () -> boolean): Instance?
    local till = os.clock() + PATIENCE
    while alive() and os.clock() < till do
        local all = workspace:FindFirstChild("AttackWorlds")
        local world = all and all:FindFirstChild(key)
        local count = world and world:GetAttribute("Count")
        if count and #world:GetDescendants() >= count then return world end
        task.wait(.1)
    end
    return nil
end

-- What an attack may change on the parts of a world. All of it goes back when the stage closes: the world can stay in the
-- memory of this player, and the next attack has to find it whole.
local KEEP = {"CFrame", "Size", "Transparency", "CanCollide", "CanQuery", "Anchored"}
local function remember(world: Instance)
    local list = {}
    for _, part in world:GetDescendants() do
        if part:IsA("BasePart") then
            local row = {part}
            for i, key in KEEP do row[i + 1] = (part :: any)[key] end
            table.insert(list, row)
        end
    end
    return list
end
local function restore(list)
    for _, row in list do
        local part = row[1]
        for i, key in KEEP do if part[key] ~= row[i + 1] then part[key] = row[i + 1] end end
        if part.LocalTransparencyModifier ~= 0 then part.LocalTransparencyModifier = 0 end
    end
end

function Theatre.open(key: string, threat: number, alive: () -> boolean)
    local began, zone = os.clock(), Zones.ById[key]
    local rules = Threat.rules(threat, key)
    Veil.show(zone.Name, "Threat " .. threat .. (if rules.Twist then "  •  " .. rules.Twist.Name else ""))
    local world = arrived(key, alive)
    if not world then return nil end
    local ready = false
    task.spawn(function()
        pcall(Content.PreloadAsync, Content, {world})
        ready = true
    end)
    local data, arena = Plans[key], Arena.of(key)
    C.Origin = Vector3.new(table.unpack(data.Origin))
    local self = setmetatable({Key = key, World = world, Data = data, Arena = arena, Sites = {}, Shields = {}, Before = remember(world)}, Theatre)
    self.Life = Life.new(world, data, Panic.Cars)
    self.Panic = Panic.new(world, data, self.Life, Tokens, true)
    self.Folder = self.Panic.Folder
    self.Sight = Sight.new(world, C.Origin.Y)
    -- The targets of the server, with the building that stands for each.
    local full = {}
    for i, site in arena.Sites do
        local one = table.clone(site)
        one.max = math.round(C.strength(site) * rules.Building)
        one.hp = one.max
        full[site.object] = one.max
        self.Sites[i] = one
    end
    local built = self.Panic.Wreck:Judge(full)
    local number = {}
    for _, site in self.Sites do
        site.build = built[site.object]
        local foot = if site.build then site.build.Base.Position.Y else C.Origin.Y + (arena:Height(site.x, site.z) or 0)
        site.foot = Vector3.new(C.Origin.X + site.x, foot, C.Origin.Z + site.z)
        -- Generators are counted per place: "Grid 2" says more than the row of its building.
        number[site.class] = (number[site.class] or 0) + 1
        site.number = number[site.class]
    end
    local till = os.clock() + FETCH
    while not ready and os.clock() < till and alive() do task.wait(.05) end
    if not alive() then
        self:Close()
        return nil
    end
    self.Light = Daylight.take()
    Look.apply(key)
    self.Panic:Show(true)
    self.Took = os.clock() - began
    return self
end

function Theatre:Begin(s)
    local size = s.actor:GetExtentsSize()
    -- Tail and wings count along, but not further than the camera would show them.
    self.Size = Vector3.new(math.min(size.X, s.form.Radius * 3), s.form.Height, math.min(size.Z, s.form.Height * 1.6))
    local at = C.Origin + s.pos
    self.Panic:SetKaiju(at.X, at.Y, at.Z, s.yaw, s.form.Trunk, 0)
    self.Panic.Eye, self.Panic.Ahead = at + up * 30, C.forward(s.yaw)
end
-- The street reacts from now on. Until Alarm the people do not know yet.
function Theatre:Attack() self.Panic:Begin(clock()) end
function Theatre:Alarm(s, reach: number?)
    self.Panic:Sound()
    if reach then self.Panic.Reach = reach end
end
function Theatre:Roar(s)
    self.Panic:Roar(C.Origin + s.pos + C.forward(s.yaw) * 4 + up * s.form.Height)
end
-- The siren goes on for as long as the army keeps coming.
function Theatre:Siren(seconds: number)
    local noise = self.Panic.Noise
    noise:Siren(math.max(noise.SirenLeft, seconds))
end

function Theatre:Step(dt: number, s, camera: Camera)
    local at, now = C.Origin + s.pos, clock()
    self.Life:Step(now)
    self.Panic:SetKaiju(at.X, at.Y, at.Z, s.yaw, s.form.Trunk, s.speed or 0)
    self.Panic:Step(dt, camera.CFrame, now)
    self.Sight:Step(dt, camera.CFrame.Position, CFrame.lookAlong(at + up * self.Size.Y / 2, C.forward(s.yaw)), self.Size)
end

-- One building got a blow, or its shield did.
function Theatre:Hurt(s, hit, from: Vector3, high: number)
    local site = self.Sites[hit.id]
    if not site then return end
    if hit.shield then
        self.Shields[hit.id] = true
        return
    end
    local damage = site.hp - hit.hp
    site.hp = hit.hp
    if site.build then
        local x, z = Arena.nearest(site, from.X - C.Origin.X, from.Z - C.Origin.Z)
        self.Panic.Wreck:Hurt(site.build, damage, from.X, from.Z, C.Origin.X + x, C.Origin.Z + z, high, hit.hp)
    end
end
function Theatre:Blow(s, index: number, hits, from: Vector3)
    local def, reach = C.Attacks[index], s.form.Reach
    self.Panic:Impact(index, from, C.forward(s.angle), reach, def.Damage * s.form.Damage)
    for _, hit in hits do self:Hurt(s, hit, from, HIGH[index] * reach) end
end

-- Height of the floor under a place in the world.
function Theatre:Floor(at: Vector3): number
    return C.Origin.Y + (self.Arena:Height(at.X - C.Origin.X, at.Z - C.Origin.Z) or 0)
end
-- Is there room for something of this size? Water is no room; a building that has fallen is. at: studs from the middle.
function Theatre:Free(at: Vector3, pad: number): boolean
    if not self.Arena:Height(at.X, at.Z) then return false end
    for _, list in {self.Sites, self.Arena.Blocks} do
        for _, b in list do
            if b.hp and b.hp <= 0 or b.height < 1.5 then continue end
            local dx, dz = at.X - b.x, at.Z - b.z
            local far = b.reach + pad
            if dx * dx + dz * dz < far * far and select(3, Arena.nearest(b, at.X, at.Z)) < pad then return false end
        end
    end
    return true
end
-- How high the highest standing building is within this many studs of a place.
function Theatre:Tallest(at: Vector3, radius: number): number
    local best = 0
    for _, list in {self.Sites, self.Arena.Blocks} do
        for _, b in list do
            if b.hp and b.hp <= 0 or b.height <= best then continue end
            local dx, dz = at.X - b.x, at.Z - b.z
            local far = b.reach + radius
            if dx * dx + dz * dz < far * far and select(3, Arena.nearest(b, at.X, at.Z)) < radius then best = b.height end
        end
    end
    return best
end

function Theatre:Close()
    self.Sight:Clear()
    self.Panic:Show(false)
    self.Life:Destroy()
    self.Folder:Destroy()
    restore(self.Before)
    table.clear(self.Before)
    if self.Light then Daylight.give(self.Light) end
    C.Origin = Vector3.zero
end

return Theatre
