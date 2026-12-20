#!/usr/bin/env bash
set -euo pipefail
root=$(cd -- "$(dirname -- "$0")" && pwd)
stock=/usr/share/omarchy/shell/plugins/lock
work=$(mktemp -d)
trap 'rm -rf -- "$work"' EXIT
cd "$work"
cp "$stock"/*.qml "$stock"/*.js "$stock/manifest.json" .
cp "$root"/{LockStatus.qml,Status.js} .
git apply --check "$root/lock-view.patch"
git apply "$root/lock-view.patch"
jq -e '.id == "dhruv.lock"' manifest.json >/dev/null
cmp "$stock/Service.qml" Service.qml
cmp "$stock/FingerprintModel.js" FingerprintModel.js
omarchy-plugin-validate "$work"
dest="$root/build/dhruv.lock"
mkdir -p "$dest"
install -m644 *.qml *.js manifest.json "$dest/"
