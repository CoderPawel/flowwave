#!/usr/bin/env bash
# Runs a command up to N times, waiting 30 s, 60 s, ... between attempts.
# CI uses it only for steps that download from servers outside GitHub's cache
# (Maven Central, GitHub release assets), which sometimes answer 429 or 5xx.
# Usage: scripts/retry.sh <attempts> <command> [args...]
set -uo pipefail

if [ "$#" -lt 2 ] || ! [[ "$1" =~ ^[1-9][0-9]*$ ]]; then
  echo "usage: $0 <attempts> <command> [args...]" >&2
  exit 64
fi

attempts=$1
shift

for ((attempt = 1; attempt <= attempts; attempt++)); do
  "$@"
  status=$?
  if [ "$status" -eq 0 ]; then
    exit 0
  fi
  if [ "$attempt" -lt "$attempts" ]; then
    wait_seconds=$((attempt * 30))
    echo "::warning::Attempt $attempt of $attempts failed with exit code $status: $*; retrying in ${wait_seconds}s" >&2
    sleep "$wait_seconds"
  fi
done

echo "::error::All $attempts attempts failed: $*" >&2
exit "$status"
