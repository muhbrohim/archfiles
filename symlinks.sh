#!/usr/bin/env bash
# ============================================================================
# symlinks.sh -- shared symlink table sourced by install.sh and uninstall.sh.
#
# Each entry is "SOURCE_RELATIVE_TO_REPO|TARGET_ABSOLUTE_PATH|LABEL".
# Lines starting with # and blank lines are ignored.
# ============================================================================

_archfiles_symlinks() {
    local D="$1"   # repo root
    cat <<EOF
# Shell
$D/zsh/.zshenv|$HOME/.zshenv|zsh env
$D/zsh/.zshrc|$HOME/.zshrc|zsh rc

# Editors
$D/nvim|$HOME/.config/nvim|Neovim
$D/wezterm|$HOME/.config/wezterm|WezTerm
$D/ideavim/.ideavimrc|$HOME/.ideavimrc|IdeaVim
$D/vscode/settings.json|$HOME/.config/Code/User/settings.json|VS Code settings
$D/vscode/keybindings.json|$HOME/.config/Code/User/keybindings.json|VS Code keybindings

# Git
$D/git/.gitconfig|$HOME/.gitconfig|Git

# Hyprland stack
$D/hypr/hyprland.conf|$HOME/.config/hypr/hyprland.conf|Hyprland
$D/hypr/hyprlock.conf|$HOME/.config/hypr/hyprlock.conf|Hyprlock
$D/hypr/hypridle.conf|$HOME/.config/hypr/hypridle.conf|Hypridle
$D/waybar|$HOME/.config/waybar|Waybar
$D/walker|$HOME/.config/walker|Walker
$D/mako/config|$HOME/.config/mako/config|Mako
EOF
}
