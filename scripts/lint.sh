#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)

if ! command -v swiftformat >/dev/null 2>&1; then
    echo "swiftformat is not installed." >&2
    exit 1
fi

if ! command -v swiftlint >/dev/null 2>&1; then
    echo "swiftlint is not installed." >&2
    exit 1
fi

if ! command -v pnpm >/dev/null 2>&1; then
    echo "pnpm is not installed." >&2
    exit 1
fi

SWIFTFORMAT_PATHS=()
if [[ -d "$ROOT_DIR/src" && -d "$ROOT_DIR/test" ]]; then
    SWIFTFORMAT_PATHS+=("$ROOT_DIR/src" "$ROOT_DIR/test")
elif [[ -d "$ROOT_DIR/Sources" && -d "$ROOT_DIR/Tests" ]]; then
    SWIFTFORMAT_PATHS+=("$ROOT_DIR/Sources" "$ROOT_DIR/Tests")
else
    echo "No Swift source directories found for swiftformat." >&2
    exit 1
fi

swiftformat "${SWIFTFORMAT_PATHS[@]}"
swiftlint --strict
if [[ -f "$ROOT_DIR/package.json" ]]; then
    pnpm check
else
    echo "Skipping pnpm check: no package.json found."
fi
