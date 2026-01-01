#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
SCHEME=${SCHEME:-GitHubCompanion}
DERIVED_DATA=${DERIVED_DATA:-"$ROOT_DIR/.build/DerivedData"}

XCODE_SELECT_PATH=$(xcode-select -p 2>/dev/null || true)
if [[ "$XCODE_SELECT_PATH" == "/Library/Developer/CommandLineTools"* ]] && [[ -d "/Applications/Xcode.app" ]] && [[ -z "${ALLOW_CLT:-}" ]]; then
    echo "Xcode-select is using Command Line Tools, which can cause SDK mismatches for SwiftPM." >&2
    echo "Switch to full Xcode with: sudo xcode-select -s /Applications/Xcode.app/Contents/Developer" >&2
    echo "Or set ALLOW_CLT=1 to force CLT." >&2
    exit 1
fi

if [[ -f "$ROOT_DIR/Package.swift" ]]; then
    swift test
    exit 0
fi

XCODEPROJ=$(ls "$ROOT_DIR"/*.xcodeproj 2>/dev/null | head -n 1 || true)
if [[ -n "$XCODEPROJ" ]]; then
    xcodebuild \
        -project "$XCODEPROJ" \
        -scheme "$SCHEME" \
        -derivedDataPath "$DERIVED_DATA" \
        test
    exit 0
fi

echo "No test runner found. Add a Package.swift or Xcode project." >&2
exit 1
