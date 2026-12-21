#!/usr/bin/env bash
set -euo pipefail
root=$(cd -- "$(dirname -- "$0")" && pwd)
mkdir -p "$root/build"
work=$(mktemp -d "$root/build/check.XXXXXXXX")
trap 'rm -rf -- "$work"' EXIT

for id in bibek.media io.github.saikomantisu.playerwidget; do
    metadata="$root/$id/upstream.json"
    repo=$(jq -er .url "$metadata")
    if [[ -n ${1:-} ]]; then repo="$1/$id"; fi
    commit=$(jq -er .commit "$metadata")
    plugin="$work/$id"
    patch="$root/$id/controls.patch"
    git init -q "$plugin"
    git -C "$plugin" fetch -q --depth=1 "$repo" "$commit"
    git -C "$plugin" checkout -q --detach "$commit"
    git -C "$plugin" apply --check "$patch"
    git -C "$plugin" apply "$patch"
    git -C "$plugin" apply --reverse --check "$patch"
    mv "$plugin/.git" "$work/$id.git"
    cmp "$plugin/LICENSE" "$root/$id/LICENSE"
    omarchy-plugin-validate "$plugin"
    for file in "$plugin"/*.qml; do
        /usr/lib/qt6/bin/qmlformat "$file" >/dev/null
    done
done
node "$root/test.mjs" "$work"
for id in bibek.media io.github.saikomantisu.playerwidget; do
    cp -R "$work/$id" "$root/build/"
done
