# hypr

Hyprland + Hyprlock + Hypridle configs.

## Files

| File           | Symlinked to                       |
| -------------- | ---------------------------------- |
| `hyprland.conf` | `~/.config/hypr/hyprland.conf`     |
| `hyprlock.conf` | `~/.config/hypr/hyprlock.conf`     |
| `hypridle.conf` | `~/.config/hypr/hypridle.conf`     |

## Before first login

Open `hyprland.conf`, search for `TODO MONITOR`, and replace
`MONITOR_PRIMARY` / `MONITOR_SECONDARY` with your real connector
names (run `hyprctl monitors` from any running Wayland session, or
inspect `/sys/class/drm/`).

## Keybinding summary

`$mod` is `ALT` (GlazeWM parity).

| Combo                 | Action                              |
| --------------------- | ----------------------------------- |
| `$mod 1..9 / 0`       | Focus numeric workspace             |
| `$mod Q/W/E/T/Y/U/I/O/P` | Focus letter workspace           |
| `$mod J/K/L/;`        | Focus left-third-row workspace      |
| `$mod -/=/[/]/\`      | Focus DB/WSL/Mail/Chat/VPN          |
| `$mod SHIFT <key>`    | Move active window to that workspace |
| `$mod R`              | Enter resize submap (hjkl, Esc exits) |
| `$mod F`              | Fullscreen                          |
| `$mod V`              | Toggle split direction              |
| `$mod SPACE`          | Cycle focus                         |
| `$mod SHIFT SPACE`    | Toggle floating                     |
| `$mod SHIFT Q`        | Kill active window                  |
| `$mod SHIFT E`        | Exit Hyprland                       |
| `$mod SHIFT C`        | Reload Hyprland config              |
| `$mod SHIFT A/S/D/F`  | Move workspace to L/D/U/R monitor   |
| `SUPER RETURN`        | Launch WezTerm                      |
| `SUPER SPACE`         | Launch Walker                       |
| `SUPER L`             | Lock (hyprlock)                     |
| `Print` / `SHIFT Print` / `CTRL Print` | hyprshot region / window / output |

`alt+a` is intentionally left unbound -- WezTerm uses it as leader.
