local server=game.ServerScriptService.FeedYourKaijuServer
local C=require(game.ReplicatedStorage.FeedYourKaijuShared.FeedingConfig)
local P=require(server.Processor)
local plot=workspace.ResearchPlot:Clone()
plot.Intake.Buffer:ClearAllChildren()
plot.Stock:ClearAllChildren()
plot.Production:ClearAllChildren()
local s={player=Instance.new("Folder"),materials={},spec=C.machine(1,true,false),input={},stock={},generator=require(server.Facility).machine(plot,1)}
for _,k in C.Cargo do s.player:SetAttribute("Cargo"..k,1) end
assert(P.deposit(s,plot,true)==4 and P.deposit(s,plot,true)==0)
task.spawn(function()
 local t=time()
 while #s.stock<4 and time()-t<15 do P.tick(s,plot,plot.Interaction) task.wait(.035) end
 for i,k in C.Cargo do assert(s.stock[i].Name==C.Recipes[k]) end
 print("PD22 recipes PASS",time()-t)
 s.player:Destroy() plot:Destroy()
end)
