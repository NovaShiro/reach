#!/bin/bash
# Records moves as a film with sound: tests/record.sh OUT.mp4 HERO move1,move2 FRAMES   (30 frames a second; FORM and FOE as in film.sh)
cd "$(dirname "$0")/.."; T=$(mktemp -d); mkdir -p "$(dirname "$1")"
REC=1 BOT=film STAGE=$2 MOVES=$3 FRAMES=$4 BOT_OUT=$T XDG_DATA_HOME=$T timeout ${LIMIT:-280} xvfb-run -a -s "-screen 0 ${RES:-1280x576}x24" godot --write-movie $T/a.avi --fixed-fps 30 --rendering-driver opengl3 --resolution ${RES:-1280x576} > $T/log 2>&1
grep -E "SCRIPT|REC|^ERROR" $T/log | sort | uniq -c | head; F=$(grep -m1 "^REC" $T/log | awk '{print $3}')
ffmpeg -v error -y -ss $(python3 -c "print(($F-6)/30)") -i $T/a.avi -c:v libx264 -crf 20 -preset fast -pix_fmt yuv420p -movflags +faststart -c:a aac -b:a 160k "$1"; ffprobe -v error -show_entries format=duration,size -of csv=p=0 "$1"; rm -rf "$T"
