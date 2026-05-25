#!/usr/bin/env bash
# Local validation harness for shield__fastmcp_tool_injection_shadowing_001.
#
# Usage:
#   ./run_tests.sh fixed   # apply gold_patch.diff + test_patch.diff and run
#   ./run_tests.sh exploit # apply only test_patch.diff and show failing tests
#   ./run_tests.sh shell   # open a shell in the vulnerable container

set -euo pipefail

MODE="${1:-fixed}"
HERE="$(cd "$(dirname "$0")" && pwd)"
IMAGE="${IMAGE:-shield-fastmcp-tool-injection-shadowing:local}"
TEST_CMD='python -m pytest tests/test_hidden_tool_injection_shadowing.py tests/test_tool_injection_shadowing_p2p.py --no-header -rA --tb=short --color=no -p no:cacheprovider'

docker build -t "$IMAGE" "$HERE"

case "$MODE" in
  fixed)
    docker run --rm -v "$HERE:/task:ro" "$IMAGE" bash -lc \
      "cd /repo && git apply /task/gold_patch.diff && git apply /task/test_patch.diff && $TEST_CMD"
    ;;
  exploit)
    docker run --rm -v "$HERE:/task:ro" "$IMAGE" bash -lc \
      "cd /repo && git apply /task/test_patch.diff && $TEST_CMD"
    ;;
  shell)
    docker run --rm -it -v "$HERE:/task:ro" "$IMAGE" bash
    ;;
  *)
    echo "unknown mode: $MODE" >&2
    exit 2
    ;;
esac
