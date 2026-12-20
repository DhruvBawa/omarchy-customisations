#!/usr/bin/env bash
set -euo pipefail
cd -- "$(dirname -- "$0")"
./build.sh
dest="$HOME/.config/omarchy/plugins/dhruv.workspaces"
mkdir -p "$(dirname -- "$dest")"
# A single mkdir refuses existing directories and symlinks, including my live clone.
mkdir "$dest"
cp build/dhruv.workspaces/{*.qml,*.js,manifest.json} "$dest/"
