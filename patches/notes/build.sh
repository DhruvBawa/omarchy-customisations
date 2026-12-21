#!/usr/bin/env bash
set -euo pipefail
root=$(cd -- "$(dirname -- "$0")" && pwd)
mkdir -p "$root/build"
work=$(mktemp -d /tmp/notes.XXXXXXXX)
trap 'rm -rf -- "$work"' EXIT
repo=${1:-$(jq -er .url "$root/upstream.json")}
commit=$(jq -er .commit "$root/upstream.json")
plugin="$work/rdf.notes"
git init -q "$plugin"
git -C "$plugin" fetch -q --depth=1 "$repo" "$commit"
git -C "$plugin" checkout -q --detach "$commit"
git -C "$plugin" apply --check "$root/notes.patch"
git -C "$plugin" apply "$root/notes.patch"
git -C "$plugin" apply --reverse --check "$root/notes.patch"
mv "$plugin/.git" "$work/git"
cmp "$plugin/LICENSE" "$root/LICENSE"
cp -R "$root/omacalc" "$root/note-files.py" "$plugin/"
mkdir "$work/obj" "$work/templates"
cp "$plugin"/{Panel,Store}.qml "$work/templates/"
python3 "$root/paths.py" "$plugin" "$plugin"
(
    cd "$work/obj"
    qmake6 "$plugin/omacalc/backend.pro"
    make -s -j2
    cp libnotesomacalc.so "$plugin/omacalc/"
)
omarchy-plugin-validate "$plugin"
for file in "$plugin"/{Panel,Store,omacalc/Calculator,omacalc/CalcButton}.qml; do
    /usr/lib/qt6/bin/qmlformat "$file" >/dev/null
done
mkdir -m 700 "$work/home" "$work/runtime"
cp -R "$root/tests" "$plugin/"
HOME="$work/home" XDG_RUNTIME_DIR="$work/runtime" QT_QPA_PLATFORM=offscreen \
    /usr/lib/qt6/bin/qmltestrunner -import "$plugin/tests/imports" -input "$plugin/tests"
python3 "$root/tests/test_notes.py" "$plugin/note-files.py"
mkdir "$work/harness"
cp "$plugin/Store.qml" "$root/tests/StoreCheck.qml" "$work/harness/"
HOME="$work/home" XDG_RUNTIME_DIR="$work/runtime" QT_QPA_PLATFORM=offscreen \
    NOTES_TEST_DIR="$work/home/test notes" timeout 12 quickshell --no-color -p "$work/harness/StoreCheck.qml" 2>&1 | tee "$work/store.log"
grep -q STORE_CHECK_PASSED "$work/store.log"
mv "$plugin/tests" "$work/test-sources"
cp "$work/templates/"*.qml "$plugin/"
python3 "$root/paths.py" "$plugin" "$root/build/rdf.notes"
cp -R "$work/templates" "$plugin" "$root/build/"
