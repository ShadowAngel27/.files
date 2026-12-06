#!/usr/bin/env fish
# Screenshots with grim (capture), slurp (area selection) and satty (edit, save, copy).
#
# usage: screenshot.fish region | screen
#   region  select an area with the mouse, then annotate it in satty
#   screen  capture the monitor that has the focus
#
# Files are saved in ~/Pictures/Screenshots. satty is configured in ~/.config/satty/config.toml;
# the image is also copied to the clipboard there. Without satty the image goes straight to the clipboard.

set dir ~/Pictures/Screenshots
mkdir -p $dir
set file $dir/(date +%Y%m%d_%H%M%S).png

switch "$argv[1]"
    case region
        set area (slurp -d)
        or exit 0   # selection cancelled with Escape
        set capture grim -g "$area" -
    case screen
        set mon (hyprctl monitors -j | jq -r '.[] | select(.focused) | .name')
        set capture grim -o "$mon" -
    case '*'
        echo "usage: screenshot.fish region | screen" >&2
        exit 1
end

if type -q satty
    $capture | satty --filename - --output-filename $file
else
    $capture | tee $file | wl-copy -t image/png
    notify-send -t 2000 Screenshot "Saved to $file"
end
