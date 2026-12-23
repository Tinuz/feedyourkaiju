-- Test tool, never part of the game: copy to src/client for a playtest and remove it afterwards.
-- Attributes on the local player drive the reveals of the running client:
--   RevealPlay   "stage|look|short or full|generation|rarity|size"  shows one, for example "4|Magma/Golden|full|2|Rare|1" ; "stop" ends it
--   RevealFreeze story second to stand still at, or nil
--   RevealRate   speed of the clock
--   RevealLevel  graphics level: 1 desktop, 3 the cheapest phone; nil is what the island chose
--   RevealCalm   true: as if the player asked their device for less motion
--   RevealTall   true: the largest size of the form instead of the smallest
-- RevealLog lists how every reveal ended.
-- RevealState shows what runs: kind, story time and parts in use.
local player = game.Players.LocalPlayer
local Reveal = require(script.Parent.Reveal)
local C = require(game.ReplicatedStorage.FeedYourKaijuShared.FeedingConfig)
player:GetAttributeChangedSignal("RevealPlay"):Connect(function()
    local text = player:GetAttribute("RevealPlay")
    if not text then return end
    player:SetAttribute("RevealPlay", nil)
    if text == "stop" then Reveal.stop() return end
    local stage, look, short, generation, rarity, size = table.unpack(text:split("|"))
    stage = tonumber(stage)
    local form = C.Forms[stage]
    Reveal.play(stage, {look = look, short = ({short = true, full = false})[short], rarity = rarity, height = form.Height * (player:GetAttribute("RevealTall") and form.Max or form.Min) * (stage > 2 and tonumber(size) or 1), before = stage > 2 and C.Forms[stage - 1].Height * C.Forms[stage - 1].Max or nil,
        oldLook = look, generation = tonumber(generation) or 2, level = player:GetAttribute("RevealLevel"), calm = player:GetAttribute("RevealCalm")})
end)
player:GetAttributeChangedSignal("RevealFreeze"):Connect(function() Reveal.Freeze = player:GetAttribute("RevealFreeze") end)
player:GetAttributeChangedSignal("RevealRate"):Connect(function() Reveal.Rate = player:GetAttribute("RevealRate") or 1 end)
-- Walks through a whole reveal without a screen: every shot, every step. Returns what went wrong, the most
-- parts in one frame, and where the Kaiju stands in the picture (x and y from -1 to 1) in the middle of every shot.
local probe = Instance.new("BindableFunction")
probe.Name = "RevealProbe"
probe.Parent = player
function probe.OnInvoke(stage, look, short, generation, rarity, size)
    local out = {}
    local form = C.Forms[stage]
    Reveal.Freeze = 0
    Reveal.play(stage, {look = look, short = short, rarity = rarity, height = form.Height * (player:GetAttribute("RevealTall") and form.Max or form.Min) * (stage > 2 and tonumber(size) or 1), before = stage > 2 and C.Forms[stage - 1].Height * C.Forms[stage - 1].Max or nil, oldLook = look, generation = generation or 2, level = player:GetAttribute("RevealLevel"), calm = player:GetAttribute("RevealCalm")})
    for _ = 1, 6 do task.wait() end
    local r = Reveal.now()
    if not r or not r.seq then return "did not start" end
    local seq, most, slow = r.seq, 0, 0
    local t = 0
    while t < seq.length do
        Reveal.Freeze = t
        local clock = os.clock()
        task.wait()
        if Reveal.now() ~= r then table.insert(out, ("ENDED at %.2f"):format(t)) break end
        local ok, message = pcall(Reveal.film)
        if not ok then table.insert(out, "CAMERA " .. message) break end
        if (r.parts or 0) > most then most = r.parts end
        slow = math.max(slow, os.clock() - clock)
        t += .07
    end
    table.insert(out, ("%s %s length %.2f, most parts %d"):format(r.kind, look, seq.length, most))
    for i, shot in seq.shots do
        Reveal.Freeze = shot.from + (shot.to - shot.from) * .6
        for _ = 1, 4 do task.wait() end
        if Reveal.now() ~= r then break end
        pcall(Reveal.film)
        local at, fov = r.rig.look(r.t)
        local tan = math.tan(math.rad(fov / 2))
        local list = {}
        for _, joint in {"Head", "Chest", "Shell", "Tail", "ClawR", "Base"} do
            local part = seq.main.rig:FindFirstChild(joint)
            if not part then continue end
            local p = at:PointToObjectSpace(part.Position)
            table.insert(list, p.Z >= 0 and joint .. " behind" or ("%s %.2f,%.2f"):format(joint, p.X / -p.Z / tan / 1.78, p.Y / -p.Z / tan))
        end
        table.insert(out, ("  shot %d %.2f-%.2f fov %.0f y %.1f | %s"):format(i, shot.from, shot.to, fov, at.Position.Y, table.concat(list, "  ")))
    end
    Reveal.Freeze = nil
    Reveal.stop()
    return table.concat(out, "\n")
end
local seen
local history = {}
while true do
    local r = Reveal.now()
    -- RevealLog: every reveal that ended, how, and at which story time.
    if Reveal.Last ~= seen then
        seen = Reveal.Last
        table.insert(history, ("%s %s t=%.2f real=%.2f"):format(seen.kind, seen.reason, seen.t, seen.real))
        player:SetAttribute("RevealLog", table.concat(history, " | "))
    end
    player:SetAttribute("RevealState", r and ("%s %.2f %s"):format(r.kind, r.t, r.seq and "on" or "wait") or "none")
    task.wait(.1)
end
