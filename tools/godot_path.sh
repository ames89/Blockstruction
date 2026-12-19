#!/usr/bin/env bash
# Source this file and call godot_path to print the Godot executable.
# Search order: $GODOT, godot in PATH, /Applications on macOS, .godot-bin/.

godot_path() {
  local root mac_app linux_bin
  root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
  mac_app="/Applications/Godot.app/Contents/MacOS/Godot"
  linux_bin="$root/.godot-bin/Godot_v4.8-stable_linux.x86_64"

  if [ -n "${GODOT:-}" ]; then
    if [ ! -x "$GODOT" ]; then
      echo "GODOT apunta a '$GODOT', que no es un ejecutable." >&2
      return 1
    fi
    echo "$GODOT"
  elif command -v godot >/dev/null 2>&1; then
    command -v godot
  elif [ "$(uname -s)" = "Darwin" ] && [ -x "$mac_app" ]; then
    echo "$mac_app"
  elif [ "$(uname -s)" = "Linux" ] && [ -x "$linux_bin" ]; then
    echo "$linux_bin"
  else
    echo "No encontré Godot 4.8." >&2
    echo "  macOS: instala Godot 4.8 estándar en /Applications." >&2
    echo "  Linux: corre tools/get_godot.sh." >&2
    echo "  O define GODOT con la ruta al ejecutable." >&2
    return 1
  fi
}
