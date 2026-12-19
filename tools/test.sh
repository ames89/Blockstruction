#!/usr/bin/env bash
# Imports the project and runs the GUT suites: tools/test.sh [unit] [integration]
# Without arguments it runs both.
set -euo pipefail
cd "$(dirname "$0")/.."
source tools/godot_path.sh
godot="$(godot_path)"

log="$(mktemp)"
trap 'rm -f "$log"' EXIT

# Headless Godot can exit with 0 after a failure, so the output is checked too.
run_checked() {
  local name="$1" status=0
  shift
  "$@" 2>&1 | tee "$log" || status=$?
  if [ "$status" -ne 0 ] || grep -qE 'FAILED|ERROR' "$log"; then
    echo "FALLÓ: $name" >&2
    exit 1
  fi
}

# The import log is long, so it is only shown when something is wrong.
import_out="$(run_checked "importar" "$godot" --headless --path . --import 2>&1)" || {
  echo "$import_out"
  exit 1
}

if [ $# -eq 0 ]; then
  set -- unit integration
fi
for suite in "$@"; do
  run_checked "$suite" "$godot" --headless --path . -s addons/gut/gut_cmdln.gd \
    "-gdir=res://tests/$suite" -gexit
  # GUT exits with 0 when it finds no tests.
  if ! grep -q 'All tests passed' "$log"; then
    echo "FALLÓ: $suite no corrió ninguna prueba" >&2
    exit 1
  fi
done
