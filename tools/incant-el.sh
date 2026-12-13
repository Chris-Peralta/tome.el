#!/usr/bin/env bash
# Prints the directory of the incant.el Tome requires: the commit
# tools/incant-el.pin names, fetched into .deps/, or with
# INCANT_EL_SOURCE set, the checkout there. Until the pin names a
# commit, the incant.el beside Tome, as the repository they are split
# from holds it.
set -euo pipefail
cd "$(dirname "$0")/.."
if [ -n "${INCANT_EL_SOURCE:-}" ]; then
  cd "$INCANT_EL_SOURCE" && pwd
  exit
fi
read -r url rev < tools/incant-el.pin
if [ "$rev" = unpinned ]; then
  if [ -f ../incant.el/incant.el ]; then
    cd ../incant.el && pwd
    exit
  fi
  echo "tools/incant-el.pin names no commit yet: set INCANT_EL_SOURCE to an incant.el checkout" >&2
  exit 1
fi
dir=.deps/incant.el
if [ ! -d "$dir/.git" ]; then git clone -q "$url" "$dir"; fi
if [ "$(git -C "$dir" rev-parse HEAD)" != "$rev" ]; then
  git -C "$dir" fetch -q origin && git -C "$dir" checkout -q "$rev"
fi
echo "$PWD/$dir"
