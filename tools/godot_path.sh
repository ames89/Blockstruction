#!/usr/bin/env bash
# Source this file and call godot_path to print the Godot executable, or
# import_if_needed to refresh .godot/ when project files changed.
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

# Running the game does not refresh the class list in .godot/, so after a git pull
# new `class_name` scripts fail with "Could not find type". This imports only when a
# project file or folder is newer than the last import. Call it from the repo root.
import_if_needed() {
  local godot="$1" stamp=".godot/last_import" changed log status=0
  if [ -f "$stamp" ]; then
    changed="$(find project.godot src levels assets addons tests \
      -path tests/shots -prune -o -newer "$stamp" -print)"
    if [ -z "$changed" ]; then
      return 0
    fi
  fi
  echo "Actualizando el proyecto de Godot…" >&2
  log="$("$godot" --headless --path . --import 2>&1)" || status=$?
  if [ "$status" -ne 0 ]; then
    echo "$log" >&2
    echo "FALLÓ: importar el proyecto" >&2
    return 1
  fi
  touch "$stamp"
}
