#!/usr/bin/env bash
# ============================================================================
# install.sh -- bootstrap archfiles on Arch Linux.
#
# Idempotent. Safe to re-run. Each step prints its own status; one failure
# does not abort the others.
# ============================================================================
set -uo pipefail

DOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=./symlinks.sh
source "$DOT_DIR/symlinks.sh"

# -- pretty output -----------------------------------------------------------
say()  { printf '\033[1;36m>>>\033[0m %s\n' "$*"; }
ok()   { printf '\033[1;32m    %s\033[0m\n' "$*"; }
warn() { printf '\033[1;33m!!! %s\033[0m\n' "$*" >&2; }
err()  { printf '\033[1;31mERR %s\033[0m\n' "$*" >&2; }

# -- 0. sanity ---------------------------------------------------------------
say "Sanity checks"
[ -f /etc/arch-release ] || { err "Not Arch Linux."; exit 1; }
[ "$EUID" -ne 0 ]        || { err "Run as a normal user (sudo will prompt)."; exit 1; }
command -v sudo >/dev/null || { err "sudo not installed."; exit 1; }
ok "Arch + non-root + sudo OK"

# -- 1. system update --------------------------------------------------------
say "pacman -Syu"
sudo pacman -Syu --noconfirm || warn "pacman -Syu had non-zero exit"

# -- 2. base-devel + git -----------------------------------------------------
say "Ensuring base-devel and git"
sudo pacman -S --needed --noconfirm base-devel git || warn "base-devel install failed"

# -- 3. paru -----------------------------------------------------------------
if ! command -v paru >/dev/null 2>&1; then
    say "Installing paru (AUR helper)"
    tmp=$(mktemp -d)
    git clone https://aur.archlinux.org/paru.git "$tmp/paru" \
        && (cd "$tmp/paru" && makepkg -si --noconfirm) \
        && rm -rf "$tmp" \
        || warn "paru install failed"
else
    ok "paru already installed"
fi

# -- 4. pacman packages ------------------------------------------------------
say "Installing pacman packages from pacman.txt"
mapfile -t _pacs < <(grep -Ev '^\s*(#|$)' "$DOT_DIR/pacman.txt")
if [ ${#_pacs[@]} -gt 0 ]; then
    sudo pacman -S --needed --noconfirm "${_pacs[@]}" || warn "some pacman packages failed"
fi

# -- 5. AUR packages ---------------------------------------------------------
if command -v paru >/dev/null 2>&1 && [ -s "$DOT_DIR/aur.txt" ]; then
    say "Installing AUR packages from aur.txt"
    mapfile -t _aurs < <(grep -Ev '^\s*(#|$)' "$DOT_DIR/aur.txt")
    if [ ${#_aurs[@]} -gt 0 ]; then
        paru -S --needed --noconfirm "${_aurs[@]}" || warn "some AUR packages failed"
    fi
fi

# -- 6. Oh My Zsh ------------------------------------------------------------
ZSH_DIR="${ZSH:-$HOME/.oh-my-zsh}"
if [ ! -d "$ZSH_DIR" ]; then
    say "Installing Oh My Zsh (non-interactive)"
    RUNZSH=no CHSH=no KEEP_ZSHRC=yes \
        sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)" \
        || warn "Oh My Zsh install failed"
else
    ok "Oh My Zsh already present"
fi

# -- 7. OMZ custom plugins ---------------------------------------------------
ZSH_CUSTOM="${ZSH_CUSTOM:-$ZSH_DIR/custom}"
declare -A _plugins=(
    ["zsh-autosuggestions"]="https://github.com/zsh-users/zsh-autosuggestions"
    ["zsh-syntax-highlighting"]="https://github.com/zsh-users/zsh-syntax-highlighting"
    ["fzf-tab"]="https://github.com/Aloxaf/fzf-tab"
)
for name in "${!_plugins[@]}"; do
    dest="$ZSH_CUSTOM/plugins/$name"
    if [ -d "$dest" ]; then
        ok "$name already installed"
    else
        say "Cloning $name"
        git clone --depth=1 "${_plugins[$name]}" "$dest" || warn "$name clone failed"
    fi
done

# -- 8. Default shell --------------------------------------------------------
if [ "${SHELL:-}" != "$(command -v zsh)" ]; then
    printf "Change default shell to zsh for %s? [y/N] " "$USER"
    read -r _ans
    if [ "$_ans" = "y" ] || [ "$_ans" = "Y" ]; then
        chsh -s "$(command -v zsh)" || warn "chsh failed (try manually)"
    fi
fi

# -- 9. services -------------------------------------------------------------
say "Enabling system services"
sudo systemctl enable --now NetworkManager 2>/dev/null || warn "NetworkManager enable failed"
sudo systemctl enable --now bluetooth      2>/dev/null || warn "bluetooth enable failed"

say "Enabling user services (pipewire stack)"
systemctl --user enable --now pipewire pipewire-pulse wireplumber 2>/dev/null \
    || warn "pipewire user services failed"

# greetd + plymouth need confirmation -- never auto-enable
printf "Enable greetd as the login manager? [y/N] "
read -r _ans
if [ "$_ans" = "y" ] || [ "$_ans" = "Y" ]; then
    if [ -f "$DOT_DIR/greetd/config.toml.sample" ]; then
        sudo install -Dm644 "$DOT_DIR/greetd/config.toml.sample" /etc/greetd/config.toml
        sudo systemctl enable greetd || warn "greetd enable failed"
        ok "greetd enabled (active on next reboot)"
    fi
fi

# -- 10. symlinks ------------------------------------------------------------
say "Creating symlinks"
while IFS='|' read -r src tgt label; do
    [ -z "${src:-}" ] && continue
    case "$src" in '#'*) continue;; esac
    if [ ! -e "$src" ]; then
        warn "skip $label: source missing ($src)"
        continue
    fi
    mkdir -p "$(dirname "$tgt")"
    if [ -L "$tgt" ] || [ -e "$tgt" ]; then
        rm -rf "$tgt"
    fi
    ln -snf "$src" "$tgt" && ok "linked $label -> $tgt" || warn "link failed for $label"
done < <(_archfiles_symlinks "$DOT_DIR" | grep -Ev '^\s*(#|$)')

# -- 11. VS Code extensions --------------------------------------------------
EXT_FILE="$DOT_DIR/vscode/extensions.txt"
if command -v code >/dev/null 2>&1 && [ -f "$EXT_FILE" ]; then
    say "Installing VS Code extensions"
    while IFS= read -r ext; do
        [ -z "$ext" ] && continue
        case "$ext" in '#'*) continue;; esac
        code --install-extension "$ext" --force >/dev/null 2>&1 \
            && ok "$ext" \
            || warn "ext failed: $ext"
    done < "$EXT_FILE"
else
    ok "skip VS Code extensions (code not on PATH or extensions.txt missing)"
fi

# -- 12. smoke tests ---------------------------------------------------------
say "Smoke tests"
for tool in zsh nvim wezterm fzf rg fd bat eza zoxide yazi hyprctl waybar oh-my-posh; do
    if command -v "$tool" >/dev/null 2>&1; then
        ok "$tool OK"
    else
        warn "$tool MISSING"
    fi
done

# -- 13. pkglist snapshot ----------------------------------------------------
say "Snapshotting installed packages to pkglist.txt"
pacman -Qqe > "$DOT_DIR/pkglist.txt" && ok "wrote $DOT_DIR/pkglist.txt"

# -- 14. post-install notes --------------------------------------------------
cat <<'EOF'

>>> archfiles bootstrap complete.

Next steps:

  1. Edit ~/.gitconfig and set your name/email:
       git config --global user.email "you@example.com"
       git config --global user.name  "Your Name"

  2. Edit hypr/hyprland.conf and replace MONITOR_PRIMARY / MONITOR_SECONDARY
     with the real connector names from: hyprctl monitors

  3. Optional: enable the WezTerm mux server as a user service:
       systemctl --user enable --now $ARCHFILES/systemd/wezterm-mux-server.service

  4. Optional: Plymouth splash -- see plymouth/README.md.

  5. Reboot, log in via greetd, choose the "Hyprland (uwsm)" session.

EOF
