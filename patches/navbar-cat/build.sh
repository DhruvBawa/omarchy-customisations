#!/usr/bin/env bash
set -euo pipefail
root=$(cd -- "$(dirname -- "$0")" && pwd)
mkdir -p "$root/build"
work=$(mktemp -d "$root/build/check.XXXXXXXX")
trap 'rm -rf -- "$work"' EXIT
repo=${1:-$(jq -er .url "$root/upstream.json")}
commit=$(jq -er .commit "$root/upstream.json")
plugin="$work/io.github.tallsam.navbar-cat"
git init -q "$plugin"
git -C "$plugin" fetch -q --depth=1 "$repo" "$commit"
git -C "$plugin" checkout -q --detach "$commit"
git -C "$plugin" apply --check "$root/clock.patch"
git -C "$plugin" apply "$root/clock.patch"
git -C "$plugin" apply --reverse --check "$root/clock.patch"
cmp "$plugin/LICENSE" "$root/LICENSE"
omarchy-plugin-validate "$plugin"
/usr/lib/qt6/bin/qmlformat "$plugin/Cat.qml" >/dev/null
node "$plugin/test/brain.test.mjs"
mv "$plugin/.git" "$work/git"
cp -R "$plugin" "$root/build/"
