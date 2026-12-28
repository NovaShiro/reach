#!/bin/bash
# How hard the chapters are for somebody who plays each stage once: tests/story.sh 2 3 4 ...   (side by side, up to four at a time)
# First once: tests/story.sh walk   It writes that player's save at the start of every chapter, and the others begin from there.
cd "$(dirname "$0")/.."; T=$(mktemp -d); export STATES=${STATES:-/tmp/story_states}; mkdir -p $STATES
for c in "$@"; do while [ $(jobs -r | wc -l) -ge 4 ]; do sleep 0.3; done; (CH=$c PART=balance XDG_DATA_HOME=$T/$c timeout 115 godot --headless --quit-after 5 res://tests/core_tests.tscn 2>&1 | grep -vE "^Godot|^$|resources still|RID|ObjectDB|resource.cpp|cleanup" > $T/$c.log) & done; wait
for c in "$@"; do cat $T/$c.log; done; rm -rf "$T"
