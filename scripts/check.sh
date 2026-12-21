#!/usr/bin/env bash
# The one check for this repo: lint, tests, then the production build.
# `npm run build` already runs `tsc -noEmit`, so it doubles as the typecheck.
# Needs dependencies installed first (`npm ci`). Takes about 15 seconds.
set -euo pipefail

cd "$(dirname "$0")/.."

if [ ! -d node_modules ]; then
	echo "node_modules is missing: run npm ci first." >&2
	exit 1
fi

echo "== lint"
npm run --silent lint

echo "== test"
npm test --silent

echo "== build (tsc + esbuild)"
npm run --silent build

echo "check.sh: all checks passed"
