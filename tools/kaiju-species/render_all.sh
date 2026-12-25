#!/bin/sh
# Every review picture of one Kaiju at once, about a minute: render_all.sh NAME FOLDER
# NAME: a species in this folder (Voltide, Mantyx), a redesign (AlienKaiju, AvianKaiju, ...) or a base model (Crustacean, Avian, ...). Voltide's own folder is design/Voltide/herontwerp
cd "$(dirname "$0")/../.." || exit 1
[ $# -eq 2 ] || { echo "Usage: render_all.sh NAME FOLDER"; exit 2; }
N=$1 O=$2
F=$(echo "$N" | tr A-Z a-z).py
[ -f tools/kaiju-species/"$F" ] || [ -f tools/kaiju-base/bodies/"$F" ] || { echo "No species and no base model called $N"; exit 2; }
mkdir -p "$O" || exit 1
START=$(mktemp)
# Blender now and then crashes in the shader cache of macOS when many start at once, so a picture that is not there gets one more try.
shot() {
  for try in 1 2; do
    TILE=$1 /Applications/Blender.app/Contents/MacOS/Blender --background --factory-startup --python-exit-code 1 --python tools/kaiju-species/shots.py -- "$N" $2 "$O/$3.jpg" $4 2>&1 | grep "^SHOT\|Error"
    [ "$O/$3.jpg" -nt "$START" ] && return
    echo "NO PICTURE $3, try $try"
  done
}
stages() { for s in Hatchling Adult Evolved; do shot $1 $2 "$3-$(echo $s | tr A-Z a-z)" $s; done; }
case "$N" in Voltide|*Kaiju) OLD=oud-naast-nieuw ;; *) OLD= ;; esac
stages 620 turn rondom &
stages 560 poses bewegingen &
stages 400 walk lopen &
{ [ -z "$OLD" ] || shot 560 beside $OLD; shot 620 face gezichten; } &
{ shot 420 shape silhouetten; shot 460 looks kleurvarianten; } &
{ shot 620 raid spelcamera; shot 620 city stad; } &
wait
BAD=0
for f in rondom-hatchling rondom-adult rondom-evolved bewegingen-hatchling bewegingen-adult bewegingen-evolved lopen-hatchling lopen-adult lopen-evolved gezichten silhouetten kleurvarianten spelcamera stad $OLD; do
  [ "$O/$f.jpg" -nt "$START" ] || { echo "MISSING $O/$f.jpg"; BAD=1; }
done
rm "$START"
[ $BAD = 0 ] && echo "ALL PICTURES in $O"
exit $BAD
