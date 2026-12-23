-- Curves for the reveals. Everything in a reveal is a function of story time, so it can be skipped,
-- shortened or stopped at any moment without leaving something half way.
local Ease = {}

function Ease.smooth(x)
    x = math.clamp(x, 0, 1)
    return x * x * (3 - 2 * x)
end
-- From 0 at moment a to 1 at moment b.
function Ease.ramp(t, a, b) return Ease.smooth((t - a) / (b - a)) end
-- Up from a to b, down again from c to d.
function Ease.window(t, a, b, c, d) return Ease.ramp(t, a, b) * (1 - Ease.ramp(t, c, d)) end
-- Fast start, soft landing.
function Ease.out(x)
    x = 1 - math.clamp(x, 0, 1)
    return 1 - x * x * x * x
end
-- Slow start, hard finish.
function Ease.into(x)
    x = math.clamp(x, 0, 1)
    return x * x * x
end
-- Shoots past its goal and settles.
function Ease.back(x, over)
    x = math.clamp(x, 0, 1) - 1
    over = over or 2.2
    return 1 + (over + 1) * x * x * x + over * x * x
end
-- A hit: at once at 1, then gone after `fall` seconds. 0 before it happens.
function Ease.hit(t, at, fall)
    local u = (t - at) / fall
    if u < 0 or u > 1 then return 0 end
    return (1 - u) * (1 - u)
end
function Ease.mix(a, b, k) return a + (b - a) * k end
-- A fixed number between 0 and 1 for every seed.
function Ease.rand(seed)
    local x = math.sin(seed * 127.1 + 311.7) * 43758.5453
    return x - math.floor(x)
end
function Ease.spread(seed, low, high) return low + (high - low) * Ease.rand(seed) end

return Ease
