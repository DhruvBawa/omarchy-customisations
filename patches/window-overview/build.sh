#!/usr/bin/env bash
set -euo pipefail
root=$(cd -- "$(dirname -- "$0")" && pwd)
repo=${1:-$(jq -er .url "$root/upstream.json")}
commit=$(jq -er .commit "$root/upstream.json")
mkdir -p "$root/build"
work=$(mktemp -d "$root/build/check.XXXXXXXX")
trap 'rm -rf -- "$work"' EXIT
plugin=$work/expose.window-overview
git init -q "$plugin"
git -C "$plugin" fetch -q --depth=1 "$repo" "$commit"
cd "$plugin"
git checkout -q --detach "$commit"
git apply --check "$root/overview.patch"
git apply "$root/overview.patch"
git apply --reverse --check "$root/overview.patch"
mv .git "$work/git-metadata"
install -m755 "$root/touchpad-contact" .
install -m644 "$root/tests/test_touchpad_contact.py" tests/
python3 -B -m unittest discover -s tests -p test_touchpad_contact.py
unset QSG_RHI_BACKEND QT_QUICK_BACKEND
QT_QPA_PLATFORM=offscreen timeout 300s /usr/lib/qt6/bin/qmltestrunner -input tests
lua tests/check-workspace-gesture.lua
omarchy plugin validate .
out="$root/build/expose.window-overview"
if [[ -e "$out" || -L "$out" ]]; then
    echo "Move the previous build out of $out before rebuilding." >&2
    exit 1
fi
mv -T "$plugin" "$out"
