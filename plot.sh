#!/usr/bin/env bash
# Live terminal plot of CSV serial data (pairs with ldr_plot/ldr_plot.ino).
# Usage: ./scripts/plot.sh [/dev/port] [plot.py args...]
#   ./scripts/plot.sh                       # autodetect port
#   ./scripts/plot.sh /dev/ttyACM0
#   ./scripts/plot.sh --raw                 # fixed 0..4095 y-axis
#   ./scripts/plot.sh --smooth 0.8          # heavier smoothing (0 = raw, default 0.5)
#   ./scripts/plot.sh /dev/ttyACM0 --min 0 --max 4095 --labels light,shade
# Quit with Ctrl-C.
#
# Zero-dependency: raw stty + a stdlib-only Python plotter (scripts/plot.py).
source "$(dirname "$0")/env.sh"

PORT=""
ARGS=()
for a in "$@"; do
  if [[ -z "$PORT" && "$a" == /dev/* ]]; then PORT="$a"; else ARGS+=("$a"); fi
done
PORT="${PORT:-$(detect_port)}"
[[ -z "$PORT" ]] && { echo "No ESP serial port found. Pass one: ./scripts/plot.sh /dev/ttyACM0"; exit 1; }

# after a re-flash the USB-Serial/JTAG CDC re-enumerates; wait for the node back
for _ in $(seq 1 50); do [[ -e "$PORT" ]] && break; sleep 0.1; done

BAUD="${BAUD:-115200}"
stty -F "$PORT" "$BAUD" cs8 -cstopb -parenb -echo -icanon min 0 time 0 clocal -crtscts

exec python3 "$ROOT/scripts/plot.py" "$PORT" ${ARGS[@]+"${ARGS[@]}"}
