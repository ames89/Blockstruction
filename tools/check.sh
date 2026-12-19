#!/usr/bin/env bash
# Format, lint and unit tests.
set -euo pipefail
cd "$(dirname "$0")/.."

if ! command -v gdlint >/dev/null 2>&1; then
  echo "No encontré gdlint. Corre: source .venv/bin/activate (ver AGENTS.md)" >&2
  exit 1
fi

gdformat --check src levels tools tests
gdlint src levels tools tests
tools/test.sh unit
