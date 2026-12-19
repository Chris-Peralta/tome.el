#!/usr/bin/env bash
# Prints the directory of Incant's source at the release the incant.el
# checkout INCANT_EL_SOURCE names pins, fetched into .deps/, for
# Incant's measurement tools and Tome's Go; or with INCANT_SOURCE set,
# the checkout there.
set -euo pipefail
cd "$(dirname "$0")/.."
if [ -n "${INCANT_SOURCE:-}" ]; then
  cd "$INCANT_SOURCE" && pwd
  exit
fi
incantel=${INCANT_EL_SOURCE:?set INCANT_EL_SOURCE to an incant.el checkout}
version=$(sed -n 's/^(defconst incant-helper-version "\(.*\)"/\1/p' "$incantel/incant-install.el")
dir=.deps/incant-src-$version
if [ ! -d "$dir/.git" ]; then
  git clone -q --depth 1 --branch "v$version" https://github.com/Chris-Peralta/incant "$dir"
fi
echo "$PWD/$dir"
