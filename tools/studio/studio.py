#!/usr/bin/env python3
"""Drives an open Roblox Studio window from the terminal, through the StudioMCP program that ships with Studio.

  export STUDIO_ID=<id>                 the window to work in; "windows" lists them. Never guessed, so another window stays untouched.
  studio.py windows | tools             open windows | every tool of the connector
  studio.py lua FILE [Edit|Server|Client]   runs a file and prints what it returns
  studio.py game FILE Server|Client     same, but in the VM of the running game: its modules and their state are the real ones
  studio.py shot OUT.jpg [Client|Edit] [x,y,z x,y,z]   picture, optionally from a camera place and a point to look at
  studio.py play start|stop
  studio.py console [LINES]
  studio.py checks [FILE [NUMBER]] [--json FOLDER] [--module FILE]   during a playtest: runs the automatic checks of the project, or one file, and
                                        prints the results. A file returns a list, a text, a function or a table with run().
                                        --json: puts the .json files of a folder in the running game first, next to the server scripts.
                                        --module: the same for one .luau module that is not in src/ (yet). May be given more than once.
                                        Ends with exit code 1 when a check fails or gives no answer.
  studio.py compare                     scripts in the place against src/: missing, extra, different. Changes nothing.
  studio.py sync [--json PART]          writes the scripts that differ into the place (Edit), plus .json modules whose path holds PART
  studio.py save                        saves the place as a version. It is never published.
  studio.py call TOOL JSONFILE          any other tool, such as open_cloud_invoke
"""
import base64, glob, json, os, queue, struct, subprocess, sys, tempfile, threading, time

WINDOWS = os.name == "nt"
if WINDOWS:
    import msvcrt
    # Every Studio update has its own folder: the newest one is the one that runs.
    MCP = max(glob.glob(os.path.expandvars(r"%LOCALAPPDATA%\Roblox\Versions\*\StudioMCP.exe")), key=os.path.getmtime, default="StudioMCP.exe")
else:
    import fcntl
    MCP = "/Applications/RobloxStudio.app/Contents/MacOS/StudioMCP"
for stream in (sys.stdout, sys.stderr):
    stream.reconfigure(encoding="utf-8")
ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
PLACES = {"client": "game.ReplicatedStorage.FeedYourKaijuClient", "shared": "game.ReplicatedStorage.FeedYourKaijuShared", "server": "game.ServerScriptService.FeedYourKaijuServer"}


CHECKS = [("design/Kaiju-DNA/tests/Checks.luau", 100000), ("design/Core-Loop/Checks.luau", ""), ("design/P-D04/Checks.luau", ""), ("design/Jimmy-Test/tests/Checks.luau", "")]


class Studio:
    def __init__(self, window=True):
        # Two connectors at once: one of them never gets an answer. So the next command waits for its turn.
        self.turn = open(os.path.join(tempfile.gettempdir(), "studio-py.lock"), "w")
        while WINDOWS:
            try:
                msvcrt.locking(self.turn.fileno(), msvcrt.LK_LOCK, 1)
                break
            except OSError:  # Windows gives up after ten seconds
                pass
        if not WINDOWS:
            fcntl.flock(self.turn, fcntl.LOCK_EX)
        self.id = os.environ.get("STUDIO_ID", "")
        self.p = subprocess.Popen([MCP], stdin=subprocess.PIPE, stdout=subprocess.PIPE, stderr=subprocess.DEVNULL, text=True, encoding="utf-8")
        self.q, self.n = queue.Queue(), 0
        threading.Thread(target=lambda: [self.q.put(l) for l in self.p.stdout], daemon=True).start()
        self.ask("initialize", {"protocolVersion": "2024-11-05", "capabilities": {}, "clientInfo": {"name": "cli", "version": "1"}})
        self.send({"jsonrpc": "2.0", "method": "notifications/initialized"})
        # The windows report themselves a moment after the connector starts.
        for _ in range(40):
            self.windows = self.text(self.ask("tools/call", {"name": "list_roblox_studios", "arguments": {}}))
            if (self.id or '"id"') in self.windows:
                break
            time.sleep(.25)
        if window and (not self.id or self.id not in self.windows):
            self.p.terminate()
            raise SystemExit("Set STUDIO_ID to one of the open windows:\n" + self.windows)

    def send(self, m):
        self.p.stdin.write(json.dumps(m) + "\n")
        self.p.stdin.flush()

    def ask(self, method, params, wait=120):
        self.n += 1
        self.send({"jsonrpc": "2.0", "id": self.n, "method": method, "params": params})
        end = time.time() + wait
        while time.time() < end:
            try:
                m = json.loads(self.q.get(timeout=1))
            except queue.Empty:
                if self.p.poll() is not None:
                    raise SystemExit("StudioMCP stopped")
                continue
            except ValueError:
                continue
            if m.get("id") == self.n:
                return m
        raise SystemExit("No answer to " + method)

    @staticmethod
    def text(answer):
        return "\n".join(c.get("text", "") for c in answer.get("result", {}).get("content", [])) or json.dumps(answer.get("error", ""))

    def call(self, tool, **args):
        return self.ask("tools/call", {"name": tool, "arguments": {**args, "studio_id": self.id}}, max(600, args.get("timeout", 0) + 60))

    def lua(self, code, where="Edit", seconds=None):
        """seconds: for a command that takes longer than Studio allows by itself (300)."""
        r = self.call("execute_luau", code=code, datamodel_type=where, **({"timeout": seconds} if seconds else {}))
        if r.get("result", {}).get("isError") or "error" in r:
            raise SystemExit(self.text(r))
        return self.text(r)

    def shot(self, out, where="Client", eye=None, at=None):
        args = {"capture_id": os.path.basename(out).split(".")[0], "datamodel_type": where}
        if at:
            args["camera_position"], args["look_at_position"] = ([float(x) for x in p.split(",")] for p in (eye, at))
        for c in self.call("screen_capture", **args).get("result", {}).get("content", []):
            if c["type"] == "image":
                open(out, "wb").write(base64.b64decode(c["data"]))
                print("saved", out)
            else:
                print(c.get("text"))

    def game(self, source, where):
        """A plain execute_luau gets its own copies of the modules. A real script shares them with the game."""
        name = "_VM%d" % (time.time() * 1000 % 1e9)
        body = """local v=script:WaitForChild("Out") local function main() %s
end
local ok,r=xpcall(main,debug.traceback) v.Value=(ok and "" or "ERROR ")..tostring(r) v.Name="Done\"""" % source
        kind, parent = ("Script", "game.ServerScriptService") if where == "Server" else ("LocalScript", 'game.Players.LocalPlayer:WaitForChild("PlayerScripts")')
        return self.lua("""local s=Instance.new("%s") s.Name="%s" s.Source=%s local v=Instance.new("StringValue") v.Name="Out" v.Parent=s s.Parent=%s
local t=os.clock() while v.Name~="Done" and os.clock()-t<50 do task.wait(.05) end
local r=v.Name=="Done" and v.Value or "still running after 50 s" if v.Name=="Done" then s:Destroy() end return r""" % (kind, name, quote(body), parent), where)


def quote(x):
    n = 0
    while "]" + "=" * n + "]" in x or x.endswith("]" + "=" * n):
        n += 1
    return "[" + "=" * n + "[\n" + x + "]" + "=" * n + "]"


def sources(part=None):
    """Script name in the place -> (root, path parts, class, source), the way Rojo would build it."""
    out = {}
    for top, root in PLACES.items():
        base = os.path.join(ROOT, "src", top)
        for folder, _, files in os.walk(base):
            for f in files:
                path = os.path.join(folder, f)
                name, kind = os.path.relpath(path, base), "ModuleScript"
                if f.endswith(".luau"):
                    name = name[:-5]
                    for end, k in ((".client", "LocalScript"), (".server", "Script")):
                        if name.endswith(end):
                            name, kind = name[:-len(end)], k
                    text = open(path, encoding="utf-8").read()
                elif part and part in path and f.endswith(".json") and not f.endswith((".model.json", ".meta.json")):
                    name = name[:-5]
                    text = 'return game:GetService("HttpService"):JSONDecode(' + quote(open(path, encoding="utf-8").read()) + ")"
                else:
                    continue
                parts = name.replace(os.sep, "/").split("/")
                parts = parts[:-1] if parts[-1] == "init" else parts
                out[".".join([root[5:]] + parts)] = (root, parts, kind, text)
    return out


def total(text):
    """The same small sum as in SUMS: enough to see that two sources differ."""
    raw, h = text.encode(), 0
    if len(raw) < 200000:
        for (w,) in struct.iter_unpack("<I", raw + b"\0" * (-len(raw) % 4)):
            h = (h * 31 + w) % 4294967296
    return "%d:%d" % (len(raw), h)


# Animation tables are megabytes: above 200 KB only the length counts, or Studio freezes.
# Rojo on Windows copies the line ends of Windows into the place. They do not count as a difference.
SUMS = """local o={} for _,r in {%s} do
 local list=r:GetDescendants() table.insert(list,r)
 for i,d in list do
  if d:IsA("LuaSourceContainer") then
   local x=d.Source:gsub("\\r\\n","\\n") local size,h=#x,0
   if size<200000 then
    local b=buffer.fromstring(x..("\\0"):rep(-size%%4))
    for k=0,buffer.len(b)-4,4 do h=(h*31+buffer.readu32(b,k))%%4294967296 end
   end
   table.insert(o,d:GetFullName().."\\t"..("%%d:%%d"):format(size,h))
  end
 end
end return table.concat(o,"\\n")"""


def difference(s, part=None):
    have = dict(l.rsplit("\t", 1) for l in s.lua(SUMS % ",".join(PLACES.values())).splitlines() if "\t" in l)
    want = sources(part)
    extra = [k for k in have if k not in want]
    return want, [k for k in want if k not in have], extra, [k for k, v in want.items() if k in have and have[k] != total(v[3])]


PUT = """local n=0 local function put(root,parts,class,source) local at=root if #parts==0 then if at.Source~=source then at.Source=source n+=1 end return end
 for i,name in parts do local x=at:FindFirstChild(name)
  if i==#parts then
   if x and x.ClassName~=class and x:IsA("Folder") then local o=Instance.new(class) o.Name=name for _,c in x:GetChildren() do c.Parent=o end x:Destroy() o.Parent=at x=o end
   if not x then x=Instance.new(class) x.Name=name x.Parent=at end
   if x.Source~=source then x.Source=source n+=1 end
  else if not x then x=Instance.new("Folder") x.Name=name x.Parent=at end at=x end
 end end
"""


def main(a):
    if not a or a[0] in ("-h", "--help"):
        return print(__doc__)
    s = Studio(a[0] not in ("windows", "tools"))
    try:
        if a[0] == "windows":
            print(s.windows)
        elif a[0] == "tools":
            for t in s.ask("tools/list", {})["result"]["tools"]:
                print(t["name"], "|", t.get("description", "")[:300].replace("\n", " "), "|", json.dumps(t["inputSchema"].get("properties", {}))[:500])
        elif a[0] == "lua":
            print(s.lua(open(a[1], encoding="utf-8").read(), a[2] if len(a) > 2 else "Edit"))
        elif a[0] == "game":
            print(s.game(open(a[1], encoding="utf-8").read(), a[2]))
        elif a[0] == "shot":
            s.shot(*a[1:5])
        elif a[0] == "play":
            print(s.text(s.call("start_stop_play", is_start=a[1] == "start")))
        elif a[0] == "console":
            print("\n".join(s.text(s.call("get_console_output")).splitlines()[-int(a[1] if len(a) > 1 else 30):]))
        elif a[0] == "checks":
            extra, bad = None, False
            while "--module" in a:
                n = a.index("--module")
                if n + 1 == len(a) or not os.path.isfile(a[n + 1]):
                    raise SystemExit("--module needs an existing .luau file")
                name = os.path.basename(a[n + 1]).split(".")[0]
                s.lua("""local at=%s local m=at:FindFirstChild("%s") if m then m:Destroy() end m=Instance.new("ModuleScript") m.Name="%s"
m.Source=%s m.Parent=at""" % (PLACES["server"], name, name, quote(open(a[n + 1], encoding="utf-8").read())), "Server")
                a = a[:n] + a[n + 2:]
            if "--json" in a:
                n = a.index("--json")
                if n + 1 == len(a) or not os.path.isdir(a[n + 1]):
                    raise SystemExit("--json needs an existing folder")
                extra, a = a[n + 1], a[:n] + a[n + 2:]
                for f in sorted(os.listdir(extra)):
                    if f.endswith(".json"):
                        s.lua("""local at=%s local m=at:FindFirstChild("%s") if m then m:Destroy() end m=Instance.new("ModuleScript") m.Name="%s"
m.Source=%s m.Parent=at""" % (PLACES["server"], f[:-5], f[:-5], quote('return game:GetService("HttpService"):JSONDecode(' + quote(open(os.path.join(extra, f), encoding="utf-8").read()) + ")")), "Server")
            todo = [(a[1], a[2] if len(a) > 2 else "")] if len(a) > 1 else CHECKS
            # They take longer than one command may, so each runs on its own and leaves its answer in a StringValue.
            # The number of this run is in the names: a second run in one playtest would find the answers of the first.
            run = "%d" % (time.time() * 10)
            for i, (path, number) in enumerate(todo):
                s.lua("""local m=Instance.new("ModuleScript") m.Name="_T%s" m.Source=%s m.Parent=game.ServerStorage
local v=Instance.new("StringValue") v.Name="_R%s" v.Value="running" v.Parent=game.ServerStorage
task.spawn(function() local ok,r=pcall(function() local f=require(m)
 return if type(f)=="function" then f(%s) elseif type(f)=="table" and type(f.run)=="function" then f.run(%s) else f end)
r=if type(r)=="table" then table.concat(r,"\\n") else tostring(r)
v.Value=(if not ok or r=="" or r=="nil" then "ERROR " else "")..(if r=="" or r=="nil" then "the file gave no results" else r) end)""" % (run + "_%d" % i, quote(open(os.path.join(ROOT, path), encoding="utf-8").read()), run + "_%d" % i, number, number), "Server")
            for i, (path, _) in enumerate(todo):
                end, out = time.time() + 300, "running"
                while out == "running" and time.time() < end:
                    out = s.lua("local v=game.ServerStorage['_R%s_%d'] for _=1,40 do if v.Value~='running' then break end task.wait(.25) end return v.Value" % (run, i), "Server")
                print("== %s\n%s" % (path, out))
                bad = bad or out == "running" or out.startswith("ERROR") or "FAIL" in out
            if bad:
                raise SystemExit("CHECKS FAILED")
        elif a[0] == "compare":
            _, *rest = difference(s)
            for title, names in zip(("missing", "extra (modules from .json also show here)", "different"), rest):
                print("%s: %d %s" % (title, len(names), ", ".join(names[:25])))
        elif a[0] == "sync":
            want, missing, _, changed = difference(s, a[2] if len(a) > 2 and a[1] == "--json" else None)
            lines, size = [], 0
            todo = missing + changed
            for i, k in enumerate(todo):
                root, parts, kind, text = want[k]
                line = "put(%s,{%s},%s,%s)\n" % (root, ",".join(json.dumps(p) for p in parts), json.dumps(kind), quote(text))
                lines.append(line)
                size += len(line)
                if size > 150000 or i == len(todo) - 1:
                    s.lua(PUT + "".join(lines) + "return n")
                    lines, size = [], 0
            print("%d written: %s" % (len(todo), ", ".join(todo)))
        elif a[0] == "save":
            print(s.text(s.call("save_place")))
        elif a[0] == "call":
            print(s.text(s.call(a[1], **(json.load(open(a[2], encoding="utf-8")) if len(a) > 2 else {}))))
        else:
            print(__doc__)
    finally:
        s.p.terminate()


if __name__ == "__main__":
    main(sys.argv[1:])
