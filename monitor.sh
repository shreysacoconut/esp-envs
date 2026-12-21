#!/usr/bin/env bash
# Serial monitor at 115200.  Usage: ./scripts/monitor.sh [/dev/port]
# Quit with Ctrl-C.
#
# Uses a raw stty+cat reader: on the C6's USB-Serial/JTAG this is reliable,
# whereas `arduino-cli monitor` can toggle DTR/RTS on open and miss output.
# For an interactive monitor that can also send to the board, run:
#   arduino-cli --config-file arduino-cli.yaml monitor -p <port> --config baudrate=115200
source "$(dirname "$0")/env.sh"

PORT="${1:-$(detect_port)}"
[[ -z "$PORT" ]] && { echo "No ESP serial port found. Pass one: ./scripts/monitor.sh /dev/ttyACM0"; exit 1; }
BAUD="${BAUD:-115200}"

echo ">> monitoring $PORT @ $BAUD  (Ctrl-C to quit)"
stty -F "$PORT" "$BAUD" cs8 -cstopb -parenb -echo -icanon min 1 time 0 clocal -crtscts
exec cat "$PORT"
