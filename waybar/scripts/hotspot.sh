#!/usr/bin/env bash
# Waybar module: Wi-Fi hotspot through NetworkManager (no sudo needed).
#
# usage: hotspot.sh          print the status for Waybar (never changes anything)
#        hotspot.sh toggle   turn the hotspot on or off
#
# The name and password are read from ~/.config/waybar/hotspot.conf (not in git):
#     SSID=MyHotspot
#     PASSWORD=at-least-8-characters
# If the file does not exist, it is created with a random password, which is shown
# in a notification when the hotspot is switched on.
#
# The hotspot is never started automatically: it is created when you click and
# removed again when you switch it off. With a single Wi-Fi card the computer
# itself is disconnected from Wi-Fi while the hotspot is on, so the internet
# you share should come from a cable (Ethernet) or a mobile modem.

CON="Hyprland-Hotspot"
CONF="$HOME/.config/waybar/hotspot.conf"

wifi_if=$(nmcli -t -f DEVICE,TYPE device 2>/dev/null | awk -F: '$2 == "wifi" {print $1; exit}')
if [[ -z "$wifi_if" ]]; then
    printf '{"text":""}\n'   # no Wi-Fi card: hide the module
    exit 0
fi

is_active() {
    nmcli -t -f NAME connection show --active 2>/dev/null | grep -qxF "$CON"
}

load_config() {
    SSID="Hyprland-Hotspot"
    PASSWORD=""
    # shellcheck disable=SC1090
    [[ -f "$CONF" ]] && source "$CONF"
    if [[ ${#PASSWORD} -lt 8 ]]; then
        PASSWORD=$(tr -dc 'A-Za-z0-9' < /dev/urandom | head -c 12)
        (umask 077; printf 'SSID=%s\nPASSWORD=%s\n' "$SSID" "$PASSWORD" > "$CONF")
    fi
}

if [[ "$1" == "toggle" ]]; then
    if is_active; then
        nmcli connection down "$CON" >/dev/null 2>&1
        nmcli connection delete "$CON" >/dev/null 2>&1
        notify-send -t 2000 Hotspot "Hotspot off"
    else
        load_config
        nmcli connection delete "$CON" >/dev/null 2>&1
        if nmcli device wifi hotspot ifname "$wifi_if" con-name "$CON" ssid "$SSID" password "$PASSWORD" >/dev/null 2>&1; then
            # Never reconnect by itself after a reboot or a Wi-Fi restart
            nmcli connection modify "$CON" connection.autoconnect no >/dev/null 2>&1
            notify-send -t 6000 Hotspot "On: $SSID"$'\n'"Password: $PASSWORD"
        else
            notify-send -u critical Hotspot "Could not start the hotspot"
        fi
    fi
    exit 0
fi

if is_active; then
    printf '{"text":"HOTSPOT [ON]","alt":"active","tooltip":"Hotspot active. Click to turn off"}\n'
else
    printf '{"text":"HOTSPOT [OFF]","alt":"inactive","tooltip":"Hotspot off. Click to turn on"}\n'
fi
