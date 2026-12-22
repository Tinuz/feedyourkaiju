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
local m={before=get("XP"),products={},fed={}}
local function save() p:SetAttribute("FoodTest",game.HttpService:JSONEncode(m)) end
local t=time()
local conn=p.Stock.ChildAdded:Connect(function(q) table.insert(m.products,{q.Name,time()-t}) save() end)
local c=p.Interaction.OnClientEvent:Connect(function(k,f)
 if k=="Reward" then table.insert(m.fed,f) save() end
end)
task.spawn(function()
 go("Supply",true)
 m.load=time()-t-.26
 task.wait(.5)
 for i=1,5 do
  while get("Status")=="Processing" and time()-t<65 do task.wait(.1) end
  if get("Stored")>0 then go("Collect",true) end
  if get("Carried")>0 then go("Feed",true) end
  while get("Busy") do task.wait(.1) end
  if get("Stored")==0 and get("Input")==0 and get("Status")~="Processing" then break end
 end
 m.after=get("XP")
 m.duration=time()-t
 save() conn:Disconnect() c:Disconnect()
end)
