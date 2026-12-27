#!/bin/bash
# Records scenes of the preview film from the running game: tests/trailer.sh OUTDIR scene...
cd "$(dirname "$0")/.."; O=$1; shift; mkdir -p "$O"
printf "[display]\nwindow/size/viewport_width=1600\nwindow/size/window_width_override=1600\nwindow/size/window_height_override=720\n" > override.cfg; trap "rm -f override.cfg" EXIT
for s in "$@"; do BOT=trailer STAGE=$s XDG_DATA_HOME=$(mktemp -d) timeout ${LIMIT:-280} xvfb-run -a -s "-screen 0 1600x720x24" godot --write-movie "$O/$s.avi" --fixed-fps 30 --rendering-driver opengl3 --resolution 1600x720 2>&1 | grep -E "SCRIPT|SCENE|SKILL|BOT|Parse| at: .*res" | sed "s/^/[$s] /" | sort | uniq -c | head -8 & done; wait
