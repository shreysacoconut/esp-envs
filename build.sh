#!/usr/bin/env bash
# Compile a sketch.  Usage: ./scripts/build.sh [sketch_dir]
#   default sketch_dir: blink        default profile: glyph_c6 (PROFILE=esp32 for classic ESP32)
source "$(dirname "$0")/env.sh"

SKETCH="${1:-blink}"
echo ">> compiling $SKETCH  (profile: $PROFILE)"
acli compile -m "$PROFILE" "$ROOT/$SKETCH"
