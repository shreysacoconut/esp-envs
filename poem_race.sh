#!/usr/bin/env bash
# Poem Race: pedal the exercise bike to reveal a poem (pairs with arduino/reed_bike).
# Usage: ./scripts/poem_race.sh [/dev/port] [poem_race.py args...]
#   ./scripts/poem_race.sh                  # autodetect port
#   ./scripts/poem_race.sh --time 60 --turns 4
#   ./scripts/poem_race.sh --keys           # no bike: SPACE = one crank turn
# Quit with q or Ctrl-C.
source "$(dirname "$0")/env.sh"

PORT=""
ARGS=()
for a in "$@"; do
  if [[ -z "$PORT" && "$a" == /dev/* ]]; then PORT="$a"; else ARGS+=("$a"); fi
done
if [[ " ${ARGS[*]-} " == *" --keys "* && -z "$PORT" ]]; then
  exec python3 "$ROOT/scripts/poem_race.py" ${ARGS[@]+"${ARGS[@]}"}
fi
PORT="${PORT:-$(ls /dev/ttyUSB* 2>/dev/null | head -1)}"
[[ -z "$PORT" ]] && { echo "No Nano found. Pass a port, or play with --keys."; exit 1; }

stty -F "$PORT" 115200 cs8 -cstopb -parenb -echo -icanon min 0 time 0 clocal -crtscts
exec python3 "$ROOT/scripts/poem_race.py" "$PORT" ${ARGS[@]+"${ARGS[@]}"}
