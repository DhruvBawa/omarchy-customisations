#!/usr/bin/env bash
set -euo pipefail
cd -- "$(dirname -- "$0")"
lib=$HOME/.local/lib/herdr-notify
units=${XDG_CONFIG_HOME:-$HOME/.config}/systemd/user
for file in "$lib/herdr_notify.py" "$units/herdr-notify.service"; do
    if [[ -e "$file" || -L "$file" ]]; then
        echo "Refusing to overwrite $file" >&2
        exit 1
    fi
done

mkdir -p -- "$lib" "$units"
helper=$(mktemp "$lib/.helper.XXXXXXXX")
trap 'rm -f -- "$helper"' EXIT
unit=$(mktemp "$units/.unit.XXXXXXXX")
trap 'rm -f -- "$helper" "$unit"' EXIT
install -m644 herdr_notify.py "$helper"
install -m644 herdr-notify.service "$unit"
ln -T -- "$helper" "$lib/herdr_notify.py"
ln -T -- "$unit" "$units/herdr-notify.service"
echo 'Installed the helper and user unit. Start the service separately.'
