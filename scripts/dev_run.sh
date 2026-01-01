#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
APP_NAME=${APP_NAME:-GitHubCompanion}
SCHEME=${SCHEME:-GitHubCompanion}
DERIVED_DATA=${DERIVED_DATA:-"$ROOT_DIR/.build/DerivedData"}

XCODEPROJ=$(ls "$ROOT_DIR"/*.xcodeproj 2>/dev/null | head -n 1 || true)
if [[ -n "$XCODEPROJ" ]]; then
    xcodebuild \
        -project "$XCODEPROJ" \
        -scheme "$SCHEME" \
        -configuration Debug \
        -derivedDataPath "$DERIVED_DATA" \
        build

    APP_BUNDLE=$(find "$DERIVED_DATA/Build/Products" -name "${APP_NAME}.app" -maxdepth 4 -print -quit)
    if [[ -z "$APP_BUNDLE" ]]; then
        echo "Debug build succeeded but ${APP_NAME}.app not found." >&2
        exit 1
    fi

    open "$APP_BUNDLE"
    exit 0
fi

if [[ -f "$ROOT_DIR/Package.swift" ]]; then
    swift run
    exit 0
fi

echo "No Xcode project or Package.swift found." >&2
exit 1
