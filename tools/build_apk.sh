#!/bin/bash
# Exports a signed APK. The test key lives in keys/ (never commit a store key).
cd "$(dirname "$0")/.."; mkdir -p build
export GODOT_ANDROID_KEYSTORE_RELEASE_PATH=${KEYSTORE:-$PWD/keys/bellwarden-test.keystore} GODOT_ANDROID_KEYSTORE_RELEASE_USER=${KEY_USER:-bellwarden} GODOT_ANDROID_KEYSTORE_RELEASE_PASSWORD=${KEY_PASS:-bellwarden}
godot --headless --export-release Android build/Bellwarden-0.8.0.apk
