#!/usr/bin/env bash
set -uo pipefail

COLORS_FILE="${XDG_STATE_HOME:-$HOME/.local/state}/desktop-theme/hyprland-colors.env"

if [[ ! -r "$COLORS_FILE" ]]; then
    echo "Hyprland Matugen colors not available: $COLORS_FILE" >&2
    exit 1
fi

active="$(sed -n 's/^ACTIVE_BORDER=//p' "$COLORS_FILE" | tail -n 1)"
inactive="$(sed -n 's/^INACTIVE_BORDER=//p' "$COLORS_FILE" | tail -n 1)"

if [[ ! "$active" =~ ^[[:xdigit:]]{8}$ || ! "$inactive" =~ ^[[:xdigit:]]{8}$ ]]; then
    echo "Invalid Hyprland color values in $COLORS_FILE" >&2
    exit 1
fi

if ! command -v hyprctl >/dev/null 2>&1; then
    echo "hyprctl not available in PATH; skipping live Hyprland color update." >&2
    exit 0
fi

lua="hl.config({ general = { col = { active_border = \"rgba(${active})\", inactive_border = \"rgba(${inactive})\" } } })"

# During session startup Hyprland's IPC socket may not be ready yet.
for attempt in {1..30}; do
    if hyprctl version >/dev/null 2>&1; then
        result="$(hyprctl eval "$lua" 2>&1)"
        status=$?
        if (( status == 0 )) && ! grep -qiE '(^|[[:space:]])(error|failed)(:|[[:space:]]|$)' <<< "$result"; then
            echo "Applied Matugen borders: active=$active inactive=$inactive"
            exit 0
        fi
        echo "Hyprland eval failed: $result" >&2
        exit 1
    fi
    sleep 0.5
done

echo "Hyprland IPC did not become ready; colors will apply on the next Matugen run." >&2
# Matugen color generation should still succeed even if the compositor is not ready.
exit 0
