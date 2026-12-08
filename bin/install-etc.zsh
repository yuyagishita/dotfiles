#!/usr/bin/env zsh

# Install the system files under etc/ into /etc (Arch Linux only).
# They are copied as root-owned files, not symlinked: a symlink into this
# user-writable repository would let the user account rewrite PAM settings.
# Run it yourself; it asks for sudo and shows each diff first.

set -e

SCRIPT_NAME="${0:t}"
DOTFILES_DIR="${0:A:h:h}"
SRC_DIR="$DOTFILES_DIR/etc"

usage() {
    echo "Usage: $SCRIPT_NAME <command>"
    echo "  status   Show which files differ from /etc"
    echo "  install  Copy the differing files into /etc (asks before each one)"
}

if [[ "$(uname -s)" == "Darwin" ]]; then
    echo "Error: $SCRIPT_NAME is for Arch Linux." >&2
    exit 1
fi

files=("${(@f)$(cd "$SRC_DIR" && find . -type f | sed 's|^\./||' | sort)}")

case "$1" in
    status)
        for f in $files; do
            if cmp -s "$SRC_DIR/$f" "/etc/$f"; then
                echo "same     /etc/$f"
            else
                echo "differs  /etc/$f"
            fi
        done
        ;;
    install)
        dconf_changed=0
        for f in $files; do
            cmp -s "$SRC_DIR/$f" "/etc/$f" && continue
            echo "\n== /etc/$f"
            diff -u "/etc/$f" "$SRC_DIR/$f" || true
            read -q "?Install /etc/$f? [y/N] " || { echo; continue }
            echo
            [[ -f "/etc/$f" ]] && sudo cp -p "/etc/$f" "/etc/$f.bak-$(date +%Y%m%d%H%M%S)"
            sudo install -D -m 644 -o root -g root "$SRC_DIR/$f" "/etc/$f"
            [[ "$f" == dconf/* ]] && dconf_changed=1
        done
        if (( dconf_changed )); then
            sudo dconf update
        fi
        ;;
    *)
        usage
        exit 1
        ;;
esac
