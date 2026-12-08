# Taking the README screenshots

The images live in `assets/screenshots/`. Use the same file names and replace the placeholders.
PNG, no need to be exactly the size of the placeholder (it only shows the shape).

| File | What to capture | Shape |
|---|---|---|
| `desktop.png` | One monitor: a terminal with `fastfetch`, Thunar and Firefox open on a nice wallpaper | wide, about 16:9 |
| `waybar-left.png` | Only the **left half** of the bar (workspaces, CPU, GPUs, memory) | very wide and thin, 1000-1300 px wide |
| `waybar-right.png` | Only the **right half** of the bar. Take it on battery to show `[ECO]` | very wide and thin |
| `launcher-amd.png` | The `Super + Space` launcher with a few letters typed | small window |
| `launcher-nvidia.png` | The `Super + Alt + Space` launcher | small window |
| `clipboard.png` | Clipboard history (`Super + Shift + V`) with a few entries | small window |
| `power-menu.png` | Power menu (`Super + M`) | small window |
| `lockscreen.png` | The lock screen (`Super + L`). A phone photo is fine | wide, about 16:9 |

## How

- **Desktop and bar:** press `Super + Alt + S`, select the area (for the bar: just the bar), press `Ctrl+S` in the editor to save.
- **Menus that close when you press another key** (launcher, clipboard, power menu): select the area first, then open the
  menu during the delay. In fish:

  ```fish
  set g (slurp); and sleep 4; and grim -g "$g" ~/Pictures/Screenshots/launcher-amd.png
  ```

  After you select the area you have 4 seconds to open the menu.
- Crop away everything private (window titles, names, notifications) before you publish.
