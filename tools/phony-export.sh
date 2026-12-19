#!/usr/bin/env bash
# Writes the vocabulary file from the phony definitions in
# tome-vocabulary.el: to grammar/vocabulary.json, or to $1.
set -euo pipefail
cd "$(dirname "$0")/.."
tools/deps.sh
TOME_INCANT_EL=$(cd "${INCANT_EL_SOURCE:?set INCANT_EL_SOURCE to an incant.el checkout}" && pwd)
export TOME_INCANT_EL
out=$(realpath -m "${1:-grammar/vocabulary.json}")
tools/emacs.sh -l incant-phony -l tome-vocabulary \
  --eval "(progn (incant-phony-use (tome-define-vocabulary)) (incant-phony-write \"$out\"))"
