-- Run from Studio Play client once Adult is ready. Set mode to early, defeat or full.
local zone="Village"
local Z=require(game.ReplicatedStorage.FeedYourKaijuShared.Zones)[zone]
local mode="full"
local p=workspace.ResearchPlot
local R=game.ReplicatedStorage.Rampage
local C=require(game.ReplicatedStorage.FeedYourKaijuShared.RampageConfig)
local run=game:GetService("RunService")
assert(run:IsStudio() and run:IsClient())
local m={attacks={0,0,0},levels={0},frames=0,slow=0,peak=0,damage=0,avoided=0,spawned={},picked={},dead=0,kills=0,maxEnemies=0,mode=mode}
local t0=time()
local function now() return time()-t0 end
local function save() p:SetAttribute("RaidTest",game.HttpService:JSONEncode(m)) end
local id,pos,yaw,scale,nextAt,foes,drops,blocked=nil,C.Start,0,1,0,{},{},{}
local frame=run.RenderStepped:Connect(function(dt)
 if not id or m.result then return end
 m.frames+=1
 if dt>.03334 then m.slow+=1 end
 local w=workspace:FindFirstChild("VillageRampage")
 if w and w:FindFirstChild("Debris") then m.peak=math.max(m.peak,#w.Debris:GetChildren()) end
 if m.frames%30==0 then m.instances=math.max(m.instances or 0,game.Stats.InstanceCount)
 m.physics=math.max(m.physics or 0,game.Stats.MovingPrimitivesCount)
 m.net=math.max(m.net or 0,game.Stats.DataReceiveKbps)
 m.memory=math.max(m.memory or 0,game.Stats:GetTotalMemoryUsageMb()) end
end)
local sub=R.OnClientEvent:Connect(function(op,r,a,b,c,d)
 if op=="Begin" then
  m.zone=zone
  id=r scale=C.profile(a,b).Reach t0=time() m.hp=c m.scale=b m.xp=p:GetAttribute("XP")
 elseif id~=r then return
 elseif op=="Pose" then pos=a yaw=b
 elseif op=="Level" then m.levels[a]=now()
 elseif op=="Defense" then
  foes=a m.maxEnemies=math.max(m.maxEnemies,#a)
  m.seen=m.seen or {}
  for _,e in a do m.seen[e.kind]=true end
  if #a>0 then m.enemy=m.enemy or now() end
  for _,e in a do if e.kind=="Guardian" then m.boss=m.boss or now() end end
 elseif op=="Shot" then
  m.damage+=c
  if c==0 then m.avoided+=1 end
 elseif op=="Attack" then
  m.attacks[a]+=1 nextAt=now()+C.Attacks[a].Duration+.04 blocked[a]=now()+C.Attacks[a].Cool+.03
 elseif op=="Strike" and b==0 then
  m.kills+=1
  for _,e in foes do if e.id==a and e.kind=="Guardian" then m.bossEnd=now() end end
 elseif op=="Impact" then
  m.dead=c if c>0 then m.first=m.first or now() end
 elseif op=="Drop" then
  drops[a]=c m.loot=m.loot or now() m.spawned[b]=(m.spawned[b] or 0)+1
 elseif op=="Pickup" then
  drops[a]=nil m.collected=m.collected or now() m.picked[b]=c
 elseif op=="End" then m.result=a m.duration=now()
 end
 if op~="Pose" then save() end
end)
task.spawn(function()
 R:FireServer("Deploy",0,zone)
 repeat task.wait(.08) until id or now()>5
 while id and not m.result and now()<190 do
  local near,dist,kind=nil,1e4,""
  local function choose(q,k)
   local delta=q-pos
   if delta.Magnitude<dist then near=delta.Magnitude>.01 and delta.Unit or C.forward(yaw) dist=delta.Magnitude kind=k end
  end
  for _,q in drops do choose(q,"drop") end
  if dist>28 then
   for _,e in foes do choose(e.pos,"enemy") end
   if dist>35 then
    for i,b in Z.Sites do
     local model=workspace.VillageRampage[b[1]..i]
     if (not b[4] or workspace.VillageRampage[Z.Sites[b[4]][1]..b[4]]:GetAttribute("Health")==0) and model:GetAttribute("Health")>0 then choose(Vector3.new(b[2],0,b[3]),"building") end
    end
   end
  end
  if (mode=="early" and m.collected and m.dead>=3) or now()>155 or (not near and now()>20 and m.dead==#Z.Sites) then
   R:FireServer("Move",id,Vector3.zero)
   R:FireServer("Return",id)
  elseif mode=="defeat" and m.collected and m.enemy then
   R:FireServer("Move",id,Vector3.zero)
  elseif near then
   local dir=dist>9*scale and near or Vector3.zero
   if kind=="drop" then dir=near end
   for _,e in foes do
    if e.state=="Aim" and (pos-e.target).Magnitude<e.radius+1 then dir=Vector3.new(-near.Z,0,near.X) end
   end
   R:FireServer("Move",id,dir,near)
   if now()>nextAt and C.forward(yaw):Dot(near)>.94 and (kind~="drop" or dist>12) then
    local k=if dist<16*scale and now()>(blocked[2] or 0) and kind=="building" then 2 elseif now()>(blocked[3] or 0) then 3 elseif dist<15*scale then 1 elseif dist<21*scale and now()>(blocked[2] or 0) then 2 else nil
    if k then R:FireServer("Attack",id,k) nextAt=now()+.15 end
   end
  end
  task.wait(.07)
 end
 frame:Disconnect() sub:Disconnect() save()
end)
