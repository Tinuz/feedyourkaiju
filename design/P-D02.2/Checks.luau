local a=require(game.ServerScriptService.FeedYourKaijuServer.Defense:Clone())
local s={pos=Vector3.zero,hp=100,units={},sites={},serial=0}
local function tick(t) a.step(s,t,function() end) end
for i,k in {"Light","Heavy"} do
assert(a.spawn(s,k,0)) local e=s.units[i] e.pos=Vector3.xAxis*20
tick(1) assert(e.state=="Aim") s.pos=Vector3.zAxis*15 tick(3) assert(s.hp==100)
s.pos=Vector3.zero tick(9) assert(e.state=="Aim") tick(11) assert(s.hp<100) s.hp=100 s.units={}
end
s.sites={{pos=Vector3.xAxis*10,hx=3,hz=3,hp=10}}
assert(not a.clear(s,Vector3.zero,Vector3.xAxis*20,0)) s.sites[1].hp=0 assert(a.clear(s,Vector3.zero,Vector3.xAxis*20,0))
local L=require(game.ServerScriptService.FeedYourKaijuServer.RaidLoot)
local C=require(game.ReplicatedStorage.FeedYourKaijuShared.RampageConfig)
s.sites={} s.player=Instance.new("Folder") s.bag={} s.drops={} s.dropId=0
s.notify=function() end s.level=5 s.form=C.profile(1,1) s.kills=0
s.onKill=function(e) L.drop(s,e.kind,e.pos) end
assert(a.spawn(s,"Guardian",0))
local e=s.units[3] e.pos=Vector3.xAxis*9 tick(1)
assert(e.damage==22) tick(2) assert(s.hp==78)
a.strike(s,1,Vector3.xAxis) assert(e.hp==280)
e.pos=Vector3.xAxis*20 tick(6) assert(e.damage==30)
s.pos=Vector3.zAxis*16 tick(8) assert(s.hp==78)
s.pos=Vector3.zero
for j=1,5 do a.strike(s,3,Vector3.xAxis) end
assert(s.kills==1 and s.dropId==1)
L.pickup(s,math.huge) assert(not s.bag.Core)
s.pos=e.pos L.pickup(s,math.huge) L.pickup(s,math.huge)
assert(s.bag.Core==1)
L.drop(s,"Tower",s.pos) L.drop(s,"Mill",s.pos) L.drop(s,"Hall",s.pos)
L.pickup(s,math.huge)
local result=L.settle(s,"Extracted")
assert(result.total.Core==1 and result.total.Crystal==1 and result.total.Cell==1 and result.total.Dense==2)
assert(not L.settle(s,"Extracted") and s.player:GetAttribute("CargoCell")==1)
s.player:Destroy()
return "PASS"
