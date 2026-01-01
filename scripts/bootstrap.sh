#!/usr/bin/env bash
set -euo pipefail

MISSING=()

for tool in swift swiftformat swiftlint pnpm; do
    if ! command -v "$tool" >/dev/null 2>&1; then
        MISSING+=("$tool")
    fi
done

if [[ ${#MISSING[@]} -gt 0 ]]; then
    echo "Missing tools: ${MISSING[*]}" >&2
    echo "Install required tooling, then re-run bootstrap." >&2
    exit 1
fi

echo "Tooling looks ready."
