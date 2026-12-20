#!/usr/bin/env bash
set -euo pipefail
cd -- "$(dirname -- "$0")"
work=$(mktemp -d)
trap 'rm -rf -- "$work"' EXIT
mkdir -p "$work/.config/hypr/personal"
cp rules.lua "$work/.config/hypr/personal/windows.lua"
cat > "$work/.config/hypr/hyprland.lua" <<'LUA'
dofile("/usr/share/omarchy/default/hypr/bootstrap.lua")
require("default.hypr.helpers")
require("hypr.personal.windows")
LUA
env -i HOME="$work" XDG_RUNTIME_DIR="$work" PATH=/usr/bin \
    Hyprland --verify-config --config "$work/.config/hypr/hyprland.lua"
