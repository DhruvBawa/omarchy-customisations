#!/usr/bin/env bash
set -euo pipefail
root=$(cd -- "$(dirname -- "$0")" && pwd)
stock=/usr/share/omarchy/shell/plugins/notifications
work=$(mktemp -d)
trap 'rm -rf -- "$work"' EXIT
cd "$work"
cp "$stock"/*.qml "$stock"/*.js "$stock/manifest.json" .
git apply --check "$root/chat-focus.patch"
git apply "$root/chat-focus.patch"
jq -e '.id == "dhruv.notifications"' manifest.json >/dev/null
omarchy-plugin-validate "$work"
dest="$root/build/dhruv.notifications"
mkdir -p "$dest"
install -m644 *.qml *.js manifest.json "$dest/"
