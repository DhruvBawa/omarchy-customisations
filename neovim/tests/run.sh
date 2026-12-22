#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
tmp=$(mktemp -d)
trap 'rm -rf -- "$tmp"' EXIT
env -i PATH="$PATH" HOME="$tmp" nvim --headless -u NONE -i NONE -n -l tests/workspaces.lua
