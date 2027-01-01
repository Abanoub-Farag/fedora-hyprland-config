#!/usr/bin/env bash

set -euo pipefail

PROFILE="${1:-}"

case "$PROFILE" in
power-saver)
  LABEL="Power Saver"
  ;;
balanced)
  LABEL="Balanced"
  ;;
performance)
  LABEL="Performance"
  ;;
*)
  echo "Usage: $0 {power-saver|balanced|performance}"
  exit 1
  ;;
esac

if ! command -v tlpctl >/dev/null 2>&1; then
  echo "Error: tlpctl not found"
  exit 1
fi

tlpctl "$PROFILE"

if command -v notify-send >/dev/null 2>&1; then
  notify-send "Power Profile" "Switched to $LABEL" || true
fi
