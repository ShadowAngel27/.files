-- Hyprland main config. It only loads the other files, in this order.
-- Edit the individual files, not this one.

require("env")        -- environment variables (cursor, Wayland/Qt/GTK)

-- Optional machine-specific settings (monitors, GPUs, extra keybinds).
-- Create it with:  cp ~/.config/hypr/local.example.lua ~/.config/hypr/local.lua
-- It is loaded early so its monitor rules come before the default rule in monitors.lua.
local f = io.open(os.getenv("HOME") .. "/.config/hypr/local.lua", "r")
if f then
    f:close()
    require("local")
end

require("monitors")   -- default monitor rule
require("autostart")  -- programs started with the session
require("input")      -- keyboard, mouse, touchpad
require("looks")      -- gaps, borders, blur, animations
require("keybinds")   -- keyboard shortcuts
require("rules")      -- window rules and permissions
