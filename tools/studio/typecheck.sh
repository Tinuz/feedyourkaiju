#!/bin/sh
# Type check of all Luau in src with the program of the VS Code extension. Old code has known messages, so compare with another
# commit: typecheck.sh [commit] prints only what is new since then (default HEAD). Nothing is changed in the project.
# Works on a Mac and in Git Bash on Windows. Without the extension: set LUAU_LSP to the program (releases of JohnnyMorganz/luau-lsp
# on GitHub) and LUAU_TYPES to its globalTypes.d.luau.
# The checker numbers its generated types differently every run, so those are left out of the comparison.
cd "$(dirname "$0")/../.." || exit 1
LSP=${LUAU_LSP:-$(ls -d ~/.vscode/extensions/johnnymorganz.luau-lsp-*/bin/server* 2>/dev/null | tail -1)}
STORE="Code/User/globalStorage/johnnymorganz.luau-lsp/globalTypes.PluginSecurity.d.luau"
for f in "$LUAU_TYPES" "$HOME/Library/Application Support/$STORE" "$APPDATA/$STORE"; do [ -f "$f" ] && TYPES=$f && break; done
[ -x "$LSP" ] && [ -n "$TYPES" ] || { echo "luau-lsp or its types not found, see the top of this file"; exit 1; }
TMP=$(mktemp -d); trap 'rm -rf "$TMP"' EXIT
check() { (cd "$1" && rojo sourcemap default.project.json -o "$TMP/$2.json" >/dev/null 2>&1; "$LSP" analyze --sourcemap="$TMP/$2.json" --definitions="$TYPES" src 2>&1) | tr -d '\r' | sed -E 's,^.*[/\\]src[/\\],src/,; :a; s,^(src[^(:]*)\\,\1/,; ta; s/\([0-9]+,[0-9]+(-[0-9,]+)?\)//; s/:[0-9]+:[0-9]+(-[0-9:]+)?//; s/(exactly )?.t[0-9]+ where .*/a generated type/' | sort >"$TMP/$2.txt"; }
mkdir "$TMP/old"; git archive "${1:-HEAD}" default.project.json src | tar -x -C "$TMP/old"
check "$TMP/old" old & check . new & wait
echo "messages: $(wc -l <"$TMP/old.txt") before, $(wc -l <"$TMP/new.txt") now. New:"; comm -13 "$TMP/old.txt" "$TMP/new.txt" | cut -c1-300
