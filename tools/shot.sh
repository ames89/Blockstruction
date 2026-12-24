#!/usr/bin/env bash
# Real screenshot of a scene: tools/shot.sh <scene> <out.png> [game args]
set -euo pipefail
if [ $# -lt 2 ]; then
  echo "Uso: tools/shot.sh <escena> <salida.png> [args]" >&2
  exit 1
fi
scene="$1"
mkdir -p "$(dirname "$2")"
out="$(cd "$(dirname "$2")" && pwd)/$(basename "$2")"
shift 2

cd "$(dirname "$0")/.."
source tools/godot_path.sh
godot="$(godot_path)"
import_if_needed "$godot"

rm -f "$out"
set -- "$godot" --path . --rendering-driver opengl3 --audio-driver Dummy \
  --resolution 1280x720 -s tools/shot_runner.gd \
  -- "--shot-scene=$scene" "--shot-out=$out" "$@"
if [ "$(uname -s)" = "Linux" ] && [ -z "${DISPLAY:-}${WAYLAND_DISPLAY:-}" ]; then
  set -- xvfb-run -a "$@"
fi
"$@"

if [ ! -s "$out" ]; then
  echo "No se creó la captura $out" >&2
  exit 1
fi
