#!/bin/sh
# Builds, checks and reads back all base models. Run from the project root: sh tools/kaiju-base/run.sh
B="${BLENDER:-C:/Program Files/Blender Foundation/Blender 5.2/blender.exe}"
go() { "$B" --background --factory-startup --python "tools/kaiju-base/$1.py" -- $2 2>&1 | grep -E "PROBLEM|STAGE|VERIFY|PART|RESULT|Error|line [0-9]"; }
go build --stages
go verify "Reptilian Mammalian Insectoid" & go verify "Aquatic Avian Crustacean" & go verify "Botanical Alien Biomechanical" &
wait
