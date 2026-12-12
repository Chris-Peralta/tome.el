#!/usr/bin/env bash
# Tome's own checks: its ERT suite, then the compatibility checks
# against the Incant voxmacs is checked against.
set -euo pipefail
cd "$(dirname "$0")/.."
tools/ert.sh 2>&1 | grep -Ev '^   passed'
tools/compat.sh
