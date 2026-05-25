# Aliases. Function-style helpers live under functions/.
#
# Intentionally NOT defined here:
#   - alias find=fd     # would shadow GNU findutils' find; many scripts break
#   - alias grep=rg     # rg ignores .gitignore by default; semantics differ
# Use `fd` and `rg` by their real names.

alias v='nvim'
alias vim='nvim'

# Safer defaults
alias rm='rm -i'
alias cp='cp -i'
alias mv='mv -i'

# Pacman / paru shortcuts
alias pacs='sudo pacman -S'
alias pacss='pacman -Ss'
alias pacu='sudo pacman -Syu'
alias pacr='sudo pacman -Rns'
alias paco='pacman -Qttd'
alias paru-u='paru -Syu'
