#!/usr/bin/env bash
# Downloads the Godot 4.8 web export template into .godot-bin/ (any system).
# It comes inside the 1.3 GB package with every template; only one file is kept.
set -euo pipefail
cd "$(dirname "$0")/.."

# No threads: GitHub Pages cannot send the headers that threads need.
name="web_nothreads_release.zip"
if [ -f ".godot-bin/$name" ]; then
  exit 0
fi

tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
curl -fsSL -o "$tmp/templates.zip" \
  "https://github.com/godotengine/godot/releases/download/4.8-stable/Godot_v4.8-stable_export_templates.tpz"
unzip -oq -j "$tmp/templates.zip" "templates/$name" -d "$tmp"
mkdir -p .godot-bin
mv "$tmp/$name" .godot-bin/
