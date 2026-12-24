#!/usr/bin/env bash
# Runs the game: tools/play.sh [-- game args]
set -euo pipefail
cd "$(dirname "$0")/.."
source tools/godot_path.sh
godot="$(godot_path)"
import_if_needed "$godot"
exec "$godot" --path . "$@"
