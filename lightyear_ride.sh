#!/usr/bin/env bash
# Lightyear Ride: pedal away from Earth and hear its radio past (pairs with arduino/reed_bike).
# Usage: ./scripts/lightyear_ride.sh [/dev/port] [lightyear_ride.py args...]
#   ./scripts/lightyear_ride.sh                  # autodetect port
#   ./scripts/lightyear_ride.sh --ly-per-turn 2
#   ./scripts/lightyear_ride.sh --keys           # no bike: SPACE = one crank turn
# Quit with q or Ctrl-C. Add --mute for no sound.
source "$(dirname "$0")/env.sh"

PORT=""
ARGS=()
for a in "$@"; do
  if [[ -z "$PORT" && "$a" == /dev/* ]]; then PORT="$a"; else ARGS+=("$a"); fi
done
if [[ " ${ARGS[*]-} " == *" --keys "* && -z "$PORT" ]]; then
  exec python3 "$ROOT/scripts/lightyear_ride.py" ${ARGS[@]+"${ARGS[@]}"}
fi
PORT="${PORT:-$(ls /dev/ttyUSB* 2>/dev/null | head -1)}"
[[ -z "$PORT" ]] && { echo "No Nano found. Pass a port, or play with --keys."; exit 1; }

stty -F "$PORT" 115200 cs8 -cstopb -parenb -echo -icanon min 0 time 0 clocal -crtscts
exec python3 "$ROOT/scripts/lightyear_ride.py" "$PORT" ${ARGS[@]+"${ARGS[@]}"}
