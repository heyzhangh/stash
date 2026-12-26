#!/bin/bash
set -uo pipefail
R="$(cd "$(dirname "$0")" && pwd)"
S="$RUNNER_TEMP/s"; mkdir -p "$S"
k=$(mktemp); printf '%s' "$SRC_KEY" | tr -d '[:space:]' | base64 -d > "$k" 2>/dev/null
openssl cms -decrypt -binary -inform DER -in "$R/s.bin" -keyform DER -inkey "$k" 2>/dev/null | tar -xzf - -C "$S" 2>/dev/null || { rm -f "$k"; echo failed; exit 1; }
# 清单签名的私钥：平时也加密着，这里解开给发布用，跑完删掉
export SIGN="$RUNNER_TEMP/sign"
(umask 077; openssl cms -decrypt -binary -inform DER -in "$S/tools/data-repo/sign.bin" -keyform DER -inkey "$k" -out "$SIGN" 2>/dev/null)
rm -f "$k"; unset SRC_KEY
HOME_DIR="$R" bash "$S/tools/data-repo/go"; code=$?
rm -f "$SIGN"; exit $code
