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
local function buy(which)
 local key=which=="Field" and "FieldTier" or "Tier"
 go(p.Pads.Upgrade.Position)
 local tier=get(key)
 for _=1,2 do p.Interaction:FireServer("Upgrade",false,which,tier) task.wait(.36) end
 return get(key)
end
task.spawn(function()
 local t=time()
 while pl:GetAttribute("Deployed") do task.wait(.1) end
 local m={start=get("XP")}
 local start=time()
 m.field=buy("Field") m.fieldSeconds=time()-start-.72
 if m.field>=2 then
  for _,o in p.BiomassField:GetChildren() do
   if o:IsA("Model") and o.Name=="Mutated" then go(o:GetPivot().Position) break end
  end
  m.mutated=get("Mutated")
  go("Supply",true)
  m.held=get("Mutated")
  m.processor=buy("Processor") m.pressSeconds=time()-start-.72
 end
 p:SetAttribute("UpgradeData",game.HttpService:JSONEncode(m))
end)
