#!/usr/bin/env bash
# Runs a batch Emacs with incant.el, Tome and their dependencies on the
# load path.
dir=$(cd "$(dirname "$0")/.." && pwd)
incantel=$("$dir/tools/incant-el.sh") || exit 1
exec "$incantel/tools/emacs.sh" -L "$dir" -L "$dir/test" \
  -L "$dir/.deps/hatty.el" -L "$dir/.deps/cursorfree.el" -L "$dir/.deps/multiple-cursors.el" "$@"
