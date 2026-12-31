#!/bin/bash
# Rule tests and balance table, side by side
cd "$(dirname "$0")/.."; T=$(mktemp -d)
for p in rules balance info0 info1; do (PART=$p XDG_DATA_HOME=$T/$p timeout 110 godot --headless --quit-after 5 res://tests/core_tests.tscn 2>&1 | grep -vE "^Godot|^$|resources still|RID|ObjectDB|resource.cpp|cleanup" | head -110 > $T/$p.log) & done; wait
cat $T/rules.log $T/info0.log $T/info1.log $T/balance.log; grep -qE "SCRIPT ERROR|FAIL|Parse Error" $T/*.log && bad=1; for p in rules balance info0 info1; do grep -q " 0 failed" $T/$p.log || { echo "CUT OFF: $p never finished"; bad=1; }; done
rm -rf "$T"; [ -z "$bad" ] && echo "RESULT: PASS" || { echo "RESULT: FAIL"; exit 1; }
