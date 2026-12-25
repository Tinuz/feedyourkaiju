#!/usr/bin/env python3
"""Real raids against a relay and a mech, sent by the real server, with the largest and a small body. Measures whether every
time the launcher aims gives one salvo, whether rockets and animations land with the shot, whether soldiers are thrown and
whether destroyed enemies stay gone.
battle.py uses messages of its own; this shows that the effects also follow the timing of the server. About a minute.

  In Edit, before play start: workspace:SetAttribute("ProgressTest", "a new name")      so no save is touched
  python3 tools/studio/studio.py play start
  python3 tools/studio/raid.py
  Afterwards: play stop, and set ProgressTest back to nil.
  Other places: PLANS='{"Voltide 2 1.185","Light,Heavy,Guardian",12,60,"NovaPrime"}' python3 tools/studio/raid.py
"""
import os, sys, time
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import studio

# body and scale, who comes, seconds it stands still, longest time. After standing still it walks up, takes punches and fights back.
PLANS = os.environ.get("PLANS") or '{"Voltide 2 1.164","Relay,Heavy,Guardian",16,58,"Town"},{"Mantyx 1 .63","Light,Guardian",9,40,"Village"}'
HOOK = r'''
if not workspace:GetAttribute("ProgressTest") then return "Error: set the workspace attribute ProgressTest first, or this plays on the normal test save" end
local srv=game.ServerScriptService.FeedYourKaijuServer
local A,Dyn=require(srv.Defense),require(srv.Dynasty)
local RC=require(game.ReplicatedStorage.FeedYourKaijuShared.RampageConfig)
local p=game.Players:GetPlayers()[1]
local old,oldf=A.escalate,Dyn.fighter
-- The town is open for this session only; the save behind it is the empty one of the test.
local prof repeat task.wait(.2) prof=require(srv.Profile).active[p] until prof
prof.town=true for k in prof.threat do prof.threat[k]=5 end
local seen={}
Dyn.fighter=function(prof,pick)
 local b=p:GetAttribute("FxBody") if not b or not pick then return oldf(prof,pick) end
 local sp,i,k=b:match("(%a+) (%d) ([%d%.]+)") i,k=tonumber(i),tonumber(k)
 local f=RC.profile(i,k,sp) f.HP,f.Resist,f.Level,f.Score,f.Access,f.Next=4000,.1,1,0,1,1
 return f,"Tide/Wild",i,"Current",sp
end
A.escalate=function(s,t)
 if not seen[s] then seen[s]=true s.level=5 s.pending=string.split(p:GetAttribute("FxFoes"),",") s.nextSpawn=0 end
 local h=p:GetAttribute("FxHP") if h then s.hp=h p:SetAttribute("FxHP",nil) end
 return old(s,t)
end
return "hooked"
'''
EAR = r'''
game.ReplicatedStorage.Rampage.OnServerEvent:Connect(function(p,op,_,a,b)
 if op=="FxSet" then p:SetAttribute("FxBody",a) p:SetAttribute("FxFoes",b) elseif op=="FxHP" then p:SetAttribute("FxHP",a) end
end)'''
DRIVE = r'''
local p=game.Players.LocalPlayer
local B=require(game.ReplicatedStorage.FeedYourKaijuClient.Battle)
local RC=require(game.ReplicatedStorage.FeedYourKaijuShared.RampageConfig)
p:SetAttribute("RaidFilm",false)
local RS,remote=game:GetService("RunService"),game.ReplicatedStorage.Rampage
local box=Instance.new("StringValue") box.Name="FxLog" box.Parent=p
local log,errs={},{} local function say(f,...) table.insert(log,f:format(...)) box.Value=table.concat(log,"\n") end
game:GetService("LogService").MessageOut:Connect(function(m,t) if t==Enum.MessageType.MessageError then table.insert(errs,m) end end)
local r={}
local ends={}
local blows,men,thrown,top={},0,0,0
local gaps,aims,salvos,fists,last,back,gone,kinds={}, 0,0,0,{},0,{}, {}
remote.OnClientEvent:Connect(function(op,id,a,b,c,d)
 if op=="Begin" then r={id=id,units={}} gone={} last={} elseif id==r.id then
  if op=="Pose" then r.pos=a elseif op=="End" then r.over=a and a.reason or "?"
  elseif op=="Defense" then r.units,r.hp=a,b for _,e in a do if gone[e.id] then back+=1 end
    local was=last[e.id] last[e.id]=last[e.id] or {} if e.state=="Aim" and last[e.id].state~="Aim" then if e.kind=="Guardian" and e.radius<9 then fists+=1 end local u=B.Current.foes[e.id] if u and u.arms.Style=="Rockets" then aims+=1 end end last[e.id].state=e.state end
  elseif op=="Strike" and b==0 then gone[a]=true kinds["kill"]=(kinds["kill"] or 0)+1
  elseif op=="Shot" then local k=d..(c>0 and " hit" or " miss") kinds[k]=(kinds[k] or 0)+1
   local u=B.Current.foes[a] local act=u and u.army and u.army.act if act then table.insert(blows,u.army.player.Time-u.army.clips[act].Hit) end
   local w=last[a] if w and w.lands then table.insert(gaps,B.Current.battle.now-w.lands) w.lands=nil end end end end)
RS.RenderStepped:Connect(function() if r.over or not B.Current then return end
 men=math.max(men,#B.Current.battle.troops.list)
 for _,m in B.Current.battle.troops.list do if m.state=="Down" and m.m.Parent then top=math.max(top,m.m.Rig.Hips.Position.Y-RC.Origin.Y) end end
 for id,u in B.Current.foes do local w=last[id] if w and u.salvo and u.salvo~=w.salvo then w.salvo=u.salvo salvos+=1 w.lands=u.salvo[1].lands end end end)
for _,plan in {PLANS} do
 local body,foes,still,long,zone=table.unpack(plan)
 p:SetAttribute("FxBody",nil) remote:FireServer("FxSet",0,body,foes) task.wait(.4)
 r={} remote:FireServer("Deploy",0,zone,{threat=1,fighter="Current"})
 local t0=os.clock() while not r.pos and os.clock()-t0<30 do task.wait() end t0=os.clock()
 if not r.pos then say("%s: no raid",body) continue end
 local n=0
 while os.clock()-t0<long and not r.over do
  local boss=false for _,e in r.units do boss=boss or e.kind=="Guardian" end
  local at,near=nil,1e9 for _,e in r.units do local d=(e.pos-r.pos).Magnitude if (e.kind=="Guardian" or not boss or os.clock()-t0<still) and d<near then near,at=d,e.pos end end
  local dir=at and (at-r.pos)*Vector3.new(1,0,1) or Vector3.zero dir=dir.Magnitude>.1 and dir.Unit or Vector3.zero
  local go=os.clock()-t0>still
  remote:FireServer("Move",r.id,(go and near>11) and dir or dir*.02,dir)
  -- first take some punches, then fight back
  if os.clock()-t0>still+8 then n+=1 if n%4==0 then remote:FireServer("Attack",r.id,({1,3,1,2})[n//4%4+1]) end end
  if at==nil and os.clock()-t0>still+3 then break end
  task.wait(.08)
 end
 say("%s: %.0f s, hp %s, over %s, enemies left %d",body,os.clock()-t0,tostring(r.hp),tostring(r.over),#r.units)
 thrown+=B.Current.battle.troops.thrown
 remote:FireServer("FxHP",0,300) task.wait(2.5) local pl=B.Current.battle.sound.played
 local list={} for k,x in pl do table.insert(list,k.." "..x) end table.sort(list) say("  sounds: %s",table.concat(list,", "))
 -- the town ends by defeat, the village by going home with the loot
 if zone=="Town" then remote:FireServer("FxHP",0,0) task.wait(1.5) else
  for _=1,3 do if r.over then break end remote:FireServer("Return",r.id) local t=os.clock() while not r.over and os.clock()-t<5 do task.wait() end end task.wait(1) end
 ends[zone]=r.over
 say("  afterwards: over %s, camera %s, world left %s",tostring(r.over),workspace.CurrentCamera.CameraType.Name,tostring(workspace:FindFirstChild("Raid")~=nil))
end
local ks={} for k,x in kinds do table.insert(ks,k.." "..x) end table.sort(ks)
table.sort(gaps) local g={} for _,x in gaps do table.insert(g,("%.2f"):format(x)) end
say("shots: %s\nrockets: %d aims, %d salvos. Fist: %d aims\nfirst rocket due before (+) or after (-) the shot: %s\nsoldiers at once: %d, thrown: %d\ndead enemies that came back: %d\nerrors %d %s",table.concat(ks,", "),aims,salvos,fists,table.concat(g," "),men,thrown,back,#errs,table.concat(errs," | "):sub(1,400))
local far=0 for _,x in gaps do far=math.max(far,math.abs(x)) end
local function check(ok,text) say("%s %s",ok and "PASS" or "FAIL",text) end
check(aims>0 and salvos==aims,"one salvo for every time the launcher aims")
local late=0 for _,x in blows do late=math.max(late,math.abs(x)) end
check(#blows>0 and late<=.16,("the blow of the animation falls on the shot: %d blows, at most %.2f s apart"):format(#blows,late))
check(men>0 and thrown>0 and top>3,("soldiers get out, are thrown and fly: highest %.1f"):format(top)) check(#gaps>0 and far<=.12,"rockets arrive with the shot")
check(back==0,"a destroyed enemy stays gone") check(ends.Town=="Defeated" and ends.Village=="Extracted",("one raid ends by defeat, one by going home: %s, %s"):format(tostring(ends.Town),tostring(ends.Village))) check(#errs==0,"no errors")
say("DONE")
'''


def main():
    s = studio.Studio(True)
    try:
        hooked = s.game(HOOK, "Server")
        if "hooked" not in hooked: raise SystemExit(hooked)
        s.lua('local x=Instance.new("Script") x.Source=%s x.Parent=game.ServerScriptService task.wait(.2)' % studio.quote(EAR), "Server")
        s.lua('local x=Instance.new("LocalScript") x.Source=%s x.Parent=game.Players.LocalPlayer.PlayerScripts task.wait(.1)'
              % studio.quote(DRIVE.replace("PLANS", PLANS)), "Client")
        t, log = time.time(), ""
        while time.time() - t < 170 and "DONE" not in log:
            time.sleep(2)
            log = s.game('local b=game.Players.LocalPlayer:FindFirstChild("FxLog") return b and b.Value or ""', "Client")
        print(log)
        raise SystemExit(1 if "FAIL " in log or "DONE" not in log else 0)
    finally:
        s.p.terminate()


if __name__ == "__main__":
    if len(sys.argv) > 1: raise SystemExit(__doc__)
    main()
