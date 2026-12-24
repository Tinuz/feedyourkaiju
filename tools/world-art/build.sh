#!/usr/bin/env bash
# Rebuilds sets and previews: ./build.sh <plan> [set ...] ; PREVIEW=folder renders the views, VIEWS="key game" picks some.
B="${BLENDER:-C:/Program Files/Blender Foundation/Blender 5.2/blender.exe}"; cd "$(dirname "$0")"; plan=$1; shift; L="${PREVIEW:-.}"
for s in "$@"; do "$B" -b --factory-startup --python set_$s.py -- --sheet=$L/s_$s.png > $L/$s.log 2>&1 & done
"$B" -b --factory-startup --python build_ground.py -- $plan > $L/ground_$plan.log 2>&1 & wait
grep -h -E "rror|@@|line [0-9]+, in <mod" $L/ground_$plan.log $(for s in "$@"; do echo $L/$s.log; done)
for v in ${VIEWS:-key game map}; do "$B" -b --factory-startup --python preview.py -- $plan $L $v > $L/pv_${plan}_$v.log 2>&1 & done; wait
grep -h -E "rror|@@" $L/pv_${plan}_*.log | sort | uniq
