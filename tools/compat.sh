#!/usr/bin/env bash
# Tome against the Incant voxmacs is checked against: Incant accepts the
# grammar Emacs sends, which is the one the vocabulary file gives the
# measurement tools, and parses each conformance case to what it says.
# Every set has a script writer or a sample.
set -euo pipefail
cd "$(dirname "$0")/.."
incant=$(../voxmacs/tools/incant-bin.sh)
sent=$(mktemp --suffix=.json)
trap 'rm -f "$sent"' EXIT
tools/emacs-grammars.sh "$sent"
"$incant" conformance -sent "$sent" grammar/vocabulary.json grammar/conformance.json
# The script writers are Incant's Go until they move to Tome.
tome=$(pwd)
(cd ../incant && go run ./cmd/testaudio -commands "$tome" check)
