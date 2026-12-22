-- Run from a fresh Play session in the Studio client only. Outside the Rojo tree.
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
local stats={events={},seconds={},batches={},actions={},quality={},splits={}}
local start=time()
local last=start
local mode="Travel"
local function record(nextMode)
 local t=time()
 stats.seconds[mode]=(stats.seconds[mode] or 0)+t-last
 last=t mode=nextMode
 stats.total=t-start stats.xp=get("XP")
 p:SetAttribute("RunData",game.HttpService:JSONEncode(stats))
end
local function mark(k)
 if stats.events[k] then return end
 stats.events[k]=time()-start
 stats.splits[k]=get("XP")
end
local function count(k,n)
 if n<1 then return end
 stats.actions[k]=(stats.actions[k] or 0)+1
 if n>1 then stats.batches[k]=(stats.batches[k] or 0)+1 end
end
local connections={}
local function watch(k,fn)
 table.insert(connections,p:GetAttributeChangedSignal(k):Connect(fn))
end
watch("Materials",function() if get("Materials")>0 then mark("Plant") end end)
watch("Mutated",function() if get("Mutated")>0 then mark("Mutated") end end)
watch("Stored",function() if get("Stored")>0 then mark("Product") end end)
watch("Input",function() if get("Input")>0 then mark("Deposit") end end)
watch("XP",function()
 mark("Bite")
 if get("XP")>=480 then mark("Adult") end
 if get("XP")>=1700 then mark("Evolved") end
end)
table.insert(connections,p.Interaction.OnClientEvent:Connect(function(k,f)
 if k=="Reward" then mark(f) stats.quality[f]=(stats.quality[f] or 0)+1 end
end))
local function gather()
 record("Gather")
 for i=1,10 do
  if get("Materials")>=10 then break end
  local a,d=nil,1000
  for _,o in p.BiomassField:GetChildren() do if o:IsA("Model") then
   local r=(pl.Character:GetPivot().Position-o:GetPivot().Position).Magnitude
   if r<d then a=o d=r end
  end end
  if not a then break end
  go(a:GetPivot().Position)
 end
end
task.spawn(function()
 go("Feed") mark("Hatched")
 while time()-start<600 and get("XP")<1710 do
  record("Travel")
  local before=get("Credits")
  local nextBuy=if get("FieldTier")==1 and before>=90 then "Field" elseif not get("Speed") and before>=100 then "Speed" elseif get("Tier")==1 and before>=300 then "Industrial" elseif get("Tier")==2 and not get("Storage") and before>=75 then "Storage" else nil
  if nextBuy then
   go(p.Pads.Upgrade.Position)
   p.Interaction:FireServer("Upgrade",false,nextBuy)
   task.wait(.36)
   if get("Credits")<before then mark(nextBuy) end
  end
  if get("Materials")<5 and get("Input")<=7 then gather() end
  if get("Materials")>0 and get("Input")<=9 then
   record("Supply")
   local n=get("Materials")
   go("Supply",true)
   count("Supply",n-get("Materials"))
  end
  if get("Stored")>0 then
   record("Output")
   local n=get("Carried")
   go("Collect",true)
   count("Output",get("Carried")-n)
  end
  if get("Carried")>0 then
   record("Travel")
   go(p.Pads.Feed.Position)
   record("Feed")
   local n=get("Carried")
   p.Interaction:FireServer("Feed",true)
   task.wait(.22)
   while get("Busy") do task.wait(.05) end
   count("Feed",n-get("Carried"))
  else
   record("Wait")
   task.wait(.25)
  end
  record("Travel")
 end
 task.wait(.1) record("Done")
 for _,c in connections do c:Disconnect() end
 print("PD12",p:GetAttribute("RunData"))
end)
