#!/usr/bin/env bash
set -euo pipefail
cd -- "$(dirname -- "$0")"
name=expose.window-overview
plugins="${XDG_CONFIG_HOME:-$HOME/.config}/omarchy/plugins"
dest=$plugins/$name
if [[ ! -x build/$name/touchpad-contact ]]; then
    echo 'Run ./build.sh first.' >&2
    exit 1
fi
if [[ -e "$dest" || -L "$dest" ]]; then
    echo "Refusing to overwrite $dest" >&2
    exit 1
fi
mkdir -p -- "$plugins"
stage=$(mktemp -d "$plugins/.expose.XXXXXXXX")
trap 'rm -rf -- "$stage"' EXIT
cp -a -- "build/$name" "$stage/"
mv -nT -- "$stage/$name" "$dest"
[[ ! -e "$stage/$name" ]] || exit 1
echo "Installed $dest. Touchpad permissions and shell settings were left unchanged."
