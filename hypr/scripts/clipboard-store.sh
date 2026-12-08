#!/usr/bin/env bash
# Stores the clipboard content in the cliphist history.
# Started by the wl-paste watchers in hypr/autostart.lua; the clipboard content arrives on stdin.
#
# Limits that keep the history small:
#   MAX_ITEMS  when there are more entries, the oldest ones are deleted
#   MAX_BYTES  bigger entries (mostly large images) are not stored at all
# Clear everything by hand with: cliphist wipe
MAX_ITEMS=100
MAX_BYTES=$((5 * 1024 * 1024))   # 5 MiB

tmp=$(mktemp)
trap 'rm -f "$tmp"' EXIT

# Read at most one byte more than allowed: if that extra byte is there, the entry is too big
head -c $((MAX_BYTES + 1)) > "$tmp"
if [[ $(stat -c %s "$tmp") -gt $MAX_BYTES ]]; then
    exit 0
fi

cliphist -max-items "$MAX_ITEMS" store < "$tmp"
