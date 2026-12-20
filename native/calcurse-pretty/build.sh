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
git apply --check "$root/task-groups.patch"
git apply "$root/task-groups.patch"

# The Arch build uses glibc, the flat ncurses header and system help files.
cat > config.h <<CONFIG
#define VERSION "$(jq -er .version "$root/upstream.json")"
#define PACKAGE "calcurse"
#define HAVE_NCURSES_H 1
#define ENABLE_NLS 1
#define LOCALEDIR "/usr/share/locale"
#define DOCDIR "/usr/share/doc/calcurse"
CONFIG
flags=$(pkg-config --libs ncursesw)
read -ra curses <<< "$flags"
gcc -std=c99 -O2 -Wall -D_POSIX_C_SOURCE=200809L -I. src/*.c \
    "${curses[@]}" -pthread -lm -o calcurse-pretty
install -Dm755 calcurse-pretty "$root/build/calcurse-pretty"
