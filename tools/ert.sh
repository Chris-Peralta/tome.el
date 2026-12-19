#!/usr/bin/env bash
# Runs Tome's own ERT suite against the pinned dependencies, with no
# voice front end: each phrase a test says runs the commands the record,
# test/commands.eld, holds for it. The tests of test/incant run Tome
# through incant.el, in tools/compat.sh only.
set -euo pipefail
cd "$(dirname "$0")/.."
tools/deps.sh
unset TOME_ERT
loads=(); for f in test/*-test.el; do loads+=(-l "$f"); done
tools/emacs.sh "${loads[@]}" -f ert-run-tests-batch-and-exit
