#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
SRC="${1:-$ROOT/../minecraft-web-replica/dist}"
DEST="$ROOT/app/src/main/assets/public"

if [ ! -d "$SRC" ]; then
  echo "Web distribution directory not found: $SRC" >&2
  echo "Usage: $0 [path-to-web-dist]" >&2
  exit 1
fi

mkdir -p "$DEST"
find "$DEST" -mindepth 1 -maxdepth 1 ! -name '.gitkeep' -exec rm -rf {} +
cp -R "$SRC/." "$DEST/"

echo "Copied web assets from $SRC to $DEST"
