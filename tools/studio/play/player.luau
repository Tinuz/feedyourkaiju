-- Client side of play.py: plays rounds by itself, as the plan at the end says, and tells what happened in the StringValue
-- "Told" of the player. The server side is hook.luau.
local p=game.Players.LocalPlayer
local RS,remote=game:GetService("RunService"),game.ReplicatedStorage.Rampage
local cl=game.ReplicatedStorage.FeedYourKaijuClient
local B=require(cl.Battle)
local shared=game.ReplicatedStorage.FeedYourKaijuShared
local Arena,C=require(shared.AttackWorlds.Arena),require(shared.RampageConfig)
local told=p:FindFirstChild("Told") or Instance.new("StringValue") told.Name="Told" told.Parent=p
local log={} local function say(f,...) table.insert(log,select("#",...)>0 and f:format(...) or f) told.Value=table.concat(log,"\n") end
local seen={}
game:GetService("LogService").MessageOut:Connect(function(m,t) if (t==Enum.MessageType.MessageError or t==Enum.MessageType.MessageWarning) and not seen[m] then seen[m]=true say("! "..m:sub(1,400)) end end)
local over
remote.OnClientEvent:Connect(function(op,id,a) if op=="End" then over=a and a.reason or "?" end end)
local function round(zone,threat,long,quiet)
 over=nil
 local t0=os.clock()
 local old=B.Current
 remote:FireServer("Deploy",0,zone,{threat=threat,fighter="Current"})
 while (B.Current==old or not B.Current.world.Parent) and os.clock()-t0<30 do RS.Heartbeat:Wait() end
 local s=B.Current
 if s==old then say("%s: no round",zone) return end
 local came=os.clock()-t0
 while s.film do RS.Heartbeat:Wait() end
 local n,last,frames,slow,sum,began=0,0,0,0,0,os.clock()
 local peak={foes=0,men=0,cost=0}
 while s.world.Parent and os.clock()-began<long do
  local dt=RS.Heartbeat:Wait()
  if not s.world.Parent then break end
  frames+=1 slow=math.max(slow,dt)
  local k=0 for _ in s.foes do k+=1 end
  peak.foes=math.max(peak.foes,k) peak.men=math.max(peak.men,#s.battle.troops.list) peak.cost=math.max(peak.cost,s.stage.Folder:GetAttribute("Cost") or 0)
  if quiet or os.clock()-last<.09 then continue end last=os.clock()
  local best,far=nil,1e9
  for _,site in s.sites do if site.hp>0 and not (site.guard and s.sites[site.guard].hp>0) then local x,z,d=Arena.nearest(site,s.pos.X,s.pos.Z) if d<far then best,far=Vector3.new(x,0,z),d end end end
  for _,u in s.foes do local d=((u.pos-s.pos)*Vector3.new(1,0,1)).Magnitude if d<far then best,far=u.pos,d end end
  if not best then break end
  local way=(best-s.pos)*Vector3.new(1,0,1) way=way.Magnitude>.1 and way.Unit or C.forward(s.yaw)
  remote:FireServer("Move",s.id,far>10*s.form.Reach and way or way*.02,way)
  local d=math.atan2(way.X,-way.Z)-s.orbit s.orbit+=math.atan2(math.sin(d),math.cos(d))*.05
  n+=1
  if n%4==0 and far<13*s.form.Reach+6 then remote:FireServer("Attack",s.id,({1,3,1,2,1})[n//4%5+1]) end
 end
 local a=s.stage.Folder
 say("%s threat %d: on stage %.1f s, played %.0f s, hp %d, destroyed %d, level %d, over %s | fps %.0f slowest %.0f ms, panic peak %.1f ms | people thrown %s, crashes %s | foes %d soldiers %d thrown %d, pool %d",
  zone,threat,came,os.clock()-began,s.hp,s.dead,s.level,tostring(over),frames/(os.clock()-began),slow*1000,peak.cost,tostring(a:GetAttribute("Thrown")),tostring(a:GetAttribute("Crashes")),peak.foes,peak.men,s.battle.troops.thrown,s.battle.pool.peak)
 remote:FireServer("FxQuiet",0,true) task.wait(1.4)
 if not over then remote:FireServer("Return",s.id) local t=os.clock() while not over and os.clock()-t<7 do RS.Heartbeat:Wait() end end
 remote:FireServer("FxQuiet",0,false)
 task.wait(1)
 local cam=workspace.CurrentCamera
 say("  home: %s, camera %s, stage folder left %s, gravity %.0f, origin %s, results %s, light %s sky %s",tostring(over),cam.CameraType.Name,tostring(workspace:FindFirstChild("Raid")~=nil),workspace.Gravity,tostring(C.Origin),tostring(p.PlayerGui.RampageScreen:FindFirstChildWhichIsA("Frame").Visible),tostring(game.Lighting.ClockTime),tostring(game.Lighting:FindFirstChildOfClass("Sky")))
end
local function foes(list) remote:FireServer("FxFoes",0,list) task.wait(.3) end
local function body(name,hp) remote:FireServer("FxBody",0,name,hp) task.wait(.4) end
remote:FireServer("FxOpen",0,true) task.wait(.4)
SCALE
PLAN
remote:FireServer("FxOpen",0,false)
say("DONE")
