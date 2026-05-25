# Diff & backup helpers (nvim's CodeDiff command, plus .orig / .vN backups).

_invoke_codediff() {
    local fa="$1" fb="$2" focus_left="${3:-}"
    local kind=file
    [ -d "$fa" ] && [ -d "$fb" ] && kind=dir
    if [ "$focus_left" = "left" ]; then
        nvim +"CodeDiff $kind $fa $fb" +"wincmd h"
    else
        nvim +"CodeDiff $kind $fa $fb"
    fi
}

# `cdiff <file> [other]` -- diff against .orig backup, or against a 2nd file.
cdiff() {
    local fa="$1" fb="$2"
    [ -z "$fa" ] && { echo "usage: cdiff <file> [other]"; return 1; }
    if [ -z "$fb" ]; then
        local dir="${fa:h}" name="${fa:t:r}" ext="${fa:e}"
        [ -z "$dir" ] && dir="."
        [ -n "$ext" ] && ext=".$ext"
        local orig="$dir/${name}.orig${ext}"
        [ ! -e "$orig" ] && { print -u2 -- "No backup: $orig"; return 1; }
        fb="$fa"; fa="$orig"
    fi
    _invoke_codediff "$fa" "$fb"
}

# `cmp <file> [other]` -- diff against newest .vN backup, focus left pane.
cmp() {
    local fa="$1" fb="$2"
    [ -z "$fa" ] && { echo "usage: cmp <file> [other]"; return 1; }
    if [ -z "$fb" ]; then
        local dir="${fa:h}" name="${fa:t:r}" ext="${fa:e}"
        [ -z "$dir" ] && dir="."
        [ -n "$ext" ] && ext=".$ext"
        local newest=""
        local -a candidates
        candidates=("$dir"/"${name}".v*"${ext}"(N))
        [ ${#candidates[@]} -eq 0 ] && { print -u2 -- "No backup for: $fa"; return 1; }
        local f n best=0
        for f in "${candidates[@]}"; do
            n="${${f:t:r}#${name}.v}"
            [[ "$n" =~ '^[0-9]+$' ]] || continue
            if [ "$n" -gt "$best" ]; then best="$n"; newest="$f"; fi
        done
        [ -z "$newest" ] && newest="${candidates[-1]}"
        fb="$newest"
    fi
    _invoke_codediff "$fa" "$fb" left
}

# `bck <file> [-k N]` -- create file.vN copy; -k keeps only N newest.
bck() {
    local file="" keep=0
    while [ $# -gt 0 ]; do
        case "$1" in
            -k) keep="$2"; shift 2 ;;
            *)  file="$1"; shift ;;
        esac
    done
    [ -z "$file" ] || [ ! -e "$file" ] && { print -u2 -- "File not found: $file"; return 1; }
    local dir="${file:h}" name="${file:t:r}" ext="${file:e}"
    [ -z "$dir" ] && dir="."
    [ -n "$ext" ] && ext=".$ext"
    local n=1 new
    while :; do
        new="$dir/${name}.v${n}${ext}"
        [ ! -e "$new" ] && break
        n=$((n+1))
    done
    cp -- "$file" "$new"
    echo "Backed up: $new"
    if [ "$keep" -gt 0 ]; then
        local -a all
        all=("$dir"/"${name}".v*"${ext}"(Nom))
        if [ ${#all[@]} -gt "$keep" ]; then
            local to_delete=("${all[@]:$keep}")
            local victim
            for victim in "${to_delete[@]}"; do
                rm -- "$victim" && echo "Pruned: ${victim:t}"
            done
        fi
    fi
}
