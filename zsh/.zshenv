# ~/.zshenv -- sourced for all zsh invocations (login, interactive, scripts)
# Keep this minimal. Heavy interactive setup belongs in .zshrc.

export EDITOR='nvim'
export VISUAL='nvim'
export PAGER='less'
export LESS='-R -i -M --use-color'

# XDG defaults (Arch usually sets these, but be explicit).
export XDG_CONFIG_HOME="${XDG_CONFIG_HOME:-$HOME/.config}"
export XDG_DATA_HOME="${XDG_DATA_HOME:-$HOME/.local/share}"
export XDG_CACHE_HOME="${XDG_CACHE_HOME:-$HOME/.cache}"
export XDG_STATE_HOME="${XDG_STATE_HOME:-$HOME/.local/state}"

# Per-user binaries.
typeset -U path PATH
path=("$HOME/.local/bin" "$HOME/bin" $path)
export PATH

# Repo root (where this dotfiles checkout lives). Used by .zshrc to find
# functions/, themes/, etc. Override in ~/.zshenv.local if your clone is
# somewhere other than ~/archfiles.
export ARCHFILES="${ARCHFILES:-$HOME/archfiles}"

# Per-machine overrides (not tracked in git).
[ -f "$HOME/.zshenv.local" ] && source "$HOME/.zshenv.local"
