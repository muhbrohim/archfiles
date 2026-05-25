# eza wrappers (drop-in replacements for ls).
if command -v eza >/dev/null 2>&1; then
    alias ls='eza -l --icons --sort=name'
    alias ll='eza -l -g --icons --sort=name'
    alias lh='eza'
    alias lj='eza -l'
    alias lk='eza -la'
    alias lt='eza -l --icons --sort=modified'
fi
