# vscode

VS Code user settings, keybindings, and extension list.

## Files

| File              | Symlinked to                                |
| ----------------- | ------------------------------------------- |
| `settings.json`   | `~/.config/Code/User/settings.json`         |
| `keybindings.json`| `~/.config/Code/User/keybindings.json`      |
| `extensions.txt`  | Source of truth for extensions (not symlinked) |

`extensions.txt` is newline-separated. Lines starting with `#` are
ignored by the installer.

## How it is installed

`install.sh` does two things for this directory:

1. Symlinks `settings.json` and `keybindings.json` into
   `~/.config/Code/User/` via the shared symlink table in
   `symlinks.sh`.
2. If the `code` CLI is on PATH, runs
   `code --install-extension <id> --force` for every non-comment line
   in `extensions.txt`. Failures are warnings, not fatal.

If the `code` CLI is not on PATH, the extension step is skipped.

## Regenerating `extensions.txt`

After installing or removing extensions in VS Code, refresh the file:

```bash
code --list-extensions > vscode/extensions.txt
```

Review the diff and commit.

## Editing settings or keybindings

Because they are symlinks, editing them from inside VS Code edits the
files in this repository directly. Commit changes from here.
