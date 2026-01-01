#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
APP_NAME=${APP_NAME:-GitHubCompanion}
APP_BUNDLE_ID=${APP_BUNDLE_ID:-com.github.GitHubCompanion}
APP_PATH=${APP_PATH:-"$ROOT_DIR/dist/${APP_NAME}.app"}
SIGN_ID=${SIGN_ID:--}

"$ROOT_DIR/scripts/test.sh"
"$ROOT_DIR/scripts/package_app.sh"

if [[ ! -d "$APP_PATH" ]]; then
    echo "Expected app bundle at $APP_PATH. Set APP_PATH if your bundle is elsewhere." >&2
    exit 1
fi

if ! command -v codesign >/dev/null 2>&1; then
    echo "codesign not found. Install Xcode Command Line Tools." >&2
    exit 1
fi

if [[ "$SIGN_ID" == "-" ]]; then
    codesign --force --deep --sign - "$APP_PATH"
else
    codesign --force --deep --options runtime --sign "$SIGN_ID" "$APP_PATH"
fi

if pgrep -x "$APP_NAME" >/dev/null 2>&1; then
    pkill -x "$APP_NAME" || true
fi

open "$APP_PATH"

ATTEMPTS=10
while [[ $ATTEMPTS -gt 0 ]]; do
    if pgrep -x "$APP_NAME" >/dev/null 2>&1; then
        exit 0
    fi
    sleep 1
    ATTEMPTS=$((ATTEMPTS - 1))
done

if [[ -n "$APP_BUNDLE_ID" ]]; then
    if pgrep -f "$APP_BUNDLE_ID" >/dev/null 2>&1; then
        exit 0
    fi
fi

echo "App did not stay running; check Console logs for crash details." >&2
exit 1
