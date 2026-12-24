#!/bin/sh
# The whole army at once, about three minutes: KITS=<folder with the POLYGON kits> tools/army/all.sh [build] [check] [export] [pictures]
# Without a step it does all four. Models go to assets/upload/army (never in git), pictures and numbers to design/Leger.
cd "$(dirname "$0")/../.." || exit 1
STEPS=${*:-build check export pictures}
OUT=design/Leger; mkdir -p $OUT
LOG=$(mktemp -d)
UNITS="Soldier Rocketeer Elite Car Tank SiegeTank Relay Launcher Helicopter Jet Gunship Drone Guardian1 Guardian2 Guardian3"
blend() { /Applications/Blender.app/Contents/MacOS/Blender --background --factory-startup --python-exit-code 1 --python "$@"; }
# five Blenders at a time, a group of units each
each() {
  for g in "Soldier Rocketeer Elite" "Car Tank SiegeTank Relay" "Launcher Helicopter Jet Gunship Drone" "Guardian1 Guardian2" "Guardian3"; do
    { blend tools/army/$1.py -- $g >"$LOG/$1-${g%% *}" 2>&1 || echo "$1 FAILED: $g" >>"$LOG/bad"; grep "^UNIT\|^CHECK\|PROBLEM\|^EXPORT\|Error" "$LOG/$1-${g%% *}" | cut -c1-130; } &
  done; wait
}
shot() { # out tile mode names...
  o=$1 t=$2; shift 2
  rm -f "$OUT/$o.jpg"
  # Blender now and then crashes in the shader cache of macOS when many start at once: one more try.
  for _ in 1 2; do TILE=$t blend tools/army/shots.py -- "$1" "$OUT/$o.jpg" $2 >"$LOG/$o" 2>&1; [ -f "$OUT/$o.jpg" ] && return; done
  echo "NO PICTURE $o" | tee -a "$LOG/bad"; grep "Error\|line [0-9]" "$LOG/$o"
}
for step in $STEPS; do
  case $step in
  build) [ -d "$KITS" ] || { echo "Error: set KITS to the folder with the POLYGON kits"; exit 2; }; each build ;;
  check|export) each $step ;;
  pictures)
    { shot strijd 0 battle "Village City Metropolis"; shot rondom-soldaten 440 turn "Soldier Rocketeer Elite"; shot dorp 0 parade "Soldier Rocketeer Car Tank Guardian1"; } &
    { shot spelcamera 0 raid "Village City Metropolis"; shot rondom-mechs 480 turn "Guardian1 Guardian2 Guardian3"; shot stad 0 parade "Relay Launcher Helicopter Jet Guardian2"; } &
    { shot silhouetten 340 shape "$UNITS"; shot rondom-voertuigen 440 turn "Car Tank SiegeTank Relay Launcher"; shot rondom-vliegtuigen 440 turn "Helicopter Jet Gunship Drone"; shot metropool 0 parade "Elite Drone SiegeTank Gunship Guardian3"; } &
    { shot beweging-mk1 270 clips Guardian1; shot beweging-soldaat 270 clips Soldier; } &
    { shot beweging-mk2 270 clips Guardian2; shot beweging-raketsoldaat 270 clips Rocketeer; shot ragdoll 270 throw x; } &
    { shot beweging-mk3 270 clips Guardian3; shot beweging-elite 270 clips Elite; } &
    wait ;;
  *) echo "Error: no step $step"; exit 2 ;;
  esac
  [ -f "$LOG/bad" ] && { cat "$LOG/bad"; exit 1; }
done
echo "ARMY DONE"
