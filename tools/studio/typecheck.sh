#!/bin/sh
# Type check of all Luau in src with the program of the VS Code extension. Old code has known messages, so compare with another
# commit: typecheck.sh [commit] prints only what is new since then (default HEAD). Nothing is changed in the project.
# The checker numbers its generated types differently every run, so those are left out of the comparison.
cd "$(dirname "$0")/../.." || exit 1
LSP=$(ls -d ~/.vscode/extensions/johnnymorganz.luau-lsp-*/bin/server | tail -1)
TYPES="$HOME/Library/Application Support/Code/User/globalStorage/johnnymorganz.luau-lsp/globalTypes.PluginSecurity.d.luau"
TMP=$(mktemp -d); trap 'rm -rf "$TMP"' EXIT
check() { (cd "$1" && rojo sourcemap default.project.json -o "$TMP/$2.json" >/dev/null 2>&1; "$LSP" analyze --sourcemap="$TMP/$2.json" --definitions="$TYPES" src 2>&1) | sed -E 's,^/.*/src/,src/,; s/\([0-9]+,[0-9]+(-[0-9,]+)?\)//; s/:[0-9]+:[0-9]+(-[0-9:]+)?//; s/(exactly )?.t[0-9]+ where .*/a generated type/' | sort >"$TMP/$2.txt"; }
mkdir "$TMP/old"; git archive "${1:-HEAD}" default.project.json src | tar -x -C "$TMP/old"
check "$TMP/old" old & check . new & wait
echo "messages: $(wc -l <"$TMP/old.txt") before, $(wc -l <"$TMP/new.txt") now. New:"; comm -13 "$TMP/old.txt" "$TMP/new.txt" | cut -c1-300
