-- Studio Client command bar only. Outside the Rojo tree.
-- Run once after spawning on a fresh plot. Uses ordinary movement and requests.
assert(game:GetService("RunService"):IsStudio() and game:GetService("RunService"):IsClient())
assert(workspace.ResearchPlot:GetAttribute("Stage")==1)
local pl=game.Players.LocalPlayer local p=workspace.ResearchPlot
local function go(k,b)
 local dest=typeof(k)=="string" and p.Pads[k].Position or k
 local char=pl.Character
 char.Humanoid:MoveTo(dest)
 local start=time()
 repeat task.wait(.06) until (char:GetPivot().Position-dest).Magnitude<3.65 or time()-start>3
 task.wait(.23)
 if typeof(k)=="string" then p.Interaction:FireServer(k,b or false) task.wait(.26) end
end
local function get(k) return p:GetAttribute(k) end
local start=time()
local stats={moves=0,states={},events={},times={},total=0}
local mode="Travel"
local last=time()
local function record()
 local t=time()
 stats.times[mode]=(stats.times[mode] or 0)+t-last
 last=t stats.total=t-start
 stats.xp=get("XP") stats.field=get("FromField") stats.belt=get("FromBelt")
 p:SetAttribute("RunData",game.HttpService:JSONEncode(stats))
end
local function mark(k)
 if not stats.events[k] then stats.events[k]=time()-start end
end
local function switch(k) record() mode=k end
local con=p:GetAttributeChangedSignal("Mood"):Connect(function()
 local m=get("Mood") stats.states[m]=(stats.states[m] or 0)+1 stats.moves+=1
end)
local e=p.Interaction.OnClientEvent:Connect(function(k,f)
 if k=="Discovery" then mark(f) end
end)
local x=p:GetAttributeChangedSignal("XP"):Connect(function()
 for _,v in {10,100,480,1700} do if get("XP")>=v then mark(tostring(v)) end end
end)
task.spawn(function()
 go("Feed") mark("Hatched")
 while time()-start<550 and get("XP")<1710 do
  switch("Travel")
  local upgrade=if not get("Speed") and get("Credits")>=100 then "Speed" elseif not get("Storage") and get("Credits")>=75 and get("Speed") then "Storage" elseif get("Tier")==1 and get("Credits")>=300 then "Industrial" else nil
  if upgrade then
    go(p.Pads.Upgrade.Position)
    p.Interaction:FireServer("Upgrade",false,upgrade)
    task.wait(.36)
    if get(upgrade) or get("Tier")==2 then mark(upgrade) end
  end
  if get("Stored")>0 then
    switch("Belt")
    go("Collect",true)
  end
  switch("Gather")
  while get("Carried")<10 do
    local nearest,dist=nil,1000
    for _,a in p.BiomassField:GetChildren() do if a:IsA("Model") then
      local d=(pl.Character:GetPivot().Position-a:GetPivot().Position).Magnitude
      if d<dist then nearest=a dist=d end
    end end
    if not nearest then break end
    go(nearest:GetPivot().Position)
  end
  if get("Carried")>0 then
    switch("Travel")
    go(p.Pads.Feed.Position)
    switch("Feed")
    p.Interaction:FireServer("Feed",true)
    task.wait(.18)
    while get("Busy") do task.wait(.05) end
  else
    switch("Wait")
    task.wait(.2)
  end
  record()
 end
 record() con:Disconnect() x:Disconnect() e:Disconnect()
 print("PD12",p:GetAttribute("RunData"))
end)
