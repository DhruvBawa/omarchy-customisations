#!/usr/bin/env bash
set -euo pipefail
root=$(cd -- "$(dirname -- "$0")" && pwd)
mkdir -p "$root/build"
work=$(mktemp -d "$root/build/check.XXXXXXXX")
trap 'rm -rf -- "$work"' EXIT
ids=(io.github.tyrichards.tray rimuru.screentime omaplug)
for id in "${ids[@]}"; do
    base="$root/$id"
    if [[ $id == omaplug ]]; then base="$root/../omaplug"; fi
    repo=$(jq -er .url "$base/upstream.json")
    if [[ -n ${1:-} ]]; then repo="$1/$id"; fi
    commit=$(jq -er .commit "$base/upstream.json")
    plugin="$work/$id"
    git init -q "$plugin"
    git -C "$plugin" fetch -q --depth=1 "$repo" "$commit"
    git -C "$plugin" checkout -q --detach "$commit"
    cmp "$base/LICENSE" "$plugin/LICENSE"
    if [[ $id == omaplug ]]; then
        git -C "$plugin" apply "$base/update-local.patch"
    fi
    patch="$root/$id/tray.patch"
    git -C "$plugin" apply --check "$patch"
    git -C "$plugin" apply "$patch"
    git -C "$plugin" apply --reverse --check "$patch"
    while read -r file; do
        /usr/lib/qt6/bin/qmlformat "$plugin/$file" >/dev/null
    done < <(git -C "$plugin" diff --name-only HEAD -- '*.qml')
    mv "$plugin/.git" "$work/$id.git"
    omarchy-plugin-validate "$plugin"
done
node "$root/test.mjs" "$work"
python3 "$root/test_loader.py" "$work"
node "$work/rimuru.screentime/tests/model.test.js"
bash "$work/omaplug/tests/nested-widget-toggle-test.sh"
node "$work/omaplug/tests/bulk-update-scope-test.cjs"
for id in "${ids[@]}"; do cp -R "$work/$id" "$root/build/"; done
