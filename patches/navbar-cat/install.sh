#!/usr/bin/env bash
set -euo pipefail
cd -- "$(dirname -- "$0")"
id=io.github.tallsam.navbar-cat
[[ -f build/$id/manifest.json ]] || { echo 'Run ./build.sh first.' >&2; exit 1; }
plugins="${XDG_CONFIG_HOME:-$HOME/.config}/omarchy/plugins"
dest="$plugins/$id"
if [[ -e "$dest" || -L "$dest" ]]; then
    echo "Refusing to overwrite $dest" >&2
    exit 1
fi
mkdir -p "$plugins"
stage=$(mktemp -d "$plugins/.navbar-cat.XXXXXXXX")
trap 'rm -rf -- "$stage"' EXIT
cp -R "build/$id" "$stage/"
omarchy-plugin-validate "$stage/$id"
mv -nT "$stage/$id" "$dest"
[[ ! -e "$stage/$id" ]]
