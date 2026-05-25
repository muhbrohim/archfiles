# Process helpers (Linux equivalents of winproc-list/winproc-kill).

# `pslist [pattern]` -- list processes whose command line matches pattern.
pslist() {
    local pat="${1:-}"
    if [ -z "$pat" ]; then
        ps -eo pid,user,pcpu,pmem,comm,args --sort=-pcpu | head -n 30
    else
        ps -eo pid,user,pcpu,pmem,comm,args | grep -i -- "$pat" | grep -v grep
    fi
}

# `pskill <pattern>` -- interactive: list matches, confirm, then kill.
pskill() {
    local pat="${1:-}"
    [ -z "$pat" ] && { echo "usage: pskill <pattern>"; return 1; }
    local matches
    matches=$(ps -eo pid,comm,args | grep -i -- "$pat" | grep -v grep)
    [ -z "$matches" ] && { echo "pskill: no matches for '$pat'."; return 0; }
    echo "$matches"
    printf "kill the above? [y/N] "
    local ans; read -r ans
    [ "$ans" = "y" ] || [ "$ans" = "Y" ] || { echo "Cancelled."; return 0; }
    echo "$matches" | awk '{print $1}' | xargs -r kill -9
    echo "pskill: done."
}
