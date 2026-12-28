#!/usr/bin/env bash
# Runs one CI command. On failure, publishes the end of its output as an error
# annotation so the reason is visible on the check run itself.
# Usage: tool/ci_step.sh "<title>" <command> [args...]
set -uo pipefail
title="$1"
shift
log="$(mktemp)"
"$@" 2>&1 | tee "$log"
status=${PIPESTATUS[0]}
if [ "$status" -ne 0 ]; then
  message="$(tail -n 60 "$log" | tail -c 3500)"
  message="${message//'%'/'%25'}"
  message="${message//$'\r'/'%0D'}"
  message="${message//$'\n'/'%0A'}"
  echo "::error title=${title} failed::${message}"
fi
exit "$status"
