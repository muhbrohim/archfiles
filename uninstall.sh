#!/usr/bin/env bash
# ============================================================================
# uninstall.sh -- remove the symlinks created by install.sh.
#
# Dry run by default. Pass --apply to actually remove. Pass --apps to also
# uninstall pacman + AUR packages from pacman.txt and aur.txt. Never touches
# the repo, ~/.oh-my-zsh, fonts, or services.
# ============================================================================
set -uo pipefail

DOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=./symlinks.sh
source "$DOT_DIR/symlinks.sh"

APPLY=0
APPS=0
for arg in "$@"; do
    case "$arg" in
        --apply) APPLY=1 ;;
        --apps)  APPS=1 ;;
        -h|--help)
            cat <<EOF
usage: $(basename "$0") [--apply] [--apps]
  --apply  actually remove (default is dry run)
  --apps   also remove pacman + AUR packages
EOF
            exit 0 ;;
        *) echo "unknown arg: $arg" >&2; exit 1 ;;
    esac
done

[ "$APPLY" -eq 0 ] && echo ">>> Dry run. Re-run with --apply to actually remove."

removed=0
skipped=0
while IFS='|' read -r src tgt label; do
    [ -z "${src:-}" ] && continue
    case "$src" in '#'*) continue;; esac
    if [ ! -e "$tgt" ] && [ ! -L "$tgt" ]; then
        printf '    [absent]      %s: %s\n' "$label" "$tgt"
        continue
    fi
    if [ ! -L "$tgt" ]; then
        printf '\033[1;33m    [not-symlink] %s: %s (skipping; not a symlink)\033[0m\n' "$label" "$tgt"
        skipped=$((skipped+1))
        continue
    fi
    if [ "$APPLY" -eq 1 ]; then
        rm -f -- "$tgt" && printf '\033[1;32m    [removed]     %s: %s\033[0m\n' "$label" "$tgt"
    else
        printf '\033[1;36m    [would-remove] %s: %s\033[0m\n' "$label" "$tgt"
    fi
    removed=$((removed+1))
done < <(_archfiles_symlinks "$DOT_DIR" | grep -Ev '^\s*(#|$)')

echo
if [ "$APPLY" -eq 1 ]; then
    printf '\033[1;32m>>> Removed %d symlink(s), skipped %d non-symlink target(s).\033[0m\n' \
        "$removed" "$skipped"
else
    printf '\033[1;33m>>> Would remove %d symlink(s), would skip %d non-symlink target(s).\033[0m\n' \
        "$removed" "$skipped"
fi

if [ "$APPS" -eq 1 ]; then
    echo
    echo ">>> Removing packages"
    mapfile -t _pacs < <(grep -Ev '^\s*(#|$)' "$DOT_DIR/pacman.txt")
    mapfile -t _aurs < <(grep -Ev '^\s*(#|$)' "$DOT_DIR/aur.txt")
    if [ "$APPLY" -eq 1 ]; then
        [ ${#_pacs[@]} -gt 0 ] && sudo pacman -Rns --noconfirm "${_pacs[@]}" || true
        [ ${#_aurs[@]} -gt 0 ] && command -v paru >/dev/null \
            && paru -Rns --noconfirm "${_aurs[@]}" || true
    else
        printf '    [would-remove pacman] %s\n' "${_pacs[@]}"
        printf '    [would-remove aur]    %s\n' "${_aurs[@]}"
    fi
fi

echo
echo ">>> Done."
