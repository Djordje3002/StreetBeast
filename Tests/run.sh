#!/bin/sh
set -eu
cd "$(dirname "$0")/.."
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
swiftc -module-cache-path "$work/modules" \
    StreetBeast/Models/Exercise.swift StreetBeast/Models/TrainingPlan.swift \
    StreetBeast/Models/WorkoutSession.swift StreetBeast/Utils/XPLeveling.swift \
    StreetBeast/Utils/WorkoutXP.swift Tests/main.swift -o "$work/check"
"$work/check"
