-- Run from a fresh Play session, Studio client only.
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
task.spawn(function()
 local function check(label)
  local a={}
  for _,k in {"XP","Credits","Materials","Carried","Input","Stored","Status","FieldTier","Tier"} do a[k]=p:GetAttribute(k) end
  print("REG",label,game.HttpService:JSONEncode(a))
 end
 go("Feed")
 task.wait(3.2)
 check("empty")
 for _,crop in p.BiomassField:GetChildren() do
  if crop:IsA("Model") and crop.Parent then go(crop:GetPivot().Position) end
 end
 check("gather")
 p.Interaction:FireServer("Supply",true)
 task.wait(.36)
 go("Feed",true)
 check("rejected")
 go(p.Pads.Supply.Position)
 for i=1,10 do p.Interaction:FireServer("Supply",true) end
 task.wait(.4)
 check("deposit")
 go(p.Pads.Upgrade.Position)
 p.Interaction:FireServer("Upgrade",false,"Field")
 task.wait(.4)
 check("insufficient")
 task.wait(2.4)
 go("Collect",true)
 go("Feed",true)
 task.wait(2.4)
 check("food")
end)
