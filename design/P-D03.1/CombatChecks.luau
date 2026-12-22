local src=game.ServerScriptService.FeedYourKaijuServer
local shared=game.ReplicatedStorage.FeedYourKaijuShared
local Z=require(shared.Zones)
local D=require(src.Destruction)
local L=require(src.RaidLoot)
local A=require(src.Defense)
local P=require(shared.Progression)
local s={zone=Z.Town,sites={},dead=0,level=5,profile={data={}},ticket="session_1",bag={Scrap=2,Module=1},player=Instance.new("Folder")}
D.populate(s)
assert(D.hit(s,s.sites[3],500,Vector3.zero).shield==1 and s.sites[3].hp==330)
D.hit(s,s.sites[1],500,Vector3.zero)
assert(D.hit(s,s.sites[3],500,Vector3.zero).hp==0)
assert(L.settle(s,"Defeated").total.Scrap==2)
s.settled=false
assert(not L.settle(s,"Extracted") and s.player:GetAttribute("CargoModule")==1)
s.ticket="session_2"
assert(L.settle(s,"Extracted").total.Scrap==4 and not L.settle(s,"Extracted"))
s.player:Destroy()
s.units={} s.serial=0 s.pos=Vector3.zero s.form=P.stats(2400,4)
s.notify=function() end s.sites={}
for i,k in {"Heavy","Relay"} do
 assert(A.spawn(s,k,0))
 s.units[i].pos=Vector3.new(i==1 and 10 or 21,0,0)
end
A.step(s,1,s.notify)
assert(s.units[1].guarded)
A.strike(s,1,Vector3.xAxis)
local reduced=116-s.units[1].hp
s.units[2]=nil
A.step(s,1.1,s.notify)
A.strike(s,1,Vector3.xAxis)
assert(not s.units[1].guarded and 116-s.units[1].hp>2*reduced)
local F=require(shared.FeedingConfig)
local proc=require(src.Processor)
local plot=workspace.ResearchPlot:Clone()
local fake={materials=table.clone(F.Cargo),tier=3,input={},spec=F.machine(3)}
assert(proc.deposit(fake,plot,true)==0 and #fake.input==0)
fake.materials={"Thermal","Mutated","Organic"} fake.tier=1
assert(proc.deposit(fake,plot,true)==1 and fake.input[1].Name=="Organic")
plot:Destroy()
return "PASS protected lab, receipts, relay, processor filters"
