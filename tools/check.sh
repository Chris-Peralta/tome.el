#!/usr/bin/env bash
# Tome's checks: its own ERT suite, which starts no Incant, then the
# compatibility checks against the Incant Tome is checked against.
set -euo pipefail
cd "$(dirname "$0")/.."
tools/independent.sh
tools/ert.sh 2>&1 | grep -Ev '^   passed'
tools/compat.sh
