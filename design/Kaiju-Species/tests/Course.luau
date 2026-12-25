-- OUT OF USE: belongs to the village from before the five attack worlds. Now: tools/studio/play.py "scale(...)".
-- Test tool, never part of the game: turns the Village of this one playtest into the course for the scale tests. Run it on the
-- server and on the client, because both keep their own copy of the zones. workspace attribute Course:
--   gate    S2 and S6: a gate of 40 by 50, and behind it a wall with a fixed opening of 18
--   street  S3 and S4: a street of 45 with a corner of 90 degrees into another street of 45
--   real    the village again
local sh=game.ReplicatedStorage.FeedYourKaijuShared local RC,Z=require(sh.RampageConfig),require(sh.Zones) local V=Z.Village
_G.old=_G.old or {Sites=V.Sites,Levels=V.Levels,Reserve=V.Reserve} V.Sites,V.Levels,V.Reserve=_G.old.Sites,_G.old.Levels,_G.old.Reserve
local which=workspace:GetAttribute("Course") or "gate" local function W(n,w,d,h) RC.Classes[n]={1e6,w,d,h,wall=true} end
if which~="real" then V.Levels={{0,"Test",1,0,{"Light"}}} V.Reserve={At=1e9,Group={"Light"}} end
if which=="gate" then W("WPost",20,8,50) W("WLong",85,8,14) V.Sites={{"WPost",-30,36},{"WPost",30,36},{"WLong",-51.5,-24},{"WLong",51.5,-24},{"Car",-9,58},{"Lamp",16,50}} end
if which=="street" then W("WSide",20,100,14) W("WTop",150,16,14) W("WLow",70,20,14)
 -- a street of 45 along z with x from -22.5 to 22.5, and a corner of 90 degrees into a street of 45 along x
 V.Sites={{"WSide",-32.5,45},{"WSide",32.5,45},{"WSide",-32.5,-40},{"WTop",10,-58},{"WLow",67.5,5},{"Car",15,30},{"Lamp",-20,20}} RC.Classes.WSide[3]=100 RC.Classes.WTop={1e6,130,16,14,wall=true} end
return which.." "..#V.Sites
