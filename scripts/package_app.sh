#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
APP_NAME=${APP_NAME:-GitHubCompanion}
APP_BUNDLE_ID=${APP_BUNDLE_ID:-com.github.GitHubCompanion}
APP_VERSION=${APP_VERSION:-0.1.0}
SCHEME=${SCHEME:-GitHubCompanion}
CONFIGURATION=${CONFIGURATION:-Release}
DERIVED_DATA=${DERIVED_DATA:-"$ROOT_DIR/.build/DerivedData"}
DIST_DIR=${DIST_DIR:-"$ROOT_DIR/dist"}

mkdir -p "$DIST_DIR"

XCODEPROJ=$(ls "$ROOT_DIR"/*.xcodeproj 2>/dev/null | head -n 1 || true)
if [[ -n "$XCODEPROJ" ]]; then
    xcodebuild \
        -project "$XCODEPROJ" \
        -scheme "$SCHEME" \
        -configuration "$CONFIGURATION" \
        -derivedDataPath "$DERIVED_DATA" \
        build

    APP_BUNDLE=$(find "$DERIVED_DATA/Build/Products" -name "${APP_NAME}.app" -maxdepth 4 -print -quit)
    if [[ -z "$APP_BUNDLE" ]]; then
        echo "Build succeeded but ${APP_NAME}.app not found. Set APP_NAME if your bundle differs." >&2
        exit 1
    fi

    rm -rf "$DIST_DIR/${APP_NAME}.app"
    cp -R "$APP_BUNDLE" "$DIST_DIR/${APP_NAME}.app"
    exit 0
fi

if [[ -f "$ROOT_DIR/Package.swift" ]]; then
    swift build -c release
    EXECUTABLE_PATH="$ROOT_DIR/.build/release/$APP_NAME"
    if [[ ! -f "$EXECUTABLE_PATH" ]]; then
        echo "SwiftPM build finished but executable not found at $EXECUTABLE_PATH." >&2
        exit 1
    fi

    APP_BUNDLE="$DIST_DIR/${APP_NAME}.app"
    CONTENTS_DIR="$APP_BUNDLE/Contents"
    MACOS_DIR="$CONTENTS_DIR/MacOS"
    RESOURCES_DIR="$CONTENTS_DIR/Resources"
    INFO_PLIST="$CONTENTS_DIR/Info.plist"

    rm -rf "$APP_BUNDLE"
    mkdir -p "$MACOS_DIR" "$RESOURCES_DIR"
    cp "$EXECUTABLE_PATH" "$MACOS_DIR/$APP_NAME"

    for bundle in "$ROOT_DIR/.build/release/"*.bundle; do
        if [[ -d "$bundle" ]]; then
            cp -R "$bundle" "$RESOURCES_DIR/"
        fi
    done

    cat <<PLIST > "$INFO_PLIST"
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleIdentifier</key>
    <string>$APP_BUNDLE_ID</string>
    <key>CFBundleName</key>
    <string>$APP_NAME</string>
    <key>CFBundleExecutable</key>
    <string>$APP_NAME</string>
    <key>CFBundlePackageType</key>
    <string>APPL</string>
    <key>CFBundleShortVersionString</key>
    <string>$APP_VERSION</string>
    <key>CFBundleVersion</key>
    <string>$APP_VERSION</string>
    <key>LSUIElement</key>
    <true/>
</dict>
</plist>
PLIST
    exit 0
fi

echo "No Xcode project or Package.swift found. Add build configuration before packaging." >&2
exit 1
