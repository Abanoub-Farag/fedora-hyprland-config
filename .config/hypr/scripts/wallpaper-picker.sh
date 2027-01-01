#!/usr/bin/env bash

set -euo pipefail

WALLPAPER_DIR="$HOME/Pictures/Wallpapers"

mapfile -d '' -t wallpapers < <(
  find "$WALLPAPER_DIR" -type f \
    \( -iname '*.jpg' -o -iname '*.jpeg' \
    -o -iname '*.png' -o -iname '*.webp' \
    -o -iname '*.gif' \) -print0 | sort -z
)

((${#wallpapers[@]})) || exit 0

selected=$(
  for i in "${!wallpapers[@]}"; do
    file="${wallpapers[$i]}"
    name="$(basename "$file")"

    printf 'img:%s:text:%s - %s\n' \
      "$file" "$i" "$name"
  done |
    wofi --show dmenu \
      --allow-images \
      --columns 3 \
      --width 90% \
      --height 85% \
      --define="image_size=280" \
      --prompt "Choose Wallpaper" \
      --cache-file /dev/null \
      --sort-order default \
      --style "$HOME/.config/wofi/power/wallpaper-active.css"
) || exit 0

[[ -n "$selected" ]] || exit 0

label="${selected##*:text:}"
index="${label%% - *}"

[[ "$index" =~ ^[0-9]+$ ]] || exit 1
((index < ${#wallpapers[@]})) || exit 1

"$HOME/.config/hypr/scripts/apply-wallpaper.sh" "${wallpapers[$index]}"
