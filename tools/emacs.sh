#!/usr/bin/env bash
# Runs a batch Emacs with Tome and its dependencies on the load path, and
# with TOME_INCANT_EL set, the incant.el checkout it names and that
# checkout's own dependencies.
dir=$(cd "$(dirname "$0")/.." && pwd)
incant=()
if [ -n "${TOME_INCANT_EL:-}" ]; then
  incant=(-L "$TOME_INCANT_EL" -L "$TOME_INCANT_EL/test")
fi
exec "${EMACS:-emacs}" -Q -batch "${incant[@]}" -L "$dir" -L "$dir/test" -L "$dir/test/incant" \
  -L "$dir/.deps/phony.el" -L "$dir/.deps/simulacrum.el" \
  -L "$dir/.deps/hatty.el" -L "$dir/.deps/cursorfree.el" -L "$dir/.deps/multiple-cursors.el" "$@"
