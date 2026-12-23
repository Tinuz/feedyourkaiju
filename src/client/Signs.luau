-- The letters of a sign go wherever its plate goes. The camera fades a sign that comes between it and the
-- player, a film takes one out of the picture and a new building lets one appear, but letters are drawn by a
-- SurfaceGui, which does not fade along: they would hang in front of the player on their own.
local Collection = game:GetService("CollectionService")
local Run = game:GetService("RunService")
local signs = {}

-- The letters of a sign for two sides stand on a clear plate of their own, with the visible one inside it.
local function board(part)
    if part.Transparency < 1 then return part end
    for _, other in part.Parent and part.Parent:GetChildren() or {} do
        if other.Name == "Plate" and (other.Position - part.Position).Magnitude < .1 then return other end
    end
end
local function added(part)
    if part:IsDescendantOf(workspace) then signs[part] = {} end
end

return function()
    Collection:GetInstanceAddedSignal("FacilitySign"):Connect(added)
    Collection:GetInstanceRemovedSignal("FacilitySign"):Connect(function(part) signs[part] = nil end)
    for _, part in Collection:GetTagged("FacilitySign") do added(part) end
    -- After the camera and a film have decided what they hide.
    Run:BindToRenderStep("Signs", Enum.RenderPriority.Camera.Value + 20, function()
        for part, sign in signs do
            -- Parts stream in one by one, so the plate can come later than the letters.
            if not sign.plate or not sign.plate.Parent then sign.plate = board(part) end
            local shown = not sign.plate or sign.plate.LocalTransparencyModifier < .1
            for _, gui in part:GetChildren() do
                if gui:IsA("SurfaceGui") and gui.Enabled ~= shown then gui.Enabled = shown end
            end
        end
    end)
end
