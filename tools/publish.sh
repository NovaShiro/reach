#!/bin/bash
# Puts a finished APK on the repository's Releases page, for files too big to send in chat (up to 2 GB).
# tools/publish.sh APK TAG "TITLE" NOTES_FILE
# The signed file goes up in pieces on its own temporary branch; GitHub joins them, checks the sum, makes the release and removes the branch.
set -e
A=$(realpath "$1"); TAG=$2; TITLE=$3; NOTES=$(realpath "$4"); B=release-upload-$TAG
cd "$(dirname "$0")/.."; MAIN=$(git rev-parse HEAD); URL=$(git remote get-url origin)
[ "$(stat -c %s "$A")" -lt 2147483648 ] || { echo "GitHub takes files up to 2 GB"; exit 1; }
W=$PWD/build/upload; rm -rf "$W"; mkdir -p "$W/.github/workflows"; cp tools/release.yml "$W/.github/workflows/"
N=$(git config user.name || true); M=$(git config user.email || true)
cd "$W"; git init -q -b "$B"; git config user.name "$N"; git config user.email "$M"; git config core.compression 0; git remote add origin "$URL"
cp "$NOTES" notes.md; echo "$TAG" > tag; echo "$TITLE" > title; echo "$MAIN" > commit; basename "$A" > name; sha256sum < "$A" | cut -d' ' -f1 > sum
send() { git add -A; git commit -q -m "$1"; for t in 1 2 3 4; do timeout 280 git push -q -f origin "$B" && return; sleep $((t * 4)); done; exit 1; }
send "Upload $TAG"
[ -n "$TRY" ] && exit 0
split -b 95M -d "$A" piece.; mkdir hold; mv piece.* hold/; echo hold > .git/info/exclude
while ls hold/* >/dev/null 2>&1; do for p in $(ls hold | head -4); do mv "hold/$p" .; done; send "Pieces"; echo "$(ls piece.* | wc -l) pieces up"; done
echo 1 > ready; send "Ready"; cd ../..; rm -rf "$W"
