#!/usr/bin/env bash
# Tome against incant.el and the Incant it is checked against: every
# ERT test, those of test/incant too, each phrase run through incant.el,
# each typed word parsed by that Incant and checked against the records,
# test/incant/parses.eld and the commands incant.el handed Tome,
# test/commands.eld (with -record, writes the records instead); Incant
# accepts the grammar Emacs sends, which is the one the vocabulary file
# gives the measurement tools, and parses each conformance case to what
# it says. Tome's script writers build against Incant's Go packages,
# and every set has a writer or a sample.
set -euo pipefail
cd "$(dirname "$0")/.."
INCANT_ERT=check
[ "${1:-}" = -record ] && INCANT_ERT=record
TOME_ERT=$INCANT_ERT
export INCANT_ERT TOME_ERT
tools/deps.sh
incantel=$(cd "${INCANT_EL_SOURCE:?set INCANT_EL_SOURCE to an incant.el checkout}" && pwd)
"$incantel/tools/deps.sh"
for dep in phony.el simulacrum.el; do
  if [ "$(git -C ".deps/$dep" rev-parse HEAD)" != "$(git -C "$incantel/.deps/$dep" rev-parse HEAD)" ]; then
    echo "compat: Tome and $incantel pin $dep differently" >&2
    exit 1
  fi
done
TOME_INCANT_EL=$incantel
export TOME_INCANT_EL
incant=$("$incantel/tools/incant-bin.sh")
INCANT_PROGRAM=$incant
export INCANT_PROGRAM
INCANT_CONFIG_DIR=$(mktemp -d)
export INCANT_CONFIG_DIR
tmp=$(mktemp -d)
sent=$tmp/sent.json
trap 'rm -rf "$tmp" "$INCANT_CONFIG_DIR"' EXIT
loads=(-l test/incant/tome-incant.el); for f in test/*-test.el test/incant/*-test.el; do loads+=(-l "$f"); done
tools/emacs.sh "${loads[@]}" -f ert-run-tests-batch-and-exit 2>&1 | grep -Ev '^   passed'
tools/emacs-grammars.sh "$sent"
"$incant" conformance -sent "$sent" grammar/vocabulary.json grammar/conformance.json
# Tome's go.mod requires the Incant incant.el pins; a local Incant
# source is used through a workspace.
version=$(sed -n 's/^(defconst incant-helper-version "\(.*\)"/\1/p' "$incantel/incant-install.el")
grep -qx "require github.com/Chris-Peralta/incant v$version" go.mod ||
  { echo "go.mod does not require Incant v$version, which incant.el pins" >&2; exit 1; }
if [ -n "${INCANT_SOURCE:-}" ]; then
  GOWORK=$tmp/go.work
  source=$(tools/incant-source.sh)
  printf 'go 1.27\n\nuse (\n\t%s\n\t%s\n)\n' "$PWD" "$source" > "$GOWORK"
  export GOWORK
fi
go vet ./...
go test -count=1 ./...
go run ./tools/scripts check
