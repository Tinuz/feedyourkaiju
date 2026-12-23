#!/bin/sh
# Every picture of Voltide at once, about half a minute: voltide_render.sh [folder], default design/Voltide/herontwerp
cd "$(dirname "$0")/../.." || exit 1
O=${1:-design/Voltide/herontwerp}; mkdir -p "$O"
shot() { TILE=$1 /Applications/Blender.app/Contents/MacOS/Blender --background --factory-startup --python tools/kaiju-species/voltide_shots.py -- $2 "$O/$3.jpg" $4 2>&1 | grep "^Hatchling\|^Adult\|^Evolved\|Error\|error"; }
stages() { for s in Hatchling Adult Evolved; do shot $1 $2 "$3-$(echo $s | tr A-Z a-z)" $s; done; }
stages 620 turn rondom &
stages 560 poses bewegingen &
{ shot 560 beside oud-naast-nieuw; shot 620 face gezichten; } &
{ shot 420 shape silhouetten; shot 460 looks kleurvarianten; } &
{ shot 620 raid spelcamera; shot 620 city stad; } &
wait
