-- Default monitor rule: every screen runs at its preferred (native) mode and is
-- placed automatically next to the others, with scale 1.
--
-- For custom resolutions, refresh rates, positions or scaling add hl.monitor()
-- rules in local.lua (see local.example.lua). List your screens with: hyprctl monitors
hl.monitor({
    output   = "",
    mode     = "preferred",
    position = "auto",
    scale    = 1,
})
