-- Run from a Studio Play server. All parts stay in a detached model.
assert(game:GetService("RunService"):IsStudio() and game:GetService("RunService"):IsServer())
local server=game.ServerScriptService.FeedYourKaijuServer
local facility=require(server.Facility)
local processor=require(server.Processor)
local C=require(game.ReplicatedStorage.FeedYourKaijuShared.FeedingConfig)
local p=facility.build()
facility.intake(p)
local s={materials={},stock={},input={},spec=C.machine(1,false,false),generator=facility.machine(p,1)}
local remote=Instance.new("RemoteEvent")
local function run()
 processor.refresh(s,p)
 processor.tick(s,p,remote)
 assert(s.job==nil and #s.stock==0 and p:GetAttribute("Status")=="Awaiting resources")
 for i=1,10 do table.insert(s.materials,if i%2==1 then "Organic" else "Mutated") end
 assert(processor.deposit(s,p,true)==10 and processor.deposit(s,p,true)==0)
 processor.tick(s,p,remote)
 assert(s.job.input=="Organic" and #s.input==9)
 s.materials={"Organic","Mutated","Organic","Organic"}
 assert(processor.deposit(s,p,true)==3 and #s.materials==1 and #s.input==12)
 local function untilStock(n)
  local timeout=time()+40
  while #s.stock<n do
   processor.tick(s,p,remote)
   assert(time()<timeout)
   task.wait(.04)
  end
 end
 untilStock(10)
 assert(not s.job and #s.input==3 and p:GetAttribute("Status")=="Output full")
 for i=1,10 do assert(s.stock[i].Name==(i%2==1 and "Raw" or "Enhanced")) end
 for i=1,20 do processor.tick(s,p,remote) end
 assert(#s.input==3 and #s.stock==10 and not s.job)
 table.remove(s.stock):Destroy()
 processor.tick(s,p,remote)
 assert(#s.input==2 and s.job.input=="Organic")
 s.spec=C.machine(2,true,true)
 s.generator=facility.machine(p,2)
 processor.refresh(s,p)
 assert(#s.input==2 and #s.stock==9 and s.job.output=="Raw")
 untilStock(12)
 assert(#s.input==0 and not s.job and #s.stock==12 and p:GetAttribute("Status")=="Awaiting resources")
 return "PASS 13 input / 1 collected + 12 stored"
end
task.spawn(function()
 local ok,msg=pcall(run)
 print("PROCESSOR_TEST",ok,msg)
 p:Destroy() remote:Destroy()
end)
