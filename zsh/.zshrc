# ~/.zshrc -- interactive shell setup
# ===========================================================================
# This file is symlinked from $ARCHFILES/zsh/.zshrc by install.sh.
# Edit the source in the repo, not the symlink target.
# ===========================================================================

# --- Oh My Zsh ------------------------------------------------------------
export ZSH="${ZSH:-$HOME/.oh-my-zsh}"
ZSH_THEME=""   # we use Oh My Posh, not an OMZ theme
ZSH_DISABLE_COMPFIX=true

plugins=(
    git
    sudo
    extract
    fzf
    zoxide
    zsh-autosuggestions
    zsh-syntax-highlighting
    fzf-tab
)

if [ -d "$ZSH" ] && [ -f "$ZSH/oh-my-zsh.sh" ]; then
    source "$ZSH/oh-my-zsh.sh"
fi

# --- Completion tuning ----------------------------------------------------
setopt AUTO_CD
setopt HIST_IGNORE_DUPS HIST_IGNORE_SPACE SHARE_HISTORY
HISTSIZE=50000
SAVEHIST=50000
HISTFILE="$HOME/.zsh_history"

# --- Oh My Posh -----------------------------------------------------------
if command -v oh-my-posh >/dev/null 2>&1; then
    _omp_theme="$ARCHFILES/themes/pure.omp.json"
    if [ -f "$_omp_theme" ]; then
        eval "$(oh-my-posh init zsh --config "$_omp_theme")"
    else
        eval "$(oh-my-posh init zsh)"
    fi
    unset _omp_theme
fi

# --- Tooling integrations -------------------------------------------------
command -v zoxide >/dev/null 2>&1 && eval "$(zoxide init zsh)"
command -v fzf    >/dev/null 2>&1 && {
    [ -f /usr/share/fzf/key-bindings.zsh ] && source /usr/share/fzf/key-bindings.zsh
    [ -f /usr/share/fzf/completion.zsh    ] && source /usr/share/fzf/completion.zsh
}

# --- Aliases & function files --------------------------------------------
[ -f "$ARCHFILES/zsh/aliases.zsh" ] && source "$ARCHFILES/zsh/aliases.zsh"

if [ -d "$ARCHFILES/zsh/functions" ]; then
    for _f in "$ARCHFILES/zsh/functions"/*.zsh(N); do
        source "$_f"
    done
    unset _f
fi

# --- Per-machine private overrides (not tracked) -------------------------
# Drop private functions / aliases / quick-links here. The path is in
# .gitignore via the **/*.local pattern; nothing committed.
[ -f "$HOME/.config/zsh/local.zsh" ] && source "$HOME/.config/zsh/local.zsh"
[ -f "$HOME/.zshrc.local"          ] && source "$HOME/.zshrc.local"
