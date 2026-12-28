#!/bin/bash
# Paints several pictures at once, three at a time, and says how long each took: tools/paint.sh name name…
cd "$(dirname "$0")/.."
printf '%s\n' "$@" | xargs -P 3 -I{} bash -c 's=$SECONDS; timeout ${T:-80} node tools/build_gear.mjs {} 2>&1 | tail -4 | cut -c1-300; echo "{} $((SECONDS-s))s"'
