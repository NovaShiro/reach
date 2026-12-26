#!/bin/bash
# Rebuilds char.bundle.js after editing char2.js (run "npm install" here first).
cd "$(dirname "$0")" && npx esbuild char2.js --bundle --format=iife --outfile=char.bundle.js --log-level=warning
