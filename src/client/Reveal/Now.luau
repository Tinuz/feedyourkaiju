-- The reveal that owns the player's screen at this moment, for everything that has to step aside for it.
-- Only the player's own plot ever has one; neighbours see the ordinary change.
--   Plot      the plot whose Kaiju is in the reveal, or nil
--   Cover     true once the reveal draws its own Kaiju, so the live one can go
--   Hush      loudness of the island during the reveal, 0 to 1
--   Age       moment of the last film at which it handed the Kaiju back, so its breathing goes on
--   hold      asks whether a reveal owns this plot now. Starts one when the form just changed. Set by the director.
--   first     shows the very first egg of a new player. Set by the director.
--   leave     ends a running film at once because an attack needs the camera. Set by the director.
--   missed    told the stage when a reveal ended before its card was read, so the game says it in words. Set by Feeding.client.
--   veil      told (part, on) when a film leaves a part of the base out of its picture. Set by Island/Dress, whose leaves
--             and stones on that part then leave as well.
--   feedView  set by FeedingCamera: the normal view on the Feeding Deck for a Kaiju of this height
return {
    Plot = nil,
    Cover = false,
    Hush = 1,
    Age = 60,
    hold = function(_plot) return false end,
    first = nil,
    leave = nil,
    missed = nil,
    veil = nil,
    feedView = nil,
}
