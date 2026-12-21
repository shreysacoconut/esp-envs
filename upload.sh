#!/usr/bin/env bash
# Compile + flash.  Usage: ./scripts/upload.sh [sketch_dir] [/dev/port]
#   PROFILE=glyph_c6 (default) | esp32 | uno | nano
source "$(dirname "$0")/env.sh"

SKETCH="${1:-blink}"
PORT="${2:-$(detect_port)}"
[[ -z "$PORT" ]] && { echo "No serial port found. Plug the board in, or pass one: ./scripts/upload.sh $SKETCH /dev/ttyACM0"; exit 1; }

echo ">> uploading $SKETCH  (profile: $PROFILE)  ->  $PORT"
acli compile -m "$PROFILE" --upload --port "$PORT" "$ROOT/$SKETCH"
echo ">> done. ./scripts/monitor.sh $PORT to watch serial."
