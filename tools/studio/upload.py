"""Uploads .glb files as private Models on the account of the open place. Used by tools/army/upload.py and
tools/kaiju-species/upload.py; run those.

The numbers are kept in a book (json) that stays out of git. A model whose number is known is never uploaded twice. An upload
that was sent but not confirmed is kept in the book as an operation and asked for again.
"""
import json, os, time
import studio


def answer(reply):
    """The connector gives "POST ... -> 200 OK" and then the json."""
    text = studio.Studio.text(reply)
    at = text.find("{")
    if at < 0: raise SystemExit("Error: " + text[:400])
    return json.JSONDecoder().raw_decode(text[at:])[0]


def upload(files, book_path, title, description, again=False):
    """files: name -> path of the .glb. title: put before the name in the account."""
    for n, p in files.items():
        if not os.path.exists(p): raise SystemExit("Error: no model " + n)
    os.makedirs(os.path.dirname(book_path), exist_ok=True)
    book = json.load(open(book_path)) if os.path.exists(book_path) else {}
    def keep():
        with open(book_path, "w") as f: json.dump(book, f, indent=1, sort_keys=True)
    s = studio.Studio(True)
    try:
        owner = s.lua("return tostring(game.CreatorId)").strip()
        for n, p in files.items():
            row = book.get(n, {})
            if row.get("asset") and not again: print(n, "has", row["asset"]); continue
            if not row.get("operation"):
                ask = {"assetType": "Model", "displayName": title + n, "description": description, "creationContext": {"creator": {"userId": owner}}}
                raw = s.call("open_cloud_invoke", method="POST", endpoint="/assets/v1/assets", scopes=["asset:read", "asset:write"], body=json.dumps({"request": ask}),
                             files=[{"name": "fileContent", "path": os.path.abspath(p), "contentType": "model/gltf-binary"}])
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
            print(n, "->", book[n]["asset"], got["response"].get("moderationResult"), flush=True)
    finally:
        s.p.terminate()
