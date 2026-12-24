#!/usr/bin/env python3
"""Uploads the units of assets/upload/army as private Models on the account of the place, one asset per unit.

  STUDIO_ID=... python3 tools/army/upload.py [unit ...]        without units: all that have no number yet
  --again   upload a unit that already has a number (after rebuilding it)

The numbers are kept in assets/upload/army/assets.json, which stays out of git like the models. A unit whose number is known
is never uploaded twice. An upload that was sent but not confirmed is kept there as an operation and asked for again.
"""
import json, os, sys, tempfile, time
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, "..", "studio"))
import studio
ROOT = os.path.abspath(os.path.join(HERE, "..", ".."))
OUT = os.path.join(ROOT, "assets", "upload", "army")
BOOK = os.path.join(OUT, "assets.json")


def answer(reply):
    """The connector gives "POST ... -> 200 OK" and then the json."""
    text = studio.Studio.text(reply)
    at = text.find("{")
    if at < 0: raise SystemExit("Error: " + text[:400])
    return json.JSONDecoder().raw_decode(text[at:])[0]


def main(a):
    again = "--again" in a
    names = [x for x in a if x != "--again"] or sorted(f[:-4] for f in os.listdir(OUT) if f.endswith(".glb"))
    for n in names:
        if not os.path.exists(os.path.join(OUT, n + ".glb")): raise SystemExit("Error: no model " + n)
    book = json.load(open(BOOK)) if os.path.exists(BOOK) else {}
    def keep(): json.dump(book, open(BOOK, "w"), indent=1, sort_keys=True)
    s = studio.Studio(True)
    try:
        owner = s.lua("return tostring(game.CreatorId)").strip()
        for n in names:
            row = book.get(n, {})
            if row.get("asset") and not again: print(n, "has", row["asset"]); continue
            if not row.get("operation"):
                ask = {"assetType": "Model", "displayName": "Army " + n, "description": "Raid unit", "creationContext": {"creator": {"userId": owner}}}
                raw = s.call("open_cloud_invoke", method="POST", endpoint="/assets/v1/assets", scopes=["asset:read", "asset:write"], body=json.dumps({"request": ask}),
                             files=[{"name": "fileContent", "path": os.path.join(OUT, n + ".glb"), "contentType": "model/gltf-binary"}])
                got = answer(raw)
                op = got.get("operationId") or got.get("path", "").split("/")[-1]
                if not op: raise SystemExit("Error: no operation for %s: %s" % (n, str(raw)[:400]))
                row = book[n] = {"operation": op}; keep()
            for _ in range(40):
                got = answer(s.call("open_cloud_invoke", method="GET", endpoint="/assets/v1/operations/" + row["operation"], scopes=["asset:read"]))
                if got.get("done"): break
                time.sleep(2)
            if not got.get("done"): print(n, "is not ready yet, run this again"); continue
            if "response" not in got: book.pop(n); keep(); raise SystemExit("Error: %s was refused: %s" % (n, str(got)[:400]))
            book[n] = {"asset": got["response"]["assetId"]}; keep()
            print(n, "->", book[n]["asset"], got["response"].get("moderationResult"))
    finally:
        s.p.terminate()


if __name__ == "__main__":
    if set(sys.argv[1:]) & {"-h", "--help"}: raise SystemExit(__doc__)
    main(sys.argv[1:])
