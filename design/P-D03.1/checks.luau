local src=game.ServerScriptService.FeedYourKaijuServer
local Profile=require(src.Profile)
local F=require(game.ReplicatedStorage.FeedYourKaijuShared.FeedingConfig)
local P=require(game.ReplicatedStorage.FeedYourKaijuShared.Progression)
local d=Profile.normalize({version=2,xp=3250,field=2,tier=2,credits=85,cargo={Dense=3,Core=1},input={"Organic","Crystal"},job={input="Cell"},stock={"Raw","Titan"},bag={"DenseMeal","Energized","Mutagen"}})
for i=1,3 do d=Profile.normalize(d) end
assert(d.stage==4 and d.xp==3250 and d.cargo.Core==2 and d.cargo.Scrap==4 and d.cargo.Cell==2 and d.cargo.Module==2 and #d.stock==1 and #d.bag==0)
assert(not pcall(Profile.normalize,{version=4,xp=0}))
assert(not pcall(Profile.normalize,{version=3,xp=0}))
for _,k in F.Cargo do for t=1,3 do assert(not F.recipe(k,t)) end end
for t,r in F.Fields do assert(F.recipe(r.Name,t) and not F.recipe(r.Name,t-1)) end
for _,xp in {0,480,1700,2399,2400,3200,5000} do
 local f=P.stats(xp,F.stage(xp))
 assert(f.Category==(xp>=2400 and 2 or 1))
 assert(f.Next>xp and P.threshold(f.Level)<=xp)
end
assert(P.stats(5000,4).HP>P.stats(3200,4).HP and P.stats(5000,4).Scale==P.stats(3200,4).Scale)
local m={value=d}
function m:UpdateAsync(_,fn)
 if self.fail then self.fail=false error("injected save fault") end
 local updated=fn(self.value)
 if updated then self.value=updated end
 return updated
end
local p={UserId=9,SetAttribute=function(self,k,v) self[k]=v end,GetAttribute=function(self,k) return self[k] end}
local s=assert(Profile.open(p,m))
assert(not Profile.open(p,m))
s.xp+=10
m.fail=true
assert(Profile.save(s,false) and m.value.xp==3260)
assert(Profile.save(s,true))
local new=assert(Profile.open(p,m))
local stale=table.clone(s)
stale.closed=false
stale.xp=8888
assert(not Profile.save(stale,false) and m.value.xp==3260)
assert(not Profile.open(p,m))
new.bite="Enhanced"
new.job={input="Organic"}
assert(Profile.save(new,true))
local recovered=assert(Profile.open(p,m))
assert(recovered.bag[1]=="Enhanced" and recovered.data.input[1]=="Organic")
assert(new.xp==3260)
return "PASS migration, recipes, CAT, cap, retry, lease, reload"
