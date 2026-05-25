# zsh

Zsh config: Oh My Zsh + Oh My Posh prompt, plus a set of helper
functions ported from the original PowerShell profile.

## Layout

| File                       | Purpose                                  |
| -------------------------- | ---------------------------------------- |
| `.zshenv`                  | Always-sourced env (PATH, EDITOR, XDG)   |
| `.zshrc`                   | Interactive setup, sources everything    |
| `aliases.zsh`              | Lightweight aliases (no `find`/`grep` aliases) |
| `functions/00-helpers.zsh` | `require_cmd` internal helper            |
| `functions/10-eza.zsh`     | `ls/ll/lh/lj/lk/lt` via eza              |
| `functions/20-fuzzy.zsh`   | `y`, `zf`, `cdf`, `rgf`, `vf`, `vff`     |
| `functions/30-git.zsh`     | `gs`, `gcp` (safe sync)                  |
| `functions/40-diff.zsh`    | `cdiff`, `cmp`, `bck` (uses nvim CodeDiff) |
| `functions/50-proc.zsh`    | `pslist`, `pskill`                       |
| `functions/60-zoxide.zsh`  | `za` bulk-add                            |
| `functions/70-rss.zsh`     | `yt`, `berita`, `news` (nom)             |

## Private overrides

`.zshrc` sources `~/.config/zsh/local.zsh` and `~/.zshrc.local` if they
exist. The repo's `.gitignore` matches `**/*.local` so anything you put
there stays local. This is where private quick-link functions, work
aliases, or machine-specific tweaks go.

## Symlinks

`install.sh` symlinks:

- `zsh/.zshenv` -> `~/.zshenv`
- `zsh/.zshrc`  -> `~/.zshrc`

The rest is sourced via `$ARCHFILES`, so no extra symlinks are needed.
