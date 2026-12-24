#!/usr/bin/env python3
"""Real raids against a relay and a mech, sent by the real server, with the largest and a small body. Measures whether every
time the mech aims gives one salvo, whether the rockets arrive with the shot and whether destroyed enemies stay gone.
battle.py uses messages of its own; this shows that the effects also follow the timing of the server. About a minute.

  In Edit, before play start: workspace:SetAttribute("ProgressTest", "a new name")      so no save is touched
  python3 tools/studio/studio.py play start
  python3 tools/studio/raid.py
  Afterwards: play stop, and set ProgressTest back to nil.
"""
import os, sys, time
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import studio

# body and scale, who comes, seconds it stands still, longest time. After standing still it walks up, takes punches and fights back.
PLANS = '{"Voltide 2 1.164","Relay,Guardian",15,62},{"Mantyx 1 .63","Guardian",9,34}'
HOOK = r'''
if not workspace:GetAttribute("ProgressTest") then return "Error: set the workspace attribute ProgressTest first, or this plays on the normal test save" end
local srv=game.ServerScriptService.FeedYourKaijuServer
local A,Dyn=require(srv.Defense),require(srv.Dynasty)
local RC=require(game.ReplicatedStorage.FeedYourKaijuShared.RampageConfig)
local p=game.Players:GetPlayers()[1]
local old,oldf=A.escalate,Dyn.fighter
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
local RS,remote=game:GetService("RunService"),game.ReplicatedStorage.Rampage
local box=Instance.new("StringValue") box.Name="FxLog" box.Parent=p
local log,errs={},{} local function say(f,...) table.insert(log,f:format(...)) box.Value=table.concat(log,"\n") end
game:GetService("LogService").MessageOut:Connect(function(m,t) if t==Enum.MessageType.MessageError then table.insert(errs,m) end end)
local r={}
local gaps,aims,salvos,fists,last,back,gone,kinds={}, 0,0,0,{},0,{}, {}
remote.OnClientEvent:Connect(function(op,id,a,b,c,d)
 if op=="Begin" then r={id=id,units={}} gone={} last={} elseif id==r.id then
  if op=="Pose" then r.pos=a elseif op=="End" then r.over=a and a.reason or "?"
  elseif op=="Defense" then r.units,r.hp=a,b for _,e in a do if gone[e.id] then back+=1 end
    local was=last[e.id] last[e.id]=last[e.id] or {} if e.kind=="Guardian" and e.state=="Aim" and last[e.id].state~="Aim" then if e.radius>9 then aims+=1 else fists+=1 end end last[e.id].state=e.state end
  elseif op=="Strike" and b==0 then gone[a]=true kinds["kill"]=(kinds["kill"] or 0)+1
  elseif op=="Shot" then local k=d..(c>0 and " hit" or " miss") kinds[k]=(kinds[k] or 0)+1
   local w=last[a] if d=="Guardian" and w and w.lands then table.insert(gaps,B.Current.battle.now-w.lands) w.lands=nil end end end end)
RS.RenderStepped:Connect(function() if r.over or not B.Current then return end
 for id,u in B.Current.foes do local w=last[id] if w and u.salvo and u.salvo~=w.salvo then w.salvo=u.salvo salvos+=1 w.lands=u.salvo[1].lands end end end)
for _,plan in {PLANS} do
 local body,foes,still,long=table.unpack(plan)
 p:SetAttribute("FxBody",nil) remote:FireServer("FxSet",0,body,foes) task.wait(.4)
 r={} remote:FireServer("Deploy",0,"Village",{threat=1,fighter="Current"})
 local t0=os.clock() while not r.pos and os.clock()-t0<5 do task.wait() end
 if not r.pos then say("%s: no raid",body) continue end
 local n=0
 while os.clock()-t0<long and not r.over do
  local at,near=nil,1e9 for _,e in r.units do local d=(e.pos-r.pos).Magnitude if (e.kind=="Guardian" or #r.units==1 or os.clock()-t0<still) and d<near then near,at=d,e.pos end end
  local dir=at and (at-r.pos)*Vector3.new(1,0,1) or Vector3.zero dir=dir.Magnitude>.1 and dir.Unit or Vector3.zero
  local go=os.clock()-t0>still
  remote:FireServer("Move",r.id,(go and near>11) and dir or dir*.02,dir)
  -- first take some punches, then fight back
  if os.clock()-t0>still+8 then n+=1 if n%4==0 then remote:FireServer("Attack",r.id,({1,3,1,2})[n//4%4+1]) end end
  if at==nil and os.clock()-t0>still+8 then break end
  task.wait(.08)
 end
 say("%s: %.0f s, hp %s, over %s, enemies left %d",body,os.clock()-t0,tostring(r.hp),tostring(r.over),#r.units)
 remote:FireServer("FxHP",0,300) task.wait(2.5) local pl=B.Current.battle.sound.played
 local list={} for k,x in pl do table.insert(list,k.." "..x) end table.sort(list) say("  sounds: %s",table.concat(list,", "))
 remote:FireServer("FxHP",0,0) task.wait(1.5) say("  after defeat: over %s, camera %s, village left %s",tostring(r.over),workspace.CurrentCamera.CameraType.Name,tostring(workspace:FindFirstChild("VillageRampage")~=nil))
end
local ks={} for k,x in kinds do table.insert(ks,k.." "..x) end table.sort(ks)
table.sort(gaps) local g={} for _,x in gaps do table.insert(g,("%.2f"):format(x)) end
say("shots: %s\nguardian: %d rocket aims, %d salvos, %d fist aims\nfirst rocket due before (+) or after (-) the shot: %s\ndead enemies that came back: %d\nerrors %d %s",table.concat(ks,", "),aims,salvos,fists,table.concat(g," "),back,#errs,table.concat(errs," | "):sub(1,400))
local far=0 for _,x in gaps do far=math.max(far,math.abs(x)) end
local function check(ok,text) say("%s %s",ok and "PASS" or "FAIL",text) end
check(aims>0 and salvos==aims,"one salvo for every time the mech aims") check(#gaps>0 and far<=.12,"rockets arrive with the shot")
check(back==0,"a destroyed enemy stays gone") check(#errs==0,"no errors")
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
