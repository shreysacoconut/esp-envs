#!/usr/bin/env bash
# Flash arduino/pin_stream, then walk through mapping the 6 switches to pins.
# Usage: ./scripts/mapswitches.sh [/dev/port] [--apply] [--no-flash]
#   --apply     write the result into arduino/monty + arduino/switches
#   --no-flash  pin_stream is already on the board
source "$(dirname "$0")/env.sh"
PROFILE=uno

PORT="" FLASH=1 ARGS=()
for a in "$@"; do
  case "$a" in
    /dev/*) PORT="$a" ;;
    --no-flash) FLASH=0 ;;
    *) ARGS+=("$a") ;;
  esac
done
PORT="${PORT:-$(detect_port)}"
[[ -z "$PORT" ]] && { echo "No serial port found. Pass one: ./scripts/mapswitches.sh /dev/ttyUSB0"; exit 1; }

if (( FLASH )); then
  echo ">> flashing arduino/pin_stream -> $PORT"
  acli compile -m uno --upload --port "$PORT" "$ROOT/arduino/pin_stream" >/dev/null
fi

stty -F "$PORT" 115200 cs8 -cstopb -parenb -echo -icanon min 0 time 0 clocal -crtscts
exec python3 "$ROOT/scripts/mapswitches.py" "$PORT" ${ARGS[@]+"${ARGS[@]}"}
