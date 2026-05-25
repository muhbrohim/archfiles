# Internal helper used by the rest of the functions/ tree.
require_cmd() {
    local name="$1" caller="$2"
    if command -v "$name" >/dev/null 2>&1; then return 0; fi
    local prefix=""
    [ -n "$caller" ] && prefix="${caller}: "
    print -u2 -- "${prefix}'$name' not found on PATH."
    return 1
}
