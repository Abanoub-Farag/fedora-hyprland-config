#!/usr/bin/env bash

set -euo pipefail

SCRIPT_DIR="$HOME/.config/hypr/scripts"

exec "$SCRIPT_DIR/apply-wallpaper.sh" \
    --restore \
    "$HOME/Pictures/Wallpapers/Wallpaper.jpg"
