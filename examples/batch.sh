#!/usr/bin/env bash

set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
REDUCER="$ROOT_DIR/bin/reduce-video"

INPUT_DIR="${1:-}"
MODE="${2:-hq}"

if [[ -z "$INPUT_DIR" ]]; then
  echo "Usage: ./examples/batch.sh <dir> [hq|compact|copy]" >&2
  exit 1
fi

if [[ ! -d "$INPUT_DIR" ]]; then
  echo "[error] directory not found: $INPUT_DIR" >&2
  exit 1
fi

find "$INPUT_DIR" -maxdepth 1 -type f \
  \( -iname '*.mp4' -o -iname '*.mov' -o -iname '*.m4v' \) \
  ! -iname '*.optimized.*' \
  -print0 |
while IFS= read -r -d '' file; do
  "$REDUCER" --input "$file" --mode "$MODE"
done
