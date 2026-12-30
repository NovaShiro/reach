#!/bin/bash
# Exports a signed APK. The test key lives in keys/ (never commit a store key).
cd "$(dirname "$0")/.."; mkdir -p build
export GODOT_ANDROID_KEYSTORE_RELEASE_PATH=${KEYSTORE:-$PWD/keys/bellwarden-test.keystore} GODOT_ANDROID_KEYSTORE_RELEASE_USER=${KEY_USER:-bellwarden} GODOT_ANDROID_KEYSTORE_RELEASE_PASSWORD=${KEY_PASS:-bellwarden}
# Built from a copy whose pictures are sized for phone screens; FULL=1 packs the full-size art instead (over 1.5 GB).
OUT=$PWD/build/TheLastDivinity-0.18.7.apk
[ -n "$FULL" ] && { OUT=$PWD/build/TheLastDivinity-0.18.7-full.apk; python3 tools/import_note.py; }
if [ -z "$FULL" ]; then python3 tools/phone_copy.py; cd build/phone; fi
godot --headless --export-release Android "$OUT"
