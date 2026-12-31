#!/bin/bash
# Plays the real game with simulated taps. tests/ui.sh OUTDIR [WxH]
cd "$(dirname "$0")/.."; O=$1; R=${2:-1600x720}; mkdir -p "$O"
bot(){ BOT=$1 STAGE=$2 BOT_OUT=$O timeout 75 xvfb-run -a -s "-screen 0 ${R}x24" godot --rendering-driver opengl3 --audio-driver Dummy --resolution $R 2>&1 | grep -vE "^$|^Godot|OpenGL|godot-cpu|V-Sync|set_use_vsync|ObjectDB|cleanup|resources still|resource.cpp" | sed "s/^/[$1 $2] /" | head -40; }
if [ -n "$3" ]; then for t in $3; do bot $t & done; else bot beam & bot stars & bot menus & bot battle & bot trials & bot gods a & bot gods b & bot climb a & bot climb b & bot climb c & bot climb d & bot boss 1-7 & bot boss 1-8 & fi; wait
