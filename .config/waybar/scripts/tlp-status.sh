#!/bin/bash

# Get the raw output from tlp-stat
raw_profile=$(tlp-stat -m 2>/dev/null | xargs)

# Strip the power source suffix (e.g., "balanced/BAT" -> "balanced")
profile=$(echo "$raw_profile" | cut -d'/' -f1)

# Fallback if the profile is empty
profile=${profile:-"unknown"}

# Set icon and CSS class based on the clean profile name
case "$profile" in
"performance")
  icon="🚀"
  class="performance"
  ;;
"balanced")
  icon="⚖️"
  class="balanced"
  ;;
"power-saver")
  icon="🍃"
  class="power-saver"
  ;;
*)
  icon="❓"
  class="unknown"
  ;;
esac

# Output in JSON format for Waybar
printf '{"text": "%s %s", "tooltip": "TLP Profile: %s", "class": "%s"}\n' \
  "$icon" "$profile" "$profile" "$class"
