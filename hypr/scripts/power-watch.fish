#!/usr/bin/env fish
# Runs in the background: calls power-mode.fish whenever the charger is plugged or unplugged.
# Only the charger is watched, because the battery level also sends an event on every change.

# Names of the charger devices (ACAD, AC, ADP1, ...)
set chargers
for ps in /sys/class/power_supply/*
    set type (cat $ps/type 2>/dev/null)
    test "$type" = Mains -o "$type" = USB; and set chargers $chargers (basename $ps)
end
test (count $chargers) -gt 0; or exit 0

stdbuf -oL udevadm monitor --udev --subsystem-match=power_supply | while read -l line
    set hit 0
    for c in $chargers
        string match -q "*/power_supply/$c *" -- $line; and set hit 1
    end
    test $hit -eq 1; or continue
    sleep 1
    ~/.config/hypr/scripts/power-mode.fish plug
end
