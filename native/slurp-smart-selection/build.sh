#!/usr/bin/env bash
set -euo pipefail
root=$(cd -- "$(dirname -- "$0")" && pwd)
repo=${1:-$(jq -er .url "$root/upstream.json")}
commit=$(jq -er .commit "$root/upstream.json")
work=$(mktemp -d)
trap 'rm -rf -- "$work"' EXIT

git init -q "$work"
git -C "$work" fetch -q --depth=1 "$repo" "$commit"
cd "$work"
git checkout -q --detach "$commit"
git apply --check "$root/smart-selection.patch"
git apply "$root/smart-selection.patch"

protocols=$(pkg-config --variable=pkgdatadir wayland-protocols)
mkdir build
for xml in "$protocols"/{stable/xdg-shell/xdg-shell,staging/cursor-shape/cursor-shape-v1,unstable/tablet/tablet-unstable-v2,unstable/xdg-output/xdg-output-unstable-v1}.xml protocol/wlr-layer-shell-unstable-v1.xml; do
    name=$(basename "$xml" .xml)
    wayland-scanner client-header "$xml" "build/$name-client-protocol.h"
    wayland-scanner private-code "$xml" "build/$name-protocol.c"
done

flags=$(pkg-config --cflags --libs cairo wayland-client wayland-cursor xkbcommon)
read -ra libs <<< "$flags"
compile() {
    gcc -std=c11 -O2 -Wall -Wextra -Wno-unused-parameter -I. -Iinclude -Ibuild \
        "$1" pool-buffer.c render.c build/*-protocol.c "${libs[@]}" -lrt -o "$2"
}
compile main.c build/slurp
compile "$root/test-selection.c" build/test-selection
build/test-selection
install -Dm755 build/slurp "$root/build/slurp"
