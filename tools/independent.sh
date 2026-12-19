#!/usr/bin/env bash
# Fails when Tome's Elisp requires, or names a symbol of, incant.el or
# leyline: Tome depends on neither. docs/ is a user's config, and test/
# and tools/ are not the package.
set -euo pipefail
cd "$(dirname "$0")/.."
if grep -nE "[\`'](incant|leyline)\b|\b(incant|leyline)-[a-z-]+" tome*.el; then
  echo "Tome's Elisp names incant.el or leyline (above)" >&2
  exit 1
fi
