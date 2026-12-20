#!/usr/bin/env bash
set -euo pipefail
root=$(cd -- "$(dirname -- "$0")" && pwd)
stock=/usr/share/omarchy/shell/plugins/panels/network
work=$(mktemp -d)
trap 'rm -rf -- "$work"' EXIT
cd "$work"
cp "$stock"/{Panel.qml,Model.js,manifest.json} .
git apply --check "$root/latency.patch"
git apply "$root/latency.patch"
install -m755 "$root/network-status" .
jq -e '.id == "dhruv.network"' manifest.json >/dev/null
grep -Fq 'command: [root.networkStatusCommand, "--verbose"]' Panel.qml
omarchy-plugin-validate "$work"
dest="$root/build/dhruv.network"
mkdir -p "$dest"
install -m644 Panel.qml Model.js manifest.json "$dest/"
install -m755 network-status "$dest/"
