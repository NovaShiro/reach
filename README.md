# Bellwarden: Echoes of the Hush

An original, offline, single-player anime RPG for Android. Godot 4.6.3, GDScript. No servers, accounts, ads or purchases.

## Install on a phone
1. Copy `Bellwarden-0.10.2.apk` to the phone and tap it.
2. Android asks to allow installs from that app (Files, Chrome...). Allow it, then tap Install.
3. Needs Android 7 or newer, 64-bit (almost every phone since 2017).

New versions install over the old one and keep saves, as long as they are signed with the same key.

## Open and build
- Open `project.godot` in Godot 4.6.3 and press Play.
- `tools/build_apk.sh` makes a signed APK in `build/`. It needs Godot's Android export templates, an Android SDK with build-tools, and a keystore. Defaults to the test key in `keys/`, which is not in version control. Keep a copy: without it, updates cannot install over the old game.
- For Google Play, create a private store key and switch the export to Gradle/AAB (not set up yet).

## Test
- `tests/t.sh` checks rules and saves, then simulates every stage, both dungeons, survival and several line-ups. It ends with RESULT: PASS or FAIL.
- `tests/ui.sh OUTDIR 1600x720` plays the real game with simulated taps and saves screenshots (Linux, xvfb).

## Art and sound
Everything in `assets/` is generated: `node tools/build_assets.mjs [chars|bg|ui]` and `python3 tools/audio/make_audio.py`. See `docs/ASSETS.md`. The combat rules are explained in `docs/COMBAT.md`.
