#!/usr/bin/env bash
set -euo pipefail
cd -- "$(dirname -- "$0")"

if [[ ! -x build/folio-hjkl ]]; then
    echo 'Run ./build.sh first.' >&2
    exit 1
fi

# Keep both the packaged folio command and any existing local wrapper intact.
dest=$HOME/.local/bin/folio-hjkl
mkdir -p -- "$HOME/.local/bin"
tmp=$(mktemp -d "$HOME/.local/bin/.folio-install.XXXXXXXX")
trap 'rm -rf -- "$tmp"' EXIT
install -m755 build/folio-hjkl "$tmp/folio-hjkl"
# A hard link creates the destination atomically and fails if it exists.
ln -T -- "$tmp/folio-hjkl" "$dest"
printf 'Installed %s\n' "$dest"
