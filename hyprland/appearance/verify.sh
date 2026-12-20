#!/usr/bin/env bash
set -euo pipefail
cd -- "$(dirname -- "$0")"
work=$(mktemp -d)
trap 'rm -rf -- "$work"' EXIT
config="$work/.config/hypr"
mkdir -p "$config/personal"
cp appearance.lua "$config/personal/"
cp ../windows/rules.lua "$config/personal/windows.lua"
cat > "$config/hyprland.lua" <<'LUA'
dofile("/usr/share/omarchy/default/hypr/bootstrap.lua")
require("default.hypr.helpers")
require("default.hypr.looknfeel")
require("hypr.personal.appearance")
require("hypr.personal.windows")
LUA
env -i HOME="$work" XDG_RUNTIME_DIR="$work" PATH=/usr/bin \
    Hyprland --verify-config --config "$config/hyprland.lua"
