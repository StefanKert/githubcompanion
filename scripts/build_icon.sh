#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
SOURCE_ICON=${SOURCE_ICON:-"$ROOT_DIR/Assets/AppIcon.svg"}
OUTPUT_DIR=${OUTPUT_DIR:-"$ROOT_DIR/Assets/AppIcon.appiconset"}

if [[ ! -f "$SOURCE_ICON" ]]; then
    echo "Missing source icon at $SOURCE_ICON. Set SOURCE_ICON to your SVG or PNG." >&2
    exit 1
fi

echo "Icon pipeline not configured yet. Add your rasterization steps in scripts/build_icon.sh." >&2
exit 1
