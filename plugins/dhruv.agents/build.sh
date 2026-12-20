#!/usr/bin/env bash
set -euo pipefail
root=$(cd -- "$(dirname -- "$0")" && pwd)
stock=/usr/share/omarchy/shell/plugins/agents
work=$(mktemp -d)
trap 'rm -rf -- "$work"' EXIT
cd "$work"
cp -r "$stock"/{Agent.qml,Main.qml,Panel.qml,assets,manifest.json} .
git apply --check "$root/accounts.patch"
git apply "$root/accounts.patch"
for suffix in .svg -light.svg; do
    cp "assets/codex$suffix" "assets/codexwork$suffix"
done
mkdir bin
install -m755 "$root"/bin/{codex-account-usage,omarchy-agent-usage-update} bin/
jq -e '.id == "dhruv.agents"' manifest.json >/dev/null
omarchy-plugin-validate "$work"
dest="$root/build/dhruv.agents"
mkdir -p "$dest"
cp -r Agent.qml Main.qml Panel.qml assets manifest.json bin "$dest/"
