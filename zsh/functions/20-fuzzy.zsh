# Yazi + fzf/fd/rg helpers.

# `y` -- launch yazi, cd to its final directory on exit.
y() {
    require_cmd yazi y || return
    local tmp
    tmp="$(mktemp -t yazi-cwd.XXXXXX)"
    yazi "$@" --cwd-file="$tmp"
    local cwd
    cwd="$(<"$tmp")"
    [ -n "$cwd" ] && [ "$cwd" != "$PWD" ] && cd -- "$cwd"
    rm -f -- "$tmp"
}

# `zf` -- jump to a zoxide entry via fzf.
zf() {
    require_cmd zoxide zf || return
    require_cmd fzf    zf || return
    local c
    c=$(zoxide query -ls | fzf --reverse --prompt 'jump to: ')
    [ -n "$c" ] && cd -- "${c##*([0-9.] )}"
}

# `cdf` -- pick a directory under cwd with fd+fzf and cd into it.
cdf() {
    require_cmd fd  cdf || return
    require_cmd fzf cdf || return
    local d
    d=$(fd --type d | fzf --prompt 'cd into: ')
    [ -n "$d" ] && cd -- "$d"
}

# `rgf` -- ripgrep + fzf, open hit in nvim at the matching line.
rgf() {
    require_cmd rg  rgf || return
    require_cmd fzf rgf || return
    require_cmd bat rgf || return
    local k="$1"
    if [ -z "$k" ]; then
        printf 'Search: '
        IFS= read -r k
    fi
    [ -z "$k" ] && { echo Cancelled.; return; }
    rg --no-heading --line-number --color=always -i -- "$k" . \
        | fzf --ansi --delimiter : --prompt "Search '$k': " \
            --preview 'bat --style=numbers --color=always --line-range {2}: {1}' \
            --bind "enter:execute(nvim {1} +{2})"
}

# `vf` / `vff` -- fd + fzf preview, open in nvim.
vf() {
    require_cmd fd  vf || return
    require_cmd fzf vf || return
    require_cmd bat vf || return
    local pattern="$1"
    if [ -z "$pattern" ]; then
        printf 'Search for file: '
        IFS= read -r pattern
    fi
    [ -z "$pattern" ] && { echo Cancelled.; return; }
    local file
    file=$(fd --type f -i -- "$pattern" . \
        | fzf --prompt 'Open file: ' --preview 'bat --style=numbers --color=always {}')
    [ -n "$file" ] && nvim "$file"
}

vff() {
    require_cmd fd  vff || return
    require_cmd fzf vff || return
    require_cmd bat vff || return
    local pattern="$1"
    if [ -z "$pattern" ]; then
        printf 'Search for file: '
        IFS= read -r pattern
    fi
    [ -z "$pattern" ] && { echo Cancelled.; return; }
    local file
    file=$(fd --type f -i -- "$pattern" . \
        | fzf --reverse --prompt 'Open file: ' \
            --preview 'bat --style=numbers --color=always --line-range :50 {}')
    [ -n "$file" ] && nvim "$file"
}
