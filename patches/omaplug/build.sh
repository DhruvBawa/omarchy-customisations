#!/usr/bin/env bash
set -euo pipefail
root=$(cd -- "$(dirname -- "$0")" && pwd)
mkdir -p "$root/build"
work=$(mktemp -d "$root/build/check.XXXXXXXX")
trap 'rm -rf -- "$work"' EXIT
repo=${1:-$(jq -er .url "$root/upstream.json")}
commit=$(jq -er .commit "$root/upstream.json")
plugin="$work/omaplug"
git init -q "$plugin"
git -C "$plugin" fetch -q --depth=1 "$repo" "$commit"
git -C "$plugin" checkout -q --detach "$commit"
git -C "$plugin" apply --check "$root/update-local.patch"
git -C "$plugin" apply "$root/update-local.patch"
git -C "$plugin" apply --reverse --check "$root/update-local.patch"
cmp "$plugin/LICENSE" "$root/LICENSE"
omarchy-plugin-validate "$plugin"
for file in Panel.qml panel/plugin/{ContextMenu,Row}.qml panel/updates/Page.qml tests/AutoCheckLogic.qml; do
    /usr/lib/qt6/bin/qmlformat "$plugin/$file" >/dev/null
done
(
    export HOME="$work/home" XDG_RUNTIME_DIR="$work/runtime" GIT_CONFIG_NOSYSTEM=1
    mkdir -m 700 "$HOME" "$XDG_RUNTIME_DIR"
    cd "$plugin"
    bash tests/plugin-state-test.sh
    node tests/bulk-update-scope-test.cjs
    bash tests/auto-check-test.sh
)
mv "$plugin/.git" "$work/git"
cp -R "$plugin" "$root/build/"
