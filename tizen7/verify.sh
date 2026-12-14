#!/usr/bin/env bash
# Checks a built public/build folder for things Chromium 94 can't handle.
# Usage: tizen7/verify.sh <public/build dir>
set -euo pipefail
build="${1:?usage: verify.sh <public/build dir>}"
fail=0

# CSS: @layer (Chrome 99) makes Chromium 94 drop whole stylesheets.
if grep -rl --include='*.css' '@layer' "$build"; then
  echo "verify.sh: @layer found in the CSS files above" >&2; fail=1
fi

# JS: syntax newer than ES2022 (Chromium 94 parses ES2022, including class static blocks).
npx --yes es-check@9.9.2 es2022 "$build/**/*.js" --silent || { echo "verify.sh: JS syntax newer than ES2022 found" >&2; fail=1; }

[ "$fail" = 0 ] && echo "verify.sh: OK"
exit "$fail"
