#!/usr/bin/env bash
set -euo pipefail
root=$(cd -- "$(dirname -- "$0")" && pwd)
repo=${1:-$(jq -er .url "$root/upstream.json")}
commit=$(jq -er .commit "$root/upstream.json")
work=$(mktemp -d)
trap 'rm -rf -- "$work"' EXIT

git init -q "$work/src"
git -C "$work/src" fetch -q --depth=1 "$repo" "$commit"
git -C "$work/src" checkout -q --detach "$commit"
git -C "$work/src" apply --check "$root/vim-navigation.patch"
git -C "$work/src" apply "$root/vim-navigation.patch"

cmake -S "$work/src" -B "$work/out" -DCMAKE_BUILD_TYPE=Release -DBUILD_TESTING=ON
cmake --build "$work/out" --parallel "${JOBS:-4}" --target folio test_ui
(
    cd "$work/out"
    export HOME="$work/home" XDG_CONFIG_HOME="$work/home/.config"
    export XDG_DATA_HOME="$work/home/.local/share" XDG_CACHE_HOME="$work/home/.cache"
    export XDG_STATE_HOME="$work/home/.local/state" XDG_RUNTIME_DIR="$work/runtime"
    mkdir -m 700 "$HOME" "$XDG_RUNTIME_DIR"
    QT_QPA_PLATFORM=offscreen QT_QUICK_BACKEND=software ./test_ui \
        folderKeyboardScrolls folderArrowModifiersAreIgnored \
        ctrlLReselectsOpenPathBarAndRespectsModals
)
install -Dm755 "$work/out/folio" "$root/build/folio-hjkl"
