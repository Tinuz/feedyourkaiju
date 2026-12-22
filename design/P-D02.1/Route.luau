-- Run once from the Studio Play client at the lab.
local evolved=true -- Set false to test the Adult reference.
local R=game.ReplicatedStorage.Rampage
local C=require(game.ReplicatedStorage.FeedYourKaijuShared.RampageConfig)
local Run=game:GetService("RunService")
assert(Run:IsStudio() and Run:IsClient())
local pl=game.Players.LocalPlayer
local p=workspace.ResearchPlot
local pos,angle,id
local total={attacks={0,0,0},kills=0,frames={},classes={},intervals=0,multi=0,maxGroup=0}
local phase="loading"
local t0=time()
local last,nextTime=0,0
local blocked={}
local first={}
local function now() return time()-t0 end
local function publish() p:SetAttribute("Benchmark",game.HttpService:JSONEncode(total)) end
local function startPhase(name)
 phase=name
 total.frames[name]={count=0,duration=0,slow=0,peak=0,mem=0}
end
local frames=Run.RenderStepped:Connect(function(dt)
 local f=total.frames[phase]
 local w=workspace:FindFirstChild("VillageRampage")
 if not f or not w then return end
 f.count+=1
 f.duration+=dt
 if dt>.03334 then f.slow+=1 end
 f.peak=math.max(f.peak,#w.Debris:GetChildren())
 if f.count%30==1 then f.mem=math.max(f.mem,game.Stats:GetTotalMemoryUsageMb()) end
end)
local sub=R.OnClientEvent:Connect(function(op,r,a,b,c,d)
 if op=="Begin" and evolved and a==1 then task.delay(.8,function() R:FireServer("Switch",r) end) return end
 if op=="Begin" then id=r pos=C.Start angle=0 t0=time() return end
 if id~=r then return end
 if op=="Pose" then
  pos=a angle=b
  if (pos-C.Start).Magnitude>.2 and not total.move then total.move=now() end
 elseif op=="Attack" then
  total.attacks[a]+=1
  if last>0 then total.intervals+=now()-last end
  last=now()
  total.attack=total.attack or last
  nextTime=last+C.Attacks[a].Duration+.04
  blocked[a]=last+C.Attacks[a].Cool+.025
 elseif op=="Impact" then
  total.maxGroup=math.max(total.maxGroup,#b)
  if #b>1 then total.multi+=1 end
  total.kills=c
  for _,hit in b do
   local kind=C.Sites[hit.id][1]
   first[hit.id]=first[hit.id] or last
   if hit.hp==0 then
    total.first=total.first or now()
    total.classes[kind]=total.classes[kind] or {}
    table.insert(total.classes[kind],now()-first[hit.id])
   end
  end
  if c==#C.Sites then total.clear=now() end
  publish()
 end
end)
task.spawn(function()
 R:FireServer("Deploy",0)
 repeat task.wait(.05) until id
 startPhase("before")
 task.wait(3)
 startPhase("during")
 local w=workspace.VillageRampage
 while total.kills<#C.Sites and now()<145 do
  local near,dist=nil,1000
  for i,b in C.Sites do
   local model=w[b[1]..i]
   local delta=Vector3.new(b[2],0,b[3])-pos
   if model:GetAttribute("Health")>0 and delta.Magnitude<dist then near=delta.Unit dist=delta.Magnitude end
  end
  if not near then break end
  local dir=C.forward(angle)
  R:FireServer("Move",id,dist>11 and near or Vector3.zero,near)
  if now()>nextTime and dir:Dot(near)>.93 then
   local k=if dist<16 and now()>(blocked[2] or 0) then 2 elseif now()>(blocked[3] or 0) then 3 elseif dist<15 then 1 else nil
   if k then R:FireServer("Attack",id,k) nextTime=now()+.15 end
  end
  task.wait(.07)
 end
 R:FireServer("Move",id,Vector3.zero)
 phase="settle"
 task.wait(2)
 startPhase("after")
 task.wait(3)
 frames:Disconnect() sub:Disconnect()
 total.done=true publish()
end)
