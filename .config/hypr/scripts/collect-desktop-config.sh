#!/usr/bin/env bash
# Read-only diagnostic collector for Hyprland, power profiles, Waybar and Matugen.
# It does not modify configuration files. The final report is copied with wl-copy.

set -uo pipefail

if ! command -v wl-copy >/dev/null 2>&1; then
    printf 'Error: wl-copy is not installed or not in PATH. Install wl-clipboard first.\n' >&2
    exit 1
fi

REPORT_FILE="$(mktemp "${TMPDIR:-/tmp}/desktop-config-report.XXXXXX")" || exit 1
trap 'rm -f "$REPORT_FILE"' EXIT

MAX_FILE_BYTES=262144
HOME_DIR="${HOME:-}"
declare -A SEEN_FILES=()

section() {
    printf '\n\n============================================================\n%s\n============================================================\n' "$1" >> "$REPORT_FILE"
}

redact_stream() {
    # Redact common inline credentials and bearer tokens; skip obvious secret files below.
    sed -E \
        -e 's/((password|passwd|token|secret|api[_-]?key|client[_-]?secret|private[_-]?key)[[:space:]]*[:=][[:space:]]*).*/\1[REDACTED]/I' \
        -e 's/(Authorization:[[:space:]]*Bearer[[:space:]]+).*/\1[REDACTED]/I' \
        -e 's/(Bearer[[:space:]]+)[A-Za-z0-9._~+\/-]{12,}/\1[REDACTED]/I'
}

add_file() {
    local file="$1" realpath size
    [[ -f "$file" && -r "$file" ]] || return 0

    local base="${file##*/}"
    case "$base" in
        .env|.env.*|*.pem|*.key|*.p12|*.pfx|id_rsa|id_ed25519|known_hosts|authorized_keys)
            return 0
            ;;
    esac

    realpath="$(readlink -f -- "$file" 2>/dev/null || printf '%s' "$file")"
    [[ -n "${SEEN_FILES[$realpath]+present}" ]] && return 0
    SEEN_FILES["$realpath"]=1

    size="$(stat -c '%s' -- "$file" 2>/dev/null || printf '0')"
    if [[ "$size" =~ ^[0-9]+$ ]] && (( size > MAX_FILE_BYTES )); then
        printf '\n--- FILE: %s ---\n[Skipped: file is larger than %s bytes]\n' "$file" "$MAX_FILE_BYTES" >> "$REPORT_FILE"
        return 0
    fi

    {
        printf '\n--- FILE: %s ---\n' "$file"
        printf '%s\n' '--- CONTENT (common secrets redacted) ---'
        redact_stream < "$file"
        printf '\n%s\n' '--- END FILE ---'
    } >> "$REPORT_FILE"
}

collect_config_tree() {
    local dir="$1" file base
    [[ -d "$dir" ]] || return 0
    section "CONFIG FILES UNDER: $dir"

    while IFS= read -r -d '' file; do
        base="${file##*/}"
        case "$base" in
            *.conf|*.lua|*.sh|*.css|*.toml|*.ini|*.json|*.jsonc|*.service|*.target|*.timer|*.path|*.desktop|config|config.*|style.css)
                add_file "$file"
                ;;
        esac
    done < <(find "$dir" -maxdepth 6 -type f -size -"${MAX_FILE_BYTES}"c -print0 2>/dev/null | sort -z)
}

collect_matching_files() {
    local dir="$1" file
    [[ -d "$dir" ]] || return 0
    while IFS= read -r -d '' file; do
        if grep -IqE '(ac[[:space:]_-]*power|on[[:space:]_-]*ac|on[[:space:]_-]*battery|battery|power[[:space:]_-]*profile|power[[:space:]_-]*save|tlp|wallpaper|matugen|waybar|hyprctl|hyprland|blur|animation)' "$file" 2>/dev/null; then
            add_file "$file"
        fi
    done < <(find "$dir" -maxdepth 5 -type f \
        \( -name '*.sh' -o -name '*.bash' -o -name '*.conf' -o -name '*.lua' -o -name '*.service' -o -name '*.timer' -o -name '*.path' -o -name '*.desktop' -o -name '*.ini' -o -name '*.toml' \) \
        -size -"${MAX_FILE_BYTES}"c -print0 2>/dev/null | sort -z)
}

run_command() {
    local title="$1"; shift
    section "$title"
    if command -v "$1" >/dev/null 2>&1; then
        "$@" >> "$REPORT_FILE" 2>&1 || true
    else
        printf '%s: not found\n' "$1" >> "$REPORT_FILE"
    fi
}


