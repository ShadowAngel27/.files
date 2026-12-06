#!/usr/bin/env fish
# Makes the external monitor the primary screen for XWayland apps and games
# (they read this to decide where to open). Without an external monitor the
# first screen is used.
set -q DISPLAY; or set -x DISPLAY :0
type -q xrandr; or exit 0
for i in (seq 20)
    set name (hyprctl monitors -j | jq -r '([.[] | select(.name | test("^eDP") | not)][0] // .[0]).name // empty')
    if test -n "$name"; and xrandr --output $name --primary >/dev/null 2>&1
        exit 0
    end
    sleep 1
end
