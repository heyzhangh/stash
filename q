#!/bin/bash
set -uo pipefail
R="$(cd "$(dirname "$0")" && pwd)"
S="$RUNNER_TEMP/s"; mkdir -p "$S"
k=$(mktemp); printf '%s' "$SRC_KEY" | tr -d '[:space:]' | base64 -d > "$k" 2>/dev/null
openssl cms -decrypt -binary -inform DER -in "$R/s.bin" -keyform DER -inkey "$k" 2>/dev/null | tar -xzf - -C "$S" 2>/dev/null || { rm -f "$k"; echo failed; exit 1; }
rm -f "$k"; unset SRC_KEY
HOME_DIR="$R" bash "$S/tools/data-repo/go"
