#!/usr/bin/env bash
# Applies the Tizen 7 (Chromium 94) changes to a Grafana source checkout.
# Usage: tizen7/apply.sh <grafana-source-dir>
# Fails loudly if the upstream layout changed, instead of producing a build that silently doesn't work.
set -euo pipefail

here="$(cd "$(dirname "$0")" && pwd)"
src="${1:?usage: apply.sh <grafana-source-dir>}"
cd "$src"

die() { echo "apply.sh: $*" >&2; exit 1; }

if [ -d scripts/rspack ] && [ ! -f scripts/webpack/webpack.prod.js ]; then
  die "this Grafana version builds with rspack (13.x+); the Tizen 7 changes for it aren't written yet"
fi
for f in .browserslistrc public/app/app.ts scripts/webpack/postcss.config.js scripts/webpack/webpack.prod.js; do
  [ -f "$f" ] || die "expected file missing: $f"
done

# 1. Target Chromium 94 in production builds (esbuild lowers syntax from this list).
grep -q '^\[production\]' .browserslistrc || die ".browserslistrc has no [production] section"
awk '/^\[production\]/{print; print "chrome 94"; skip=1; next} /^\[/{skip=0} !skip' .browserslistrc > .browserslistrc.new
mv .browserslistrc.new .browserslistrc

# 2. Polyfill JavaScript built-ins Chromium 94 lacks (structuredClone, findLast, toSorted, Object.groupBy, ...).
grep -q "^import 'core-js/stable';" public/app/app.ts || sed -i "1i import 'core-js/stable';" public/app/app.ts

# 3. Flatten @layer (Chrome 99) and add light-dark() fallbacks (Chrome 123).
grep -q "autoprefixer" scripts/webpack/postcss.config.js || die "postcss.config.js no longer looks like the one this was written for"
cp "$here/postcss.config.js" scripts/webpack/postcss.config.js

# 4. No source maps (only lowers build memory). Newer 12.4.x reads NO_SOURCEMAP=1 instead.
sed -i "s/devtool: 'source-map',/devtool: false,/" scripts/webpack/webpack.prod.js

echo "apply.sh: Tizen 7 changes applied to $src"
