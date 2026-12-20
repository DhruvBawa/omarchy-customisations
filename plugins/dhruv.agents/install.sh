#!/usr/bin/env bash
set -euo pipefail
cd -- "$(dirname -- "$0")"
./build.sh
dest="$HOME/.config/omarchy/plugins/dhruv.agents"
mkdir -p "$(dirname -- "$dest")"
# A single mkdir refuses existing directories and symlinks, including my live clone.
mkdir "$dest"
cp -r build/dhruv.agents/{Agent.qml,Main.qml,Panel.qml,assets,manifest.json,bin} "$dest/"
