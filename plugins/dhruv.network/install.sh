#!/usr/bin/env bash
set -euo pipefail
cd -- "$(dirname -- "$0")"
./build.sh
dest="$HOME/.config/omarchy/plugins/dhruv.network"
mkdir -p "$(dirname -- "$dest")"
# A single mkdir refuses existing directories and symlinks, including my live clone.
mkdir "$dest"
cp build/dhruv.network/{Panel.qml,Model.js,manifest.json,network-status} "$dest/"
