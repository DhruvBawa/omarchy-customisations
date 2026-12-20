#!/usr/bin/env bash
set -euo pipefail
root=$(cd -- "$(dirname -- "$0")" && pwd)
stock=/usr/share/omarchy/shell/plugins/bar/widgets
work=$(mktemp -d)
trap 'rm -rf -- "$work"' EXIT
cd "$work"
cp "$stock/Workspaces.qml" "$root/WorkspaceApps.js" .
cp "$stock/Workspaces.manifest.json" manifest.json
git apply --check "$root/workspace-icons.patch"
git apply "$root/workspace-icons.patch"
jq -e '.id == "dhruv.workspaces"' manifest.json >/dev/null
omarchy-plugin-validate "$work"
dest="$root/build/dhruv.workspaces"
mkdir -p "$dest"
install -m644 *.qml *.js manifest.json "$dest/"
