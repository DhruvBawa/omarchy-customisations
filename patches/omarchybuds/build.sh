#!/usr/bin/env bash
set -euo pipefail
root=$(cd -- "$(dirname -- "$0")" && pwd)
repo=${1:-$(jq -er .url "$root/upstream.json")}
commit=$(jq -er .commit "$root/upstream.json")
work=$(mktemp -d)
trap 'rm -rf -- "$work"' EXIT

git init -q "$work"
git -C "$work" fetch -q --depth=1 "$repo" "$commit"
git -C "$work" checkout -q --detach "$commit"
git -C "$work" apply --check "$root/passive-mode.patch"
git -C "$work" apply "$root/passive-mode.patch"

cd "$work/daemon"
export CARGO_TARGET_DIR="$root/build/target"
cargo build --locked --release --workspace
cargo test --locked --release --workspace
bin="$CARGO_TARGET_DIR/release"
"$bin/galaxybudsd" --passive --help | grep -F -- '--passive'
grep -Fx 'ExecStart=%h/.local/bin/galaxybudsd --passive' galaxybudsd.service
install -m755 "$bin/galaxybudsd" "$bin/galaxybudsctl" "$root/build/"
install -m644 galaxybudsd.service "$root/build/"
