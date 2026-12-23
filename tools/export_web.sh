#!/usr/bin/env bash
# Exports the web version to export/web/.
set -euo pipefail
cd "$(dirname "$0")/.."
source tools/godot_path.sh
godot="$(godot_path)"
tools/get_web_template.sh

out="export/web"
rm -rf "$out"
mkdir -p "$out"
log="$(mktemp)"
trap 'rm -f "$log"' EXIT

"$godot" --headless --path . --import >/dev/null
# Headless Godot can exit with 0 after a failure, so the output is checked too.
status=0
"$godot" --headless --path . --export-release Web "$out/index.html" 2>&1 | tee "$log" || status=$?
if [ "$status" -ne 0 ] || grep -q 'ERROR' "$log"; then
  echo "FALLÓ: exportar web" >&2
  exit 1
fi
for file in index.html index.js index.wasm index.pck; do
  if [ ! -s "$out/$file" ]; then
    echo "FALLÓ: falta $out/$file" >&2
    exit 1
  fi
done
