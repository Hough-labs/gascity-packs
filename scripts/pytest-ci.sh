#!/usr/bin/env bash
# scripts/pytest-ci.sh — the Python pack test set, in one place.
#
# This is the set CI runs (.github/workflows/ci.yml, "Run Python pack tests")
# and the rig gate runs. The directory list lives only here, so the two cannot
# drift (gc-ch43y): add a pack's tests dir to this list and both pick it up.
#
# Usage: scripts/pytest-ci.sh [pytest args...]
#        Extra arguments pass through to pytest, e.g. --collect-only.
set -euo pipefail
cd "$(dirname "$0")/.."
# runtime-herdr-core supervises Linux process trees; its unit tier fails on macOS
# upstream too. CI (Linux) runs it; a local gate on a Mac says that it did not.
linux_only=(runtime-herdr-core/tests/unit runtime-herdr-core/soak/tests)
if [ "$(uname -s)" != Linux ]; then
    echo "pytest-ci: NOT RUN on $(uname -s): ${linux_only[*]} (Linux only)" >&2
    linux_only=()
fi
exec python3 -m pytest tests contributing-to-gascity/tests gascity/tests discord/tests github/tests oversight-rig/tests slack-full/tests slack-channel/tests pr-pipeline/tests profiler/tests gauntlet-tdd/tests ${linux_only[@]+"${linux_only[@]}"} -q "$@"
