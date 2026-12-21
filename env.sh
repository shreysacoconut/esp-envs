#!/usr/bin/env bash
# Sourced by the other scripts. Project-local arduino-cli wrapper + helpers.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
export ROOT
CONFIG="$ROOT/arduino-cli.yaml"

# Build through a sketch.yaml *profile*, not a bare --fqbn. After ./scripts/trim.sh
# the toolchains live only under .arduino/data/internal/, and arduino-cli resolves
# those paths in profile mode but not in plain --fqbn mode.
#
#   PROFILE=glyph_c6  -> PCBCupid Glyph C6 (ESP32-C6), native USB, /dev/ttyACM*
#   PROFILE=esp32     -> classic ESP32 (Xtensa, WROOM), CH340/CP210x, /dev/ttyUSB*
#   PROFILE=uno       -> Arduino Uno (AVR), CH340, /dev/ttyUSB*  (sketches in arduino/)
#   PROFILE=nano      -> Arduino Nano (AVR, new bootloader), CH340, /dev/ttyUSB*
# Profiles are defined per sketch in <sketch>/sketch.yaml.
PROFILE="${PROFILE:-glyph_c6}"
export PROFILE

acli() { arduino-cli --config-file "$CONFIG" "$@"; }

# First serial port that looks like an ESP, unless PORT is already set.
# glyph_c6 shows up as /dev/ttyACM*, classic esp32 (CH340) as /dev/ttyUSB*.
detect_port() {
  if [[ -n "${PORT:-}" ]]; then echo "$PORT"; return; fi
  local p
  p="$(arduino-cli --config-file "$CONFIG" board list 2>/dev/null \
        | awk '/serial/ && (/esp32|ESP32|303a|Espressif/ || /ttyUSB/) {print $1; exit}')"
  [[ -z "$p" ]] && p="$(ls /dev/ttyACM0 /dev/ttyUSB0 2>/dev/null | head -1)"
  echo "$p"
}
