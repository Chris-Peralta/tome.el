#!/usr/bin/env bash
# Writes to $1 the grammar incant.el (INCANT_EL_SOURCE) sends the helper
# for each vocabulary of Tome's,
# without the slots it fills at runtime, as a JSON object by vocabulary
# name, which tools/compat.sh has Incant compare with the vocabulary file.
set -euo pipefail
cd "$(dirname "$0")/.."
tools/deps.sh
TOME_INCANT_EL=$(cd "${INCANT_EL_SOURCE:?set INCANT_EL_SOURCE to an incant.el checkout}" && pwd)
export TOME_INCANT_EL
out=$(realpath -m "$1")
tools/emacs.sh -l test/incant/tome-incant.el \
  --eval "(with-temp-file \"$out\"
            (insert (let ((incant-grammar--runtime-slots nil)) (json-serialize
                     (mapcar (lambda (v) (cons v (incant-grammar-protocol-vocabulary v)))
                             '(awake code dictation mixed mixed-code))))))"
