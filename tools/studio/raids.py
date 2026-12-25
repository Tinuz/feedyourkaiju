#!/usr/bin/env python3
"""Plays attacks with the real server code on a virtual clock (design/Core-Loop/Raids.luau and Fight.luau) and prints the
chance to win, the time and the loot. Everything comes from disk, so an old version can be measured next to the new one:

  export STUDIO_ID=<id>
  raids.py "zone=Village threat=1,3 xp=480" "zone=Town threat=1 xp=1650,3200 might=4 armor=4" [--fights 16] [--skills beginner,typical]
           [--goal win] [--root FOLDER]      FOLDER: another checkout, for instance from "git archive"

Rows run one after the other in Edit. Nothing in the place changes.
"""
import glob, os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import studio
SHARED = ["FeedingConfig", "RampageConfig", "DefenseConfig", "Lineage", "Research", "Threat", "Progression", "Zones"]
SERVER = ["Destruction", "Defense", "RaidLoot", "Dynasty", "Rampage"]
def quote(text):
    n = 1
    while "]" + "=" * n + "]" in text: n += 1
    return "[" + "=" * n + "[\n" + text + "]" + "=" * n + "]"
def bundle(root):
    files = []
    for name in SHARED: files.append(("Source." + name, "src/shared/%s.luau" % name))
    for path in glob.glob(os.path.join(root, "src/shared/Kaiju/*.luau")): files.append(("Source.Kaiju." + os.path.basename(path)[:-5], os.path.relpath(path, root)))
    if os.path.exists(os.path.join(root, "src/shared/AttackWorlds/Arena.luau")):
        files.append(("Source.AttackWorlds.Arena", "src/shared/AttackWorlds/Arena.luau"))
        for path in glob.glob(os.path.join(root, "src/shared/AttackWorlds/Fields/*.luau")): files.append(("Source.AttackWorlds.Fields." + os.path.basename(path)[:-5], os.path.relpath(path, root)))
    for name in SERVER: files.append(("Server." + name, "src/server/%s%s.luau" % (name, ".server" if name == "Rampage" else "")))
    for path in glob.glob(os.path.join(root, "src/server/Kaiju/*.luau")): files.append(("Server.Kaiju." + os.path.basename(path)[:-5], os.path.relpath(path, root)))
    for name in ("Raids", "Fight"): files.append((name, "design/Core-Loop/%s.luau" % name))
    rows = []
    for place, path in files:
        text = open(os.path.join(root, path), encoding="utf-8").read()
        if place in ("Raids", "Fight"): text = text.replace("game.ServerScriptService.FeedYourKaijuServer", "script.Parent.Server").replace("game.ReplicatedStorage.FeedYourKaijuShared", "script.Parent.Source")
        rows.append("put(%s,%s)" % (studio.quote(place) if False else '"' + place + '"', quote(text)))
    return """local top=Instance.new("Folder") top.Name="RaidBench" top.Parent=game.ServerStorage
local function put(place,source)
    local at=top
    local names=place:split(".")
    for i=1,#names-1 do
        local child=at:FindFirstChild(names[i])
        if not child then child=Instance.new("Folder") child.Name=names[i] child.Parent=at end
        at=child
    end
    local m=Instance.new("ModuleScript") m.Name=names[#names] m.Source=source m.Parent=at
end
""" + "\n".join(rows)
RUN = """
local ok,answer=xpcall(function()
    local Raids,Fight=require(top.Raids),require(top.Fight)
    local fight,close=Raids.open(Fight)
    local out={}
    local from=os.clock()
    for _,row in ROWS do
        local who={xp=row.xp,might=row.might,armor=row.armor,salvage=0,strain=row.strain,dna=Raids.dna(row.category or 1,row.species)}
        local text
        for _,name in SKILLS do
            local wins,seconds,dead,kills,level,bag,left,cash=0,{},0,0,0,{},0,0
            local score
            for i=1,FIGHTS do
                math.randomseed(i*77+row.threat)
                local result,time,power=fight(who,row.zone,row.threat,Fight.Skills[name],GOAL)
                score=power
                task.wait()
                if not result then left+=1 continue end
                if result.guardian and result.reason=="Extracted" then wins+=1 end
                table.insert(seconds,time)
                dead+=result.dead kills+=result.kills level+=result.level
                for k,n in result.base do bag[k]=(bag[k] or 0)+n end
                cash+=result.cash+result.extraCash
            end
            table.sort(seconds)
            local loot={}
            for _,k in {"Scrap","Cell","Module","Core"} do table.insert(loot,("%s %.1f"):format(k,(bag[k] or 0)/FIGHTS)) end
            table.insert(loot,"$"..cash//FIGHTS)
            text=("%-10s threat %d  %s xp %d might %d armor %d power %d  %-8s won %3d%%  %3.0f s (%.0f-%.0f)  ruins %.1f  kills %.1f  level %.1f  %s%s"):format(row.zone,row.threat,row.species or "Voltide",row.xp,row.might,row.armor,score,name,
                wins/FIGHTS*100,seconds[#seconds//2+1] or 0,seconds[1] or 0,seconds[#seconds] or 0,dead/FIGHTS,kills/FIGHTS,level/FIGHTS,table.concat(loot," "),left>0 and "  NO END "..left or "")
            table.insert(out,text)
        end
    end
    close()
    table.insert(out,("%.0f s"):format(os.clock()-from))
    return table.concat(out,"\\n")
end,debug.traceback)
top:Destroy()
return answer"""
def main(a):
    opt = {"--fights": "16", "--skills": "beginner,typical", "--goal": "win", "--root": studio.ROOT}; rows = []
    while a:
        x = a.pop(0)
        if x in opt: opt[x] = a.pop(0); continue
        f = dict(p.split("=") for p in x.split())
        for threat in f.get("threat", "1").split(","):
            for xp in f.get("xp", "480").split(","):
                rows.append('{zone="%s",threat=%s,xp=%s,might=%s,armor=%s,category=%s,species=%s,strain="%s"}' % (f["zone"], threat, xp, f.get("might", 0), f.get("armor", 0), f.get("category", 1), '"%s"' % f["species"] if "species" in f else "nil", f.get("strain", "Tide")))
    if not rows: sys.exit(__doc__)
    code = bundle(opt["--root"]) + "\nlocal ROWS={" + ",".join(rows) + "}\nlocal SKILLS={" + ",".join('"%s"' % s for s in opt["--skills"].split(",")) + "}\nlocal FIGHTS=" + opt["--fights"] + "\nlocal GOAL=\"" + opt["--goal"] + "\"" + RUN
    s = studio.Studio()
    try: print(s.lua(code, "Edit"))
    finally: s.p.kill()
if __name__ == "__main__": main(sys.argv[1:])
