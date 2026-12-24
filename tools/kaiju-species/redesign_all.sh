#!/bin/sh
# Files and pictures of the redesigned base models, about seven minutes for all eight: redesign_all.sh [Name ...]
# Two at a time, so that the computer stays usable. Writes to design/Kaiju-Redesign/<Name> and checks every file.
cd "$(dirname "$0")/../.." || exit 1
[ $# -gt 0 ] || set -- Mammalian Insectoid Aquatic Avian Crustacean Botanical Alien Biomechanical
LOG=$(mktemp -d)
one() {
  /Applications/Blender.app/Contents/MacOS/Blender --background --factory-startup --python-exit-code 1 --python tools/kaiju-species/redesign_build.py -- "$1" >"$LOG/$1" 2>&1 || { echo "FAILED $1"; grep -A9 "RESULT\|Error" "$LOG/$1"; return 1; }
  grep "^RESULT" "$LOG/$1"
  sh tools/kaiju-species/render_all.sh "$1Kaiju" "design/Kaiju-Redesign/$1/beelden" >"$LOG/$1" 2>&1 || { echo "FAILED pictures of $1"; grep "Error\|MISSING" "$LOG/$1"; return 1; }
  grep "^ALL" "$LOG/$1"
}
BAD=0
while [ $# -gt 0 ]; do
  one "$1" & P=$!; shift
  Q=; [ $# -gt 0 ] && { one "$1" & Q=$!; shift; }
  wait $P || BAD=1
  [ -z "$Q" ] || wait $Q || BAD=1
done
# The nine next to each other: pups, grown, and evolved, and the last two in black.
line() { TILE=420 /Applications/Blender.app/Contents/MacOS/Blender --background --factory-startup --python-exit-code 1 --python tools/kaiju-species/lineup.py -- "design/Kaiju-Redesign/overzicht-$1.jpg" $2 3 $3 Voltide MammalianKaiju InsectoidKaiju AquaticKaiju AvianKaiju CrustaceanKaiju BotanicalKaiju AlienKaiju BiomechanicalKaiju >"$LOG/$1" 2>&1 || { echo "FAILED $1"; grep Error "$LOG/$1"; return 1; }; }
line hatchling Hatchling color & A=$!; line adult Adult color & P=$!; wait $A || BAD=1; wait $P || BAD=1
line evolved Evolved color & A=$!; line silhouet-adult Adult black & P=$!; wait $A || BAD=1; wait $P || BAD=1
line silhouet-evolved Evolved black || BAD=1
rm -r "$LOG"
[ $BAD = 0 ] && echo "ALL DONE"
exit $BAD
