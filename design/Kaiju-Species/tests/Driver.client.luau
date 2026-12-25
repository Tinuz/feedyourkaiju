-- OUT OF USE: belongs to the village from before the five attack worlds. Now: tools/studio/play.py "scale(...)".
-- Test tool, never part of the game: put it in PlayerScripts of a running playtest. Drives the own Kaiju over the course of
-- Course.luau and measures how deep a visible part stands in a standing wall (corners of its box, so slightly too much).
-- aimX and aimZ are a direction of length 1; without them the Kaiju looks where it walks.
-- Attribute DRV on the player starts a plan, DRVlog gets the answer:
--   course:name,dirX,dirZ,aimX,aimZ,seconds,untilX,untilZ;name,...    stop:    attack:1,2,3
local p=game.Players.LocalPlayer local sh=game.ReplicatedStorage.FeedYourKaijuShared
local RC,Z=require(sh.RampageConfig),require(sh.Zones) local remote=game.ReplicatedStorage.Rampage local Run=game:GetService("RunService")
local r
remote.OnClientEvent:Connect(function(op,id,a,b,c,d,e,f,sp)
 if op=="Begin" then r={id=id,pos=RC.Start,yaw=0,hp=c,max=c,start=os.clock(),index=a,scale=b,sp=sp,form=RC.profile(a,b,sp),zone=Z[d],drops={},units={},hits=0,dead=0}
 elseif r and id==r.id then
  if op=="Pose" then r.pos,r.yaw=a,b elseif op=="Defense" then r.units,r.hp=a,b elseif op=="Drop" then r.drops[a]=c elseif op=="Pickup" then r.drops[a]=nil r.picked=(r.picked or 0)+1
  elseif op=="Impact" then r.hits+=#b r.dead=c elseif op=="End" then r.result=a end end end)
-- how deep a visible part stands in a standing wall, measured on the corners of its box
local function deep()
 local world=workspace:FindFirstChild("VillageRampage") local actor=world and world:FindFirstChild("Pilot") if not actor then return 0 end
 local worst,who=0,"" for _,part in actor:GetDescendants() do if part:IsA("MeshPart") and part.Transparency<1 then
  local half=part.Size/2 for x=-1,1,2 do for y=-1,1,2 do for z=-1,1,2 do local w=(part.CFrame*(half*Vector3.new(x,y,z)))-RC.Origin
   for _,e in r.zone.Sites do local c=RC.Classes[e[1]] if e[1]=="Wall" or e[1]:sub(1,1)=="W" and c.wall then local d=math.min(c[2]/2-math.abs(w.X-e[2]),c[3]/2-math.abs(w.Z-e[3]),c[4]-w.Y) if d>worst then worst,who=d,part.Name end end end end end end end end
 return worst,who end
_G.drv={get=function() return r end}
local function deploy(zone) r=nil if p:GetAttribute("Deployed") then return end remote:FireServer("Deploy",0,zone,{threat=1,fighter="Current"}) local t=os.clock() while not r and os.clock()-t<5 do task.wait() end return r end
local plans={}
-- each step: name, dirx, dirz, aimx|nil, aimz|nil, seconds, untilx|nil, untilz|nil
function plans.course(text)
 local out={} if not (r and not r.result) then if not deploy("Village") then return "no deploy" end task.wait(.6) end
 for _,line in text:split(";") do local f=line:split(",") local dir=Vector3.new(tonumber(f[2]),0,tonumber(f[3])) local aim=f[4]~="" and Vector3.new(tonumber(f[4]),0,tonumber(f[5])) or nil
  local t0,worst,who,at,from=os.clock(),0,"",nil,r.pos local bx,bz=tonumber(f[7] or ""),tonumber(f[8] or "") local n=0
  while os.clock()-t0<tonumber(f[6]) and not r.result do remote:FireServer("Move",r.id,dir,aim) Run.PostSimulation:Wait() n+=1 local d,w=deep() if d>worst then worst,who,at=d,w,r.pos end
   if bx and math.abs(r.pos.X-bx)<1.5 or bz and math.abs(r.pos.Z-bz)<1.5 then break end end
  table.insert(out,("%-14s %4.1fs from %.0f,%.0f to %.0f,%.0f  deepest %.1f %s%s"):format(f[1],os.clock()-t0,from.X,from.Z,r.pos.X,r.pos.Z,worst,who,at and (" at %.0f,%.0f"):format(at.X,at.Z) or "")) end
 return table.concat(out,"\n") end
function plans.stop() if r and not r.result then local t=os.clock() while not r.result and os.clock()-t<8 do remote:FireServer("Return",r.id) task.wait(.3) end end return r and r.result and r.result.reason or "?" end
function plans.attack(text) local o={} for _,i in text:split(",") do local i=tonumber(i) remote:FireServer("Attack",r.id,i) task.wait(RC.Attacks[i].Duration+.35) end return "hits "..r.hits.." dead "..r.dead end
p:GetAttributeChangedSignal("DRV"):Connect(function() local t=p:GetAttribute("DRV") if not t or t=="" then return end p:SetAttribute("DRVlog","...") p:SetAttribute("DRV","") local k,rest=t:match("^(%w+):?(.*)$") local ok,x=xpcall(function() return plans[k](rest) end,debug.traceback) p:SetAttribute("DRVlog",tostring(x)) end)
p:SetAttribute("DRVready",true)
