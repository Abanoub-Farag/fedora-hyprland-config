#!/usr/bin/env bash
set -euo pipefail

case "${1:-}" in
  clipboard|save) ;;
  *) echo "Usage: $0 {clipboard|save}" >&2; exit 2 ;;
esac

region=$(slurp) || exit 0
[[ -n "$region" ]] || exit 0

if [[ "$1" == save ]]; then
  directory="$HOME/Pictures/Screenshots"
  mkdir -p "$directory"
  file=$(mktemp --suffix=.png "$directory/$(date +%Y-%m-%d_%H-%M-%S)-XXXXXX")
  if ! grim -g "$region" "$file"; then
    rm -f "$file"
    exit 1
  fi
  wl-copy < "$file"
  notify-send "Screenshot" "Saved and copied"
else
  grim -g "$region" - | wl-copy
  notify-send "Screenshot" "Copied selection to clipboard"
fi
