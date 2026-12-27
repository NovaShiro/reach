#!/bin/bash
# Fetches the public-domain (CC0) recordings make_audio.py plays: Versilian Community Sample Library and VSCO 2 Community Edition.
set -e; cd "$(dirname "$0")/../.."; mkdir -p build/samples; cd build/samples
for r in VCSL VSCO-2-CE; do [ -d $r ] || git clone -q --depth 1 https://github.com/sgossner/$r $r; done
