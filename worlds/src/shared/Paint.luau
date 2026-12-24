-- Safety net for the one colour texture that all models share.
-- Shortly after an upload Roblox does not always have the game version of a texture ready ("No asset content
-- representation found"). A mesh asks only once: after that failure it stays black for the whole session. This module
-- notices the failure and gives the models the same picture from memory. Without a failure it does nothing at all.
-- Do not use a SurfaceAppearance for this: in Studio every new one starts an upload to the creator's account.
-- In a published game this needs Experience Settings > Security > Allow Mesh / Image APIs; without it nothing changes.
local AssetService = game:GetService("AssetService")
local ContentProvider = game:GetService("ContentProvider")

local Paint = {}

local FIRST = 20 -- seconds to wait for the outcome of the first request
local TRIES = 5

local function failed(id: string): boolean
    local untilTime = os.clock() + FIRST
    local status = ContentProvider:GetAssetFetchStatus(id)
    while (status == Enum.AssetFetchStatus.None or status == Enum.AssetFetchStatus.Loading) and os.clock() < untilTime do
        task.wait(.25)
        status = ContentProvider:GetAssetFetchStatus(id)
    end
    return status == Enum.AssetFetchStatus.Failure
end

-- The texture that the ground of a world uses is the texture of everything.
local function textureOf(worlds: {[any]: Instance}): string?
    for _, world in worlds do
        for _, part in world.Ground:GetChildren() do
            if part:IsA("MeshPart") and part.TextureID ~= "" then return part.TextureID end
        end
    end
    return nil
end

-- Returns how many models it coloured: 0 when the texture simply loaded.
-- more() gives whatever else uses the texture by then: the loose cars, people and pieces of an attack.
function Paint.guard(worlds: {[any]: Instance}, more: (() -> {Instance})?): number
    local id = textureOf(worlds)
    if not id or not failed(id) then return 0 end
    local ok, image
    for try = 1, TRIES do
        ok, image = pcall(AssetService.CreateEditableImageAsync, AssetService, Content.fromUri(id))
        if ok and image then break end
        task.wait(try)
    end
    if not ok or not image then
        warn("The colour texture did not load and there is no spare: " .. tostring(image))
        return 0
    end
    local content, done = Content.fromObject(image), 0
    local all = if more then more() else {}
    for _, world in worlds do table.insert(all, world) end
    for _, world in all do
        for _, part in world:GetDescendants() do
            if part:IsA("MeshPart") and part.TextureID == id then
                part.TextureContent = content
                done += 1
                if done % 500 == 0 then task.wait() end
            end
        end
    end
    return done
end

return Paint
