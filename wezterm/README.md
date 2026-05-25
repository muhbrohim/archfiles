# wezterm

WezTerm terminal config.

Symlinked to `~/.config/wezterm/`.

## Mux server

`config.unix_domains` creates a `unix` mux domain. The GUI starts with
`connect unix`, so closing the window keeps panes/workspaces alive in
the background. Re-launch `wezterm` to reattach.

To fully kill the mux server:

```bash
pkill -f wezterm-mux-server
```

An optional systemd user unit is provided in `systemd/wezterm-mux-server.service`.

## Leader: `Alt+a`

All workspace bindings live under the leader. Hyprland does not bind
`alt+a` so it passes through to WezTerm.

| Key            | Action                                               |
| -------------- | ---------------------------------------------------- |
| `leader s`     | Fuzzy switcher (current first, then MRU)             |
| `leader c`     | New tab                                              |
| `leader n`     | New workspace (prompt name)                          |
| `leader r`     | Rename current workspace                             |
| `leader l`     | Toast: list workspaces                               |
| `leader D`     | Delete current workspace (confirm)                   |
| `leader X`     | Prune picker (delete other workspaces, Esc to exit)  |
| `leader Q`     | Close GUI window (mux keeps running)                 |
| `leader Tab`   | Next workspace                                       |
| `leader S-Tab` | Previous workspace                                   |
| `leader a`     | Send a literal `Ctrl+a`                              |
