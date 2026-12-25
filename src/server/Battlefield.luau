-- The world of a round, for the one who plays in it. Nobody else gets to see it, so it is sent to this player alone, and
-- whole: a building that streams in halfway a round cannot fall.
local shared=game.ReplicatedStorage.FeedYourKaijuShared
local Worlds=require(shared.AttackWorlds.Worlds)
local Battlefield={}
local function model(key)
    local all=workspace:FindFirstChild("AttackWorlds")
    return all and all:FindFirstChild(key)
end
function Battlefield.has(key) return model(key)~=nil end
function Battlefield.enter(s)
    s.origin=Vector3.new(table.unpack(Worlds[s.key].Origin))
    -- A client runs physics only where the world is streamed in. Without this second focus thrown soldiers and people
    -- would hang still in the air.
    local eye=Instance.new("Part")
    eye.Name="RaidGround"
    eye.Anchored,eye.CanCollide,eye.CanQuery,eye.CanTouch=true,false,false,false
    eye.Transparency=1
    eye.Size=Vector3.one
    eye.Position=s.origin+s.pos-Vector3.new(0,4,0)
    eye.Parent=workspace
    s.eye=eye
    s.player:AddReplicationFocus(eye)
    model(s.key):AddPersistentPlayer(s.player)
end
function Battlefield.follow(s)
    local to=s.origin+s.pos-Vector3.new(0,4,0)
    if (to-s.eye.Position).Magnitude>24 then s.eye.Position=to end
end
function Battlefield.leave(s)
    if not s.eye then return end
    if s.player.Parent then
        s.player:RemoveReplicationFocus(s.eye)
        local world=model(s.key)
        if world then world:RemovePersistentPlayer(s.player) end
    end
    s.eye:Destroy()
end
return Battlefield
