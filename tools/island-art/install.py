#!/usr/bin/env python3
"""Puts the scenery of the island in the open game place (Edit), in ReplicatedStorage.IslandArt, and sets the light that goes with it.

  export STUDIO_ID=<id>             the window, see tools/studio/studio.py
  install.py                        from the uploaded model (ASSET below)
  install.py --draft <folder>       from the packed shapes in FYK-PV01/visual, without an upload. For a look in Studio only:
                                    these meshes live in memory and are gone after saving and opening the place again
  install.py --light                only the light

Stop a playtest first. Nothing is saved or published.
"""
import base64, json, os, re, struct, sys, time
HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(HERE))
sys.path.insert(0, os.path.join(ROOT, "tools", "studio"))
from studio import Studio, quote  # noqa: E402

ASSET = 79678919446180  # Island Scenery, see build.py
BAKE = """
local A,E=game:GetService("AssetService"),game:GetService("EncodingService")
local v=Vector3.new
local F=game.ReplicatedStorage:FindFirstChild("IslandArtNew") or Instance.new("Folder")
F.Name="IslandArtNew" F.Parent=game.ReplicatedStorage
local function bake(name,encoded)
    local data=E:Base64Decode(buffer.fromstring(encoded)) local at=0
    local function word() at+=2 return buffer.readu16(data,at-2) end
    local factor,nv,nf,nc=word(),word(),word(),word()
    local mesh=A:CreateEditableMesh() local lo,hi=v(1e6,1e6,1e6),v(-1e6,-1e6,-1e6) local P,C={},{}
    for i=0,nv-1 do local p=v(buffer.readi16(data,at),buffer.readi16(data,at+2),buffer.readi16(data,at+4))/factor at+=6 P[i]=p lo,hi=lo:Min(p),hi:Max(p) end
    local c=(lo+hi)/2 for i=0,nv-1 do P[i]=mesh:AddVertex(P[i]-c) end
    for i=0,nc-1 do C[i]=mesh:AddColor(Color3.fromRGB(buffer.readu8(data,at),buffer.readu8(data,at+1),buffer.readu8(data,at+2)),1) at+=3 end
    for _=1,nf do local a,b,d,k=word(),word(),word(),C[word()] local f=mesh:AddTriangle(P[a],P[b],P[d]) local n=mesh:AddNormal() mesh:SetFaceNormals(f,{n,n,n}) mesh:SetFaceColors(f,{k,k,k}) end
    mesh:RemoveUnused()
    local _,content=A:CreateDataModelContentAsync(Content.fromObject(mesh)) mesh:Destroy()
    local p=A:CreateMeshPartAsync(content,{CollisionFidelity=Enum.CollisionFidelity.Box})
    p.Name=name p.Parent=F
end
"""
FINISH = """
local F=game.ReplicatedStorage.IslandArtNew local shapes=require(game.ReplicatedStorage.FeedYourKaijuShared.IslandShapes)
local wrong={}
for name,shape in shapes do
    local p=F:FindFirstChild(name)
    if not p then table.insert(wrong,"no "..name) continue end
    if name~="Lagoon" and (p.Size-Vector3.new(table.unpack(shape.Size))).Magnitude>.05 then table.insert(wrong,name.." "..tostring(p.Size)) end
    p.Anchored=true p.CanCollide,p.CanTouch,p.CanQuery=false,false,false p.DoubleSided=true p.Color=Color3.new(1,1,1)
    p.Material=Enum.Material.SmoothPlastic p.CFrame=CFrame.identity
    if name=="Lagoon" then p.CastShadow=false end
end
if #wrong>0 then F:Destroy() return "NOT INSTALLED: "..table.concat(wrong,", ") end
local old=game.ReplicatedStorage:FindFirstChild("IslandArt") if old then old:Destroy() end
F.Name="IslandArt"
return #F:GetChildren().." shapes"
"""


def pack(arm):
    """Points and tones of arms.json in the packed form of the library."""
    colours = sorted({tuple(int(c) for c in t) for t in arm["tones"]})
    out = [struct.pack("<4H", 4096, len(arm["points"]), len(arm["faces"]), len(colours))]
    out += [struct.pack("<3h", *(round(c * 4096) for c in p)) for p in arm["points"]] + [bytes(c) for c in colours]
    out += [struct.pack("<4H", *f, colours.index(tuple(int(c) for c in t))) for f, t in zip(arm["faces"], arm["tones"])]
    return base64.b64encode(b"".join(out)).decode()


def draft(studio, folder):
    library = dict(re.findall(r'(\w+)="([^"]*)"', open(os.path.join(folder, "Library.luau")).read()))
    library.update({n: pack(a) for n, a in json.load(open(os.path.join(ROOT, "assets", "upload", "island", "arms.json"))).items()})
    known = json.load(open(os.path.join(ROOT, "src", "shared", "IslandShapes.json")))
    jobs = [(n, t) for n, t in sorted(library.items()) if n in known]
    lump, size = [], 0
    for i, (name, text) in enumerate(jobs):
        lump.append("bake(%s,%s)" % (quote(name), quote(text)))
        size += len(text)
        if size > 60000 or i == len(jobs) - 1:
            studio.lua(BAKE + "\n".join(lump))
            lump, size = [], 0
    lagoon = open(os.path.join(folder, "Lagoon.luau"), encoding="utf-8").read()
    studio.lua("local make=(function() %s end)() local got=make() got.part.Name='Lagoon' got.part.Parent=game.ReplicatedStorage.IslandArtNew" % lagoon)


def fetch(studio):
    if not ASSET:
        raise SystemExit("The model has not been uploaded yet: use --draft")
    print(studio.lua("""local I=game:GetService("InsertService") local got=I:LoadAssetVersion(I:GetLatestAssetVersionAsync(%d))
local F=Instance.new("Folder") F.Name="IslandArtNew"
for _,p in got:GetDescendants() do if p:IsA("MeshPart") then
    local q=p:Clone() q:ClearAllChildren()
    if q.Name=="Lagoon" then
        -- Colour with a soft edge: only a SurfaceAppearance shows the clear part of a picture as clear.
        local s=Instance.new("SurfaceAppearance") s.ColorMap=q.TextureID s.AlphaMode=Enum.AlphaMode.Transparency s.Parent=q
    end
    q.CollisionFidelity=Enum.CollisionFidelity.Box q.Parent=F
end end
F.Parent=game.ReplicatedStorage got:Destroy() return #F:GetChildren().." parts"
""" % ASSET))


def main(a):
    studio = Studio()
    start = time.time()
    if "--light" not in a:
        studio.lua('local x=game.ReplicatedStorage:FindFirstChild("IslandArtNew") if x then x:Destroy() end')
        if "--draft" in a:
            draft(studio, a[a.index("--draft") + 1])
        else:
            fetch(studio)
        print(studio.lua(FINISH), "(%.0f s)" % (time.time() - start))
    print(studio.lua(open(os.path.join(HERE, "light.luau"), encoding="utf-8").read()))


if __name__ == "__main__":
    main(sys.argv[1:])
