#!/usr/bin/env bash
set -euo pipefail
root=$(cd -- "$(dirname -- "$0")" && pwd)
mkdir -p "$root/build"
work=$(mktemp -d "$root/build/check.XXXXXXXX")
trap 'rm -rf -- "$work"' EXIT
repo=${1:-$(jq -er .url "$root/upstream.json")}
commit=$(jq -er .commit "$root/upstream.json")
plugin="$work/io.github.maajix.spotlight"
git init -q "$plugin"
git -C "$plugin" fetch -q --depth=1 "$repo" "$commit"
git -C "$plugin" checkout -q --detach "$commit"
git -C "$plugin" apply --check "$root/menus.patch"
git -C "$plugin" apply "$root/menus.patch"
git -C "$plugin" apply --reverse --check "$root/menus.patch"
cmp "$plugin/LICENSE" "$root/LICENSE"
omarchy-plugin-validate "$plugin"
/usr/lib/qt6/bin/qmlformat "$plugin/Spotlight.qml" >/dev/null
/usr/lib/qt6/bin/qmlformat "$plugin/ui/panels/SettingsPanel.qml" >/dev/null
mkdir -m 700 "$work/home"
(
    export HOME="$work/home" XDG_CONFIG_HOME="$work/home/.config"
    cd "$plugin"
    node --test tests/commands.test.js tests/settings.test.js
    node "$root/test.cjs" "$plugin"
    python3 -B tests/helper_test.py SettingsWriteTests
)
mv "$plugin/.git" "$work/git"
cp -R "$plugin" "$root/build/"
