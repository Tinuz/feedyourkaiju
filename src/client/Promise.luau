-- What all the food is for: the Adult this hatchling will be, standing beside the Feeding Deck in its real size,
-- as a figure of light. It fills from the feet up, one part of the body after the other, at exactly the pace of
-- the growth bar. Every bite lights up the newest part. The reveal of the Adult takes over when it is full.
-- Drawn for the owner only. Pale light and one bright colour, so it does not give away what the film will show.
local Tween, GuiService = game:GetService("TweenService"), game:GetService("GuiService")
local shared = game.ReplicatedStorage:WaitForChild("FeedYourKaijuShared")
local C = require(shared:WaitForChild("FeedingConfig"))
local Art = require(shared:WaitForChild("ArtTokens")).Color
local Bodies = require(script.Parent.Bodies)
-- On the lawn of the smallest habitat, left behind the hatchling as the feeding view shows it, facing the deck.
local SPOT = CFrame.new(-20, .2, 0) * CFrame.Angles(0, math.rad(-90), 0)
local ADULT = C.Forms[3].From
-- The empty part is a glow without inside. At transparency 0 it vanishes against the cliff; below 0 it glows
-- stronger, until the whole figure reads from the egg to the deck.
local GLOW = -8

-- Lowest parts first. The height is measured at the middle of a part.
local function build(origin, species)
    local body = Bodies.of(species)
    local spec = body.Stages[3]
    local model = body.Models[spec.Model]:Clone()
    model.Name = "Promise"
    model:ScaleTo(Bodies.height(body, 3, ADULT, 1) / spec.Height)
    model:PivotTo(origin * SPOT)
    local parts = {}
    for _, p in model:GetDescendants() do
        if p:IsA("BasePart") then
            p.Anchored = true
            p.CanCollide, p.CanTouch, p.CanQuery, p.CastShadow = false, false, false, false
        end
        if p:IsA("MeshPart") then
            p.Reflectance = 0
            table.insert(parts, p)
        elseif p:IsA("ParticleEmitter") or p:IsA("Light") then p.Enabled = false end
    end
    table.sort(parts, function(a, b) return a.Position.Y < b.Position.Y end)
    return model, parts
end
local function dress(part, full)
    if full then part.Material, part.Color, part.Transparency = Enum.Material.SmoothPlastic, Art.Charge, 0
    else part.Material, part.Color, part.Transparency = Enum.Material.ForceField, Art.Ice, GLOW end
end

return function(plot)
    local model, parts, lit, species, eaten
    local function clear()
        if model then model:Destroy() end
        model, parts, lit = nil, nil, nil
    end
    -- Called with every update of the screen. shown: false during a film and an attack.
    return function(shown)
        local xp = plot:GetAttribute("XP") or 0
        if plot:GetAttribute("Stage") ~= 2 or plot:GetAttribute("Nest") then clear() return end
        if not shown then
            if model then model.Parent = nil end
            return
        end
        if species ~= plot:GetAttribute("Species") then clear() end
        if not model then
            species = plot:GetAttribute("Species")
            model, parts = build(plot:GetAttribute("Origin"), species)
            for _, part in parts do dress(part, false) end
            lit, eaten = 0, xp
        end
        if not model.Parent then model.Parent = workspace end
        local now = math.clamp(math.ceil(xp / ADULT * #parts), 0, #parts)
        if now == lit and xp == eaten then return end
        for i = lit + 1, now do dress(parts[i], true) end
        -- The newest parts flash, also when a bite is too small for a whole one.
        for i = GuiService.ReducedMotionEnabled and now + 1 or math.max(1, math.min(lit + 1, now)), now do
            parts[i].Color = Art.Paper
            Tween:Create(parts[i], TweenInfo.new(.7, Enum.EasingStyle.Quad), {Color = Art.Charge}):Play()
        end
        lit, eaten = now, xp
    end
end
