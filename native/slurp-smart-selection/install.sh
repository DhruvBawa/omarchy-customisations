#!/usr/bin/env bash
set -euo pipefail
cd -- "$(dirname -- "$0")"
dest=$HOME/.local/lib/slurp-smart
link=$HOME/.local/bin/slurp-smart
if [[ ! -x build/slurp ]]; then
    echo 'Run ./build.sh first.' >&2
    exit 1
fi
for path in "$dest" "$link"; do
    if [[ -e "$path" || -L "$path" ]]; then
        echo "Already exists: $path" >&2
        exit 1
    fi
done
mkdir -p -- "$HOME/.local/bin" "$HOME/.local/lib"
mkdir -- "$dest"
install -Dm755 build/slurp "$dest/build/slurp"
install -m755 slurp-smart "$dest/slurp-smart"
install -m644 LICENSE "$dest/LICENSE"
ln -sT -- "$dest/slurp-smart" "$link"
