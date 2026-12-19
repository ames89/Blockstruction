#!/usr/bin/env bash
# Downloads Godot 4.8-stable into .godot-bin/ (Linux only).
set -euo pipefail
cd "$(dirname "$0")/.."

if [ "$(uname -s)" = "Darwin" ]; then
  echo "Instala Godot 4.8 en /Applications"
  exit 0
fi

name="Godot_v4.8-stable_linux.x86_64"
if [ -x ".godot-bin/$name" ]; then
  exit 0
fi

tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
curl -fsSL -o "$tmp/godot.zip" \
  "https://github.com/godotengine/godot/releases/download/4.8-stable/$name.zip"
mkdir -p .godot-bin
unzip -oq "$tmp/godot.zip" -d .godot-bin/
chmod +x ".godot-bin/$name"
