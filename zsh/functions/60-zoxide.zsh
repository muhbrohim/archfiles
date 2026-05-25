# `za` -- bulk-add directories to zoxide's database.
#   za            # add immediate subdirs of cwd
#   za /some/path # add immediate subdirs of /some/path
#   za -r [path]  # recursive
za() {
    require_cmd zoxide za || return
    local recurse=0 root="."
    while [ $# -gt 0 ]; do
        case "$1" in
            -r|--recurse) recurse=1; shift ;;
            *)            root="$1";  shift ;;
        esac
    done
    local count=0 d
    if [ "$recurse" -eq 1 ]; then
        while IFS= read -r d; do
            zoxide add "$d" && count=$((count+1))
        done < <(find "$root" -type d 2>/dev/null)
    else
        for d in "$root"/*(N/); do
            zoxide add "$d" && count=$((count+1))
        done
    fi
    echo "za: processed $count director$([ $count -eq 1 ] && echo y || echo ies)."
}
