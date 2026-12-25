#!/usr/bin/env python3
"""Pictures of the battle effects from the real game camera, in a running playtest. Nothing is saved and no raid is started:
the server sends the messages of a raid that does not exist, and the clock of the effects stops at the moment you want.

  export STUDIO_ID=...
  python3 tools/studio/studio.py play start
  python3 tools/studio/battle.py FOLDER [scene ...]        without scenes: all of them
  python3 tools/studio/battle.py test                      checks: nothing moves the body, everything is cleared, calm mode, speed
"""
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import studio

# name: body (species, form, scale), zone, enemies (kind, x, z, hp share), what happens, after how many seconds the clock stops
V, E, M = '"Voltide",1,.8', '"Voltide",2,1.16', '"Mantyx",2,1'
SCENES = {
    # Nothing explodes yet: the army as it stands there.
    "leger-dorp": (E, "Village", [("Light", 20, 72, 1), ("Heavy", 30, 58, 1)], 'aim(2,1.5)', .5),
    "leger-klein": ('"Voltide",1,.59', "Village", [("Light", 14, 72, 1), ("Heavy", 20, 60, 1)], 'aim(2,1.5)', .5),
    "leger-stad": (E, "Town", [("Relay", 20, 66, 1), ("Heavy", 28, 52, 1), ("Light", -20, 64, 1)], 'aim(2,1.5)', 1.2),
    "leger-mk1": (E, "Village", [("Guardian", 28, 58, 1)], 'aim(1,1.8)', 1.2),
    "leger-mk2": (E, "Town", [("Guardian", 30, 58, 1)], 'aim(1,1.8)', 1.2),
    "tank-raak": (E, "Village", [("Heavy", 26, 26, 1)], 'shot(1,26)', .09),
    "tank-gloei": (E, "Village", [("Heavy", 26, 26, 1)], 'shot(1,26)', .5),
    "tank-mis": (E, "Village", [("Heavy", 26, 26, 1)], 'shot(1,0,26,60)', .3),
    "licht-raak": (V, "Village", [("Light", 14, 34, 1)], 'shot(1,11)', .16),
    "relay-raak": (E, "Town", [("Relay", 22, 28, 1)], 'shot(1,18)', .1),
    "raketten": (E, "Town", [("Heavy", 24, 22, 1)], 'aim(1,.55)', .42),
    "raketten-raak": (E, "Town", [("Heavy", 24, 22, 1)], 'aim(1,.5) task.wait(.5) shot(1,26)', .2),
    "guardian-landt": (E, "Village", [], 'spawn("Guardian",24,14)', .62),
    "guardian-kapot": (E, "Village", [("Guardian", 24, 14, .1)], 'kill(1)', 1.32),
    "guardian-rook": (E, "Village", [("Guardian", 24, 14, .1)], 'kill(1)', 1.75),
    "guardian-vuist": (E, "Village", [("Guardian", 14, 44, 1)], 'fist(1) task.wait(.1) shot(1,22)', .13),
    "deinst": (E, "Village", [("Heavy", 30, 40, 1)], 'shot(1,26)', .2),
    "wrak": (E, "Village", [("Heavy", 24, 34, .3)], 'kill(1)', .16),
    "wrak-brandt": (E, "Village", [("Heavy", 24, 34, .3)], 'kill(1)', 1.2),
    "schild": (E, "Town", [("Relay", 34, 22, 1), ("Heavy", 24, 34, 1)], 'strike(2,.8,true)', .07),
    "instort": (E, "Village", [], 'fall()', .5),
    "slam": (E, "Village", [], 'slam()', .14),
    "mantyx-raak": (M, "Village", [("Heavy", 24, 30, 1)], 'shot(1,26)', .1),
    # The smallest and the largest body of both species that can fight (lowest and highest growth times the genetic size).
    "klein-voltide": ('"Voltide",1,.59', "Village", [("Heavy", 18, 34, 1)], 'shot(1,26)', .12),
    "groot-voltide": ('"Voltide",2,1.164', "Village", [("Guardian", 24, 14, 1)], 'aim(1,.5) task.wait(.5) shot(1,30)', .12),
    "klein-mantyx": ('"Mantyx",1,.63', "Village", [("Heavy", 18, 34, 1)], 'shot(1,26)', .12),
    "groot-mantyx": ('"Mantyx",2,1.185', "Village", [("Guardian", 24, 14, 1)], 'aim(1,.5) task.wait(.5) shot(1,30)', .12),
    "gewond": (E, "Village", [("Heavy", 26, 26, 1)], 'remote:FireClient(p,"Defense",id,units,90,1)', 1.6),
    "stad": (E, "Town", [("Light", 20, 40, 1), ("Heavy", 30, 22, 1), ("Relay", 8, 24, 1)], 'remote:FireClient(p,"Level",id,3) task.wait(1.9) shot(2,26)', .1),
    "mk2-raak": (E, "Town", [("Guardian", 22, 28, 1)], 'aim(1,1.8) task.wait(1.8) shot(1,30)', .1),
    "mk1-raak": (E, "Village", [("Guardian", 22, 28, 1)], 'aim(1,1.8) task.wait(1.8) shot(1,30)', .1),
    "soldaten": (V, "Village", [("Light", 16, 74, 1), ("Heavy", 24, 62, 1)], 'task.wait(1.5) remote:FireClient(p,"Impact",id,2,{},0,at(8,72))', .45),
    "mk1-slaat": (E, "Village", [("Guardian", 11, 64, 1)], 'fist(1) task.wait(.98) shot(1,22)', .06),
    "mk2-slaat": (E, "Town", [("Guardian", 13, 62, 1)], 'fist(1) task.wait(.98) shot(1,22)', .06),
    "mk1-valt": (E, "Village", [("Guardian", 26, 58, .1)], 'kill(1)', 1.9),
    "mk2-ontploft": (E, "Town", [("Guardian", 26, 58, .1)], 'kill(1)', 2.55),
    "chaos": (E, "Village", [("Guardian", 26, 8, 1), ("Heavy", -22, 22, .4), ("Light", 22, 36, .4), ("Heavy", 34, 28, .3)],
              'drop() shot(1,30) kill(2) shot(3,11) kill(4)', .2),
}

SERVER = r'''
local remote,p=game.ReplicatedStorage.Rampage,game.Players:GetPlayers()[1]
local srv,key=game.ServerScriptService.FeedYourKaijuServer,"%s"
local Field,arena=require(srv.Battlefield),require(game.ReplicatedStorage.FeedYourKaijuShared.AttackWorlds.Arena).of(key)
local home=arena.Start
-- Places are seen from the Kaiju: x to its right, and z runs from 58, where it stands, down to what lies in front of it.
local ahead=Vector3.new(math.sin(arena.Yaw),0,-math.cos(arena.Yaw)) local right=Vector3.new(-ahead.Z,0,ahead.X)
local function at(x,z) return home+right*x+ahead*(58-z) end
local units,id={},%d
local kinds=require(game.ReplicatedStorage.FeedYourKaijuShared.DefenseConfig).Kinds
local function send() remote:FireClient(p,"Defense",id,units,%s,1) end
local function unit(kind,x,z,part) local k=kinds[kind] table.insert(units,{id=#units+1,kind=kind,hp=math.ceil(k.HP*(part or 1)),max=k.HP,pos=at(x,z),state="Approach",remaining=0,radius=k.Radius}) end
local function aim(i,left) local e=units[i] units[i]=table.clone(e) units[i].state="Aim" units[i].remaining=left units[i].target=home send() end
local function fist(i) aim(i,.9) units[i].radius=8 units[i].state="Approach" send() units[i].state="Aim" send() end
local function shot(i,damage,x,z) local e=units[i] remote:FireClient(p,"Shot",id,i,damage>0 and home or at(x,z),damage,e.kind) end
local function kill(i) local e=units[i] remote:FireClient(p,"Strike",id,i,0,60,e.pos) end
local function strike(i,part,guarded) units[i]=table.clone(units[i]) units[i].guarded=guarded send() task.wait(.1) remote:FireClient(p,"Strike",id,i,20,30,units[i].pos) end
local function spawn(kind,x,z) unit(kind,x,z) send() end
local function drop() remote:FireClient(p,"Drop",id,1,"Cell",at(14,44)) end
local function fall() -- the nearest real building in front of the Kaiju comes down
 local best,near=nil,1e9 for i,b in arena.Sites do local way=Vector3.new(b.x,0,b.z)-home if way:Dot(ahead)>0 and way.Magnitude<near and not b.guard then best,near=i,way.Magnitude end end
 remote:FireClient(p,"Impact",id,1,{{id=best,hp=0}},1,home) end
local function slam() remote:FireClient(p,"Impact",id,2,{},0,home) end
p:SetAttribute("Deployed",true) p:SetAttribute("RaidFilm",false)
local stay={key=key,player=p,pos=home} Field.enter(stay)
local ready=false local c c=remote.OnServerEvent:Connect(function(_,op,n) if op=="Ready" and n==id then ready=true end end)
remote:FireClient(p,"Begin",id,%s,%d,key,"Tide/Wild",1,"%s")
local t0=os.clock() while not ready and os.clock()-t0<30 do task.wait() end c:Disconnect()
remote:FireClient(p,"Pose",id,home,arena.Yaw+.42)
%s
send()
task.wait(1.6)
p:SetAttribute("Mark",(p:GetAttribute("Mark") or 0)+1)
task.wait(.12)
%s
return "ok"'''
CLIENT = r'''
local B=require(game.ReplicatedStorage.FeedYourKaijuClient.Battle)
local p=game.Players.LocalPlayer
B.Speed=1
local before=p:GetAttribute("Mark")
script.Name="BattleStill"
do
 while p:GetAttribute("Mark")==before do task.wait() end
 local remote,at=game.ReplicatedStorage.Rampage,nil
 local wanted=%s
 local c c=remote.OnClientEvent:Connect(function(op) if op==wanted and not at then at=B.Current.battle.now end end)
 while not at or B.Current.battle.now<at+%s do game:GetService("RunService").PreSimulation:Wait() end
 B.Speed=0 c:Disconnect() p:SetAttribute("Still",(p:GetAttribute("Still") or 0)+1)
end
script:Destroy()'''
END = r'''
local B=require(game.ReplicatedStorage.FeedYourKaijuClient.Battle) local b=B.Current.battle
local t=os.clock() while B.Speed~=0 and os.clock()-t<6 do task.wait() end
return ("still %s, parts %d, most %d"):format(tostring(B.Speed==0),b.pool.live,b.pool.peak)'''


TEST = r'''
local B=require(game.ReplicatedStorage.FeedYourKaijuClient.Battle)
local C=require(game.ReplicatedStorage.FeedYourKaijuShared.RampageConfig)
local p,remote,Run=game.Players.LocalPlayer,game.ReplicatedStorage.Rampage,game:GetService("RunService")
local out,errors={},{}
local log=game:GetService("LogService").MessageOut:Connect(function(m,t) if t==Enum.MessageType.MessageError then table.insert(errors,m) end end)
local function check(ok,text,...) table.insert(out,(ok and "PASS " or "FAIL ")..text:format(...)) end
local function ask(what) p:SetAttribute("BattleDone",nil) remote:FireServer("BattleTest",0,what) local t=os.clock() while p:GetAttribute("BattleDone")~=what and os.clock()-t<30 do task.wait() end end
local function rest(n) task.wait(n) end
B.Speed,B.Calm=1,false
local cam=workspace.CurrentCamera
local kind,lens=cam.CameraType,cam.FieldOfView
ask("begin") rest(1.2)
local s=B.Current local b=s.battle
local quiet={} local c=Run.RenderStepped:Connect(function(dt) table.insert(quiet,dt) end) rest(2) c:Disconnect()
-- one heavy hit
local pos,goal=s.pos,s.target local lean,push,fov,pain=0,0,0,0
c=Run.RenderStepped:Connect(function() lean=math.max(lean,b.lean.Magnitude) push=math.max(push,b.push.Magnitude) fov=math.max(fov,cam.FieldOfView) pain=math.max(pain,b.pain) end)
ask("hit") rest(1) c:Disconnect()
check((s.pos-pos).Magnitude<.01 and s.target==goal,"the place of the body does not change by a hit")
check(lean>.15 and lean<1.4,"it staggers: %.2f rad",lean)
check(push>1.2 and push<6,"it is pushed back: %.1f studs",push)
check(fov>C.Fov+1,"the lens punches: %.1f",fov)
check(b.sound.played.Cannon==1 and (b.sound.played.Hurt or 0)+(b.sound.played.Roar or 0)==1,"a cannon and one cry of pain sound")
rest(1.6)
check(b.lean.Magnitude<.02 and b.push.Magnitude<.1 and math.abs(cam.FieldOfView-C.Fov)<.06,"after 2.6 s it stands as before")
-- a miss
local cries=(b.sound.played.Hurt or 0)+(b.sound.played.Roar or 0) lean=b.lean.Magnitude
ask("miss") rest(.4)
check((b.sound.played.Hurt or 0)+(b.sound.played.Roar or 0)==cries and b.pain==0,"a miss does not hurt")
-- kill
ask("kill") rest(.3)
local left=0 for _,u in s.foes do if u.data.id==1 then left+=1 end end
check(left==0 and #b.wrecks==1,"a destroyed tank becomes a wreck")
local loose=0 for l,i in s.tags do if not i.part.Parent then loose+=1 end end
check(loose==0,"its label is gone")
rest(4)
check(#b.wrecks==0,"the wreck is cleared")
-- calm
B.Calm=true rest(.1) local most,wide=0,0
c=Run.RenderStepped:Connect(function() most=math.max(most,b.trauma,b.push.Magnitude>0 and require(game.ReplicatedStorage.FeedYourKaijuClient.Battle).place(s).Magnitude or 0) wide=math.max(wide,math.abs(cam.FieldOfView-C.Fov)) if b.flash.Enabled then most=9 end end)
ask("hit") rest(.8) c:Disconnect()
check(most<.7 and wide<.01 and not b.flash.Enabled,"calm: no push of the lens, no push, no flash (%.2f, %.2f)",most,wide)
B.Calm=false
-- many at once
local busy={} b.pool.peak=0
c=Run.RenderStepped:Connect(function(dt) table.insert(busy,dt) end)
ask("storm") rest(1) c:Disconnect()
local function stat(t) table.sort(t) local n=0 for _,x in t do n+=x end return 1000*n/#t,1000*t[math.ceil(#t*.99)] end
local qa,qw=stat(quiet) local ba,bw=stat(busy)
local cap=0 for _,x in {72,26,60,64,9,9} do cap+=x end
check(b.pool.peak<=cap,"never more than %d parts: %d",cap,b.pool.peak)
local voices=0 for _,x in s.world.Battle:GetChildren() do if x.Name=="Voice" and x.AudioPlayer.IsPlaying then voices+=1 end end
check(voices<=18,"never more than 18 voices: %d",voices)
check(ba<qa*1.6+3,"frame time quiet %.1f ms (slowest 1%% %.1f), storm %.1f ms (slowest 1%% %.1f)",qa,qw,ba,bw)
rest(9)
check(b.pool.live==0 and #b.rockets==0 and #b.queue==0,"all is quiet again: %d parts, %d rockets, %d plans",b.pool.live,#b.rockets,#b.queue)
-- soldiers: thrown by the physics of the client, and on their feet again
ask("begin") rest(2.2) s=B.Current b=s.battle
local men=table.clone(b.troops.list)
b.troops:blow(C.Origin+s.foes[1].pos,30,30)
local top,low,apart,ran=0,99,0,0 local t=os.clock()
while os.clock()-t<3 do Run.PreSimulation:Wait() for _,m in men do if m.state=="Down" and m.m.Parent then
 top=math.max(top,m.m.Rig.Hips.Position.Y-C.Origin.Y) low=math.min(low,m.m.Rig.Head.Position.Y-C.Origin.Y,m.m.Rig.Hips.Position.Y-C.Origin.Y)
 for _,x in m.m.Rig:GetChildren() do local f=x:FindFirstChild("Fold") if f then apart=math.max(apart,(f.Attachment0.WorldPosition-f.Attachment1.WorldPosition).Magnitude) end end end end end
rest(1.4) for _,m in men do if m.state=="Flee" then ran+=1 end end
check(#men>0 and top>3,"%d thrown soldiers fly: highest %.1f studs",#men,top)
check(low>-.3 and apart<.6,"they stay above the ground (%.2f) and in one piece (%.2f)",low,apart)
check(ran>0,"they get up and run: %d of %d",ran,#men)
rest(4.5) check(#b.troops.list==0,"and are gone after that: %d left",#b.troops.list)
-- aircraft: a town calls them in, and they leave with the raid
ask("sky") rest(2.2) b=B.Current.battle
local heli,jets=b.sky.heli,#b.sky.jets
check(heli~=nil and heli.m.Parent~=nil and jets==2,"a helicopter and %d jets fly over the town",jets)
rest(3) check(#b.sky.jets==0,"the jets have passed: %d left",#b.sky.jets)
ask("end") rest(.4) check(heli~=nil and heli.m.Parent==nil,"the helicopter goes with the raid")
-- leaving in the middle of a blast
ask("leave") rest(1)
check(not workspace:FindFirstChild("Raid"),"leaving in the middle of a blast clears everything")
check(math.abs(cam.FieldOfView-lens)<.01 and cam.CameraType==kind,"the camera is given back: %.1f, was %.1f",cam.FieldOfView,lens)
ask("begin") rest(.6) check(B.Current~=s and B.Current.battle.now<3,"a new raid starts clean") ask("end") rest(.3)
log:Disconnect()
check(#errors==0,"no errors: %s",table.concat(errors," | "):sub(1,400))
return table.concat(out,"\n")'''
TESTSERVER = r'''
local remote,id=game.ReplicatedStorage.Rampage,8000
local Field,Arena=require(game.ServerScriptService.FeedYourKaijuServer.Battlefield),require(game.ReplicatedStorage.FeedYourKaijuShared.AttackWorlds.Arena)
local home,at,stay,ready=nil,nil,nil,0
remote.OnServerEvent:Connect(function(_,op,n) if op=="Ready" then ready=n end end)
local function open(p,key)
 if stay then Field.leave(stay) end
 local arena=Arena.of(key) home=arena.Start
 local ahead=Vector3.new(math.sin(arena.Yaw),0,-math.cos(arena.Yaw)) local right=Vector3.new(-ahead.Z,0,ahead.X)
 at=function(x,z) return home+right*x+ahead*(58-z) end
 id+=1 stay={key=key,player=p,pos=home} Field.enter(stay)
 p:SetAttribute("Deployed",true) p:SetAttribute("RaidFilm",false)
 remote:FireClient(p,"Begin",id,2,1.16,400,key,"Tide/Wild",1,"Voltide")
 local t=os.clock() while ready~=id and os.clock()-t<30 do task.wait() end
 remote:FireClient(p,"Pose",id,home,arena.Yaw)
end
local kinds=require(game.ReplicatedStorage.FeedYourKaijuShared.DefenseConfig).Kinds
script.Name="BattleTest"
local units={}
local function send(p) remote:FireClient(p,"Defense",id,units,400,1) end
local function unit(kind,x,z) table.insert(units,{id=#units+1,kind=kind,hp=kinds[kind].HP,max=kinds[kind].HP,pos=at(x,z),state="Approach",remaining=0,radius=kinds[kind].Radius}) end
local acts={}
function acts.begin(p) units={} open(p,"Village") unit("Heavy",26,26) send(p) end
function acts.sky(p) units={} open(p,"Town") send(p) task.wait(.3) remote:FireClient(p,"Level",id,3) end
function acts.hit(p) remote:FireClient(p,"Shot",id,1,home,26,"Heavy") end
function acts.miss(p) remote:FireClient(p,"Shot",id,1,at(-20,40),0,"Heavy") end
function acts.kill(p) remote:FireClient(p,"Strike",id,1,0,60,units[1].pos) units={} send(p) unit("Heavy",26,26) units[1].id=77 send(p) remote:FireClient(p,"Shot",id,77,home,20,"Heavy") end
function acts.storm(p) units={} for i,k in {"Guardian","Heavy","Light","Heavy","Relay"} do unit(k,-40+i*16,14+i*5) units[i].id=100+i end send(p)
 for r=1,14 do for i,e in units do remote:FireClient(p,"Shot",id,e.id,home,r%%3==0 and 0 or 20,e.kind) end remote:FireClient(p,"Impact",id,2,{},0,home) task.wait(.3) end
 for i,e in units do remote:FireClient(p,"Strike",id,e.id,0,60,e.pos) end end
function acts.leave(p) units={} unit("Guardian",20,20) units[1].id=500 send(p) task.wait(.8) remote:FireClient(p,"Strike",id,500,0,60,units[1].pos) task.wait(1.2) remote:FireClient(p,"End",id) end
acts["end"]=function(p) remote:FireClient(p,"End",id) p:SetAttribute("Deployed",nil) if stay then Field.leave(stay) stay=nil end end
remote.OnServerEvent:Connect(function(p,op,_,what) if op=="BattleTest" then acts[what](p) p:SetAttribute("BattleDone",what) end end)'''


def test(s):
    s.lua('local x=Instance.new("Script") x.Source=%s x.Parent=game.ServerScriptService task.wait(.3)' % studio.quote(TESTSERVER.replace("%%", "%")), "Server")
    r = s.game(TEST, "Client")
    print(r)
    print("%d PASS, %d FAIL" % (r.count("PASS "), r.count("FAIL ")))
    return "FAIL " in r or "PASS " not in r


def main(a):
    if not a or a[0] in ("-h", "--help"): return print(__doc__)
    if a[0] == "test":
        s = studio.Studio(True)
        try: raise SystemExit(1 if test(s) else 0)
        finally: s.p.terminate()
    names = a[1:] or list(SCENES)
    for n in names:
        if n not in SCENES: raise SystemExit("Error: no scene %s. There are: %s" % (n, ", ".join(SCENES)))
    os.makedirs(a[0], exist_ok=True)
    s = studio.Studio(True)
    try:
        for i, n in enumerate(names):
            body, zone, foes, act, still = SCENES[n]
            species, form, scale = body.split(",")
            event = "Shot" if "shot(" in act else "Strike" if "kill(" in act or "strike(" in act else "Impact" if "slam" in act or "fall(" in act or '"Impact"' in act else "Defense"
            # Its own script and not s.game: it has to live on after this call.
            s.lua('local x=Instance.new("LocalScript") x.Source=%s x.Parent=game.Players.LocalPlayer.PlayerScripts task.wait(.2)'
                  % studio.quote(CLIENT % ('"%s"' % event, still)), "Client")
            s.game(SERVER % (zone, 9000 + i, 400, "%s,%s" % (form, scale), 400, species.strip('"'),
                             "\n".join('unit("%s",%s,%s,%s)' % f for f in foes), act), "Server")
            print(n, s.game(END, "Client"), flush=True)
            s.shot(os.path.join(a[0], n + ".jpg"))
        # Leave the playtest as it was, so the checks or a real raid can follow at once.
        s.game('local p=game.Players:GetPlayers()[1] game.ReplicatedStorage.Rampage:FireClient(p,"End",%d) p:SetAttribute("Deployed",nil) return "ok"' % (9000 + len(names) - 1), "Server")
        s.game('require(game.ReplicatedStorage.FeedYourKaijuClient.Battle).Speed=1 task.wait(.3) return "ok"', "Client")
    finally:
        s.p.terminate()


if __name__ == "__main__": main(sys.argv[1:])
