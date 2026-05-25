# Git workflow helpers.

# `gs` -- short status.
gs() { git status -s "$@"; }

# `gcp` -- safe one-command sync:
#   stage tracked changes -> commit -> pull --rebase --autostash -> push
#
# Usage:
#   gcp                  # auto-message, tracked only
#   gcp "msg"            # custom message, tracked only
#   gcp -a               # also stage untracked (git add -A)
#   gcp -n               # dry run
#
# Refuses to commit if any path matches a risky pattern or exceeds 5 MB.
gcp() {
    local message="" all=0 dry=0
    while [ $# -gt 0 ]; do
        case "$1" in
            -a|--all)     all=1; shift ;;
            -n|--dry-run) dry=1; shift ;;
            -h|--help)
                cat <<'EOF'
gcp [-a] [-n] [message]
  -a, --all      stage untracked too (git add -A)
  -n, --dry-run  show the plan, change nothing
EOF
                return 0 ;;
            *) message="$1"; shift ;;
        esac
    done

    if ! git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
        print -u2 -- "gcp: not a git repository."
        return 1
    fi

    local branch
    branch=$(git rev-parse --abbrev-ref HEAD)

    local risky=(
        '\.env$' '\.env\..+$'
        '\.key$' '\.pem$' '\.pfx$' '\.p12$' '\.crt$'
        '(^|/)id_rsa(\..+)?$'
        '(^|/)secrets\..+$'
        '\.log$'
    )
    local max_bytes=$((5 * 1024 * 1024))

    local -a changed
    local line path_part
    while IFS= read -r line; do
        path_part="${line:3}"
        case "$path_part" in
            *' -> '*) path_part="${path_part##* -> }" ;;
        esac
        path_part="${path_part%\"}"; path_part="${path_part#\"}"
        changed+=("$path_part")
    done < <(git status --porcelain=v1)

    local blocked=0 p rx size
    for p in "${changed[@]}"; do
        for rx in "${risky[@]}"; do
            if [[ "$p" =~ $rx ]]; then
                print -u2 -- "  blocked: $p (matches $rx)"
                blocked=1
                break
            fi
        done
        if [ -f "$p" ]; then
            size=$(stat -c%s -- "$p" 2>/dev/null || stat -f%z -- "$p" 2>/dev/null)
            if [ -n "$size" ] && [ "$size" -gt "$max_bytes" ]; then
                print -u2 -- "  blocked: $p (size $size B > 5 MB)"
                blocked=1
            fi
        fi
    done
    if [ "$blocked" -eq 1 ]; then
        print -u2 -- "gcp: blocked by safety scan. Fix or use git directly."
        return 1
    fi

    local has_upstream=1
    git rev-parse --abbrev-ref --symbolic-full-name '@{u}' >/dev/null 2>&1 || has_upstream=0

    local auto_msg
    if [ ${#changed[@]} -eq 0 ]; then
        auto_msg="sync: changes [$branch] $(date +%Y-%m-%d_%H-%M)"
    else
        local -A tops
        for p in "${changed[@]}"; do tops[${p%%/*}]=1; done
        auto_msg="sync: ${(kj:, :)tops} [$branch] $(date +%Y-%m-%d_%H-%M)"
    fi
    local msg="${message:-$auto_msg}"

    if [ "$dry" -eq 1 ]; then
        echo "gcp dry-run on [$branch]"
        echo "  stage : $([ $all -eq 1 ] && echo 'git add -A' || echo 'git add -u')"
        echo "  msg   : $msg"
        echo "  files :"
        printf '    %s\n' "${changed[@]:-(none)}"
        return 0
    fi

    if [ "$all" -eq 1 ]; then git add -A; else git add -u; fi || return $?

    if [ -n "$(git diff --cached --name-only)" ]; then
        git commit -m "$msg" || return $?
    else
        echo "gcp: nothing to commit."
    fi

    if [ "$has_upstream" -eq 1 ]; then
        if ! git pull --rebase --autostash; then
            cat <<'EOF'
gcp: rebase stopped. Resolve conflicts, then run:
  git rebase --continue   # or: git rebase --abort
  git push
EOF
            return 1
        fi
    fi

    git push || return $?
    echo "gcp: pushed on [$branch]"
    git --no-pager log -1 --pretty=format:'  %h  %s' HEAD
    echo
}
