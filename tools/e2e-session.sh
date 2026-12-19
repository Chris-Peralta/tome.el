#!/usr/bin/env bash
# Tome's session driver for Incant's end-to-end runner: `prepare` fetches
# the dependencies once; `run` drives Emacs through the session the
# environment names (tools/e2e.el) and prints its result line.
set -euo pipefail
dir=$(cd "$(dirname "$0")/.." && pwd)
case ${1:-} in
  prepare) "$dir/tools/deps.sh" ;;
  run) TOME_INCANT_EL=$(cd "${INCANT_EL_SOURCE:?set INCANT_EL_SOURCE to an incant.el checkout}" && pwd) \
         exec "$dir/tools/emacs.sh" -l "$dir/tools/e2e.el" ;;
  *) echo "usage: $0 prepare|run" >&2; exit 2 ;;
esac
