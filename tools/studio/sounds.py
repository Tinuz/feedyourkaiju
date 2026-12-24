#!/usr/bin/env python3
"""Finds and measures recordings for src/client/Battle/Sound.luau.

  python3 tools/studio/sounds.py find "tank cannon" "metal impact"   search the Creator Store, only the publishers we use
  python3 tools/studio/sounds.py measure [ID ...]                    needs STUDIO_ID and a running playtest; without ids: the bank

measure plays every recording without a sound and prints: loudest level, highest peak, start (when the blow comes: the third
number of a cue has to be a little before it) and end. It takes about ten seconds, however many recordings there are.
"""
import json, os, re, sys, urllib.parse, urllib.request
from concurrent.futures import ThreadPoolExecutor
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
BANK = os.path.join(HERE, "..", "..", "src", "client", "Battle", "Sound.luau")
STORE = "https://apis.roblox.com/toolbox-service/v1/"
PUBLISHER = 7462895450  # Pro Sound Effects. Uploads by players are often copied out of other games: not for us.

MEASURE = r'''
local ids={%s}
local Run=game:GetService("RunService")
local f=Instance.new("Folder") f.Parent=workspace
local rows={}
for _,id in ids do
  local p=Instance.new("AudioPlayer") p.Asset="rbxassetid://"..id p.Parent=f
  local a=Instance.new("AudioAnalyzer") a.Parent=f
  local w=Instance.new("Wire") w.SourceInstance=p w.TargetInstance=a w.Parent=f
  table.insert(rows,{id=id,p=p,a=a,s={}})
end
local t=os.clock()
while os.clock()-t<12 do local ok=true for _,r in rows do ok=ok and r.p.IsReady end if ok then break end task.wait(.1) end
for _,r in rows do if r.p.IsReady then r.p:Play() end end
t=os.clock()
while os.clock()-t<9 do
  Run.PreSimulation:Wait()
  for _,r in rows do if r.p.IsPlaying then table.insert(r.s,{r.p.TimePosition,r.a.RmsLevel,r.a.PeakLevel}) end end
end
local out={}
for _,r in rows do
  local loud,top,from,to=0,0,nil,0
  for _,x in r.s do loud=math.max(loud,x[2]) top=math.max(top,x[3]) end
  for _,x in r.s do if x[2]>loud*.3 then from=from or x[1] end if x[2]>loud*.12 then to=x[1] end end
  table.insert(out,r.p.IsReady and ("%%d;%%.1f;%%.3f;%%.3f;%%.2f;%%.2f"):format(r.id,r.p.TimeLength,loud,top,from or 0,to) or r.id..";does not load")
end
f:Destroy() return table.concat(out,"\n")'''


def get(url):
    return json.load(urllib.request.urlopen(urllib.request.Request(url, headers={"User-Agent": "curl/8"}), timeout=25))


def find(words):
    try:
        found = get(STORE + "marketplace/3?limit=40&creatorType=1&creatorTargetId=%d&keyword=%s" % (PUBLISHER, urllib.parse.quote(words)))
        ids = [str(x["id"]) for x in found["data"]]
        return words, get(STORE + "items/details?assetIds=" + ",".join(ids))["data"] if ids else []
    except Exception as e: return words, "Error: %r" % e


def bank():
    names = {}
    for name, cues in re.findall(r"^    (\w+) = \{(\{\d{6,}.*)\},$", open(BANK).read(), re.M):
        for i in re.findall(r"\{(\d{6,}),", cues): names.setdefault(i, []).append(name)
    return names


def main(a):
    if len(a) >= 2 and a[0] == "find":
        bad = False
        for words, rows in ThreadPoolExecutor(4).map(find, a[1:]):
            print("##", words)
            if isinstance(rows, str): print(rows); bad = True; continue
            for x in rows[:15]: print("  ", x["asset"]["id"], "%ss" % x["asset"].get("duration"), x["asset"]["name"][:90])
        return 1 if bad else 0
    if a and a[0] == "measure":
        names = bank()
        ids = a[1:] or list(names)
        if not ids or not all(i.isdigit() for i in ids): raise SystemExit("Error: no recordings to measure")
        import studio
        s = studio.Studio(True)
        try: rows = s.game(MEASURE % ",".join(ids), "Client").strip().splitlines()
        finally: s.p.terminate()
        print("%-12s %-10s %7s %6s %6s %6s %6s" % ("id", "name", "length", "level", "peak", "start", "end"))
        bad = len(rows) != len(ids)
        for r in rows:
            c = r.split(";")
            bad = bad or len(c) != 6
            print("%-12s %-10s " % (c[0], "/".join(names.get(c[0], ["-"]))) + " ".join("%6s" % x for x in c[1:]))
        return 1 if bad else 0
    print(__doc__)
    return 0 if not a or a[0] in ("-h", "--help") else 1


if __name__ == "__main__": raise SystemExit(main(sys.argv[1:]))
