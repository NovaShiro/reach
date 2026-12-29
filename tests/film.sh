#!/bin/bash
# Films single moves frame by frame at exact speed: tests/film.sh OUTDIR HERO move1,move2 FRAMES [FPS]
cd "$(dirname "$0")/.."; mkdir -p "$1"
BOT=film STAGE=$2 MOVES=$3 FRAMES=$4 BOT_OUT=$1 XDG_DATA_HOME=$(mktemp -d) timeout ${LIMIT:-100} xvfb-run -a -s "-screen 0 1280x576x24" godot --fixed-fps ${5:-20} --rendering-driver opengl3 --audio-driver Dummy --resolution 1280x576 2>&1 | grep -E "ERROR|WARN|film| at:|FAIL|STANCE" | head -${LINES_MAX:-20}
