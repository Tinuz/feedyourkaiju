local run=game:GetService("RunService")
local t=time()
local m={frames=0,slow=0,peak=0,send=0,memory=0,physics=0}
local c
c=run.Heartbeat:Connect(function(dt)
 m.frames+=1
 if dt>.03334 then m.slow+=1 end
 if m.frames%30==0 then
  m.peak=math.max(m.peak,game.Stats.InstanceCount)
  m.send=math.max(m.send,game.Stats.DataSendKbps)
  m.memory=math.max(m.memory,game.Stats:GetTotalMemoryUsageMb())
  m.physics=math.max(m.physics,game.Stats.MovingPrimitivesCount)
  m.seconds=time()-t
  workspace.ResearchPlot:SetAttribute("Perf",game.HttpService:JSONEncode(m))
  if m.seconds>4 and not game.Players:GetPlayers()[1]:GetAttribute("Deployed") then c:Disconnect() end
 end
end)
