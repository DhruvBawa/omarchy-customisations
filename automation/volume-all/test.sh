#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
export XDG_RUNTIME_DIR="$tmp" PATH="$tmp:$PATH"
cat > "$tmp/pactl" <<'MOCK'
#!/bin/bash
case "$*" in
  get-default-sink) echo "${DEFAULT:-laptop}" ;;
  "-f json list sinks")
    echo '[{"name":"bluetooth","volume":{"mono":{"value_percent":"60%"}},"mute":true},
           {"name":"laptop","volume":{"left":{"value_percent":"'$LEVEL'%"}},"mute":'$MUTED'}]' ;;
  set-sink-*) echo "$*" ;;
  *) exit 1 ;;
esac
MOCK
printf '%s\n' '#!/bin/bash' 'echo "osd $*"' > "$tmp/omarchy-osd"
chmod +x "$tmp/pactl" "$tmp/omarchy-osd"

check() {
  local action=$1 command=$2 target=$3 icon=$4 progress=$5
  ./omarchy-volume-all "$action" > "$tmp/result"
  diff -u - "$tmp/result" <<EXPECTED
set-sink-$command bluetooth $target
set-sink-$command laptop $target
osd -i volume-$icon -p $progress
EXPECTED
}

export LEVEL=30 MUTED=false DEFAULT=laptop
check raise volume 35% high 35
check lower volume 25% high 25
check +1 volume 31% high 31
check -1 volume 29% high 29
LEVEL=99 check raise volume 100% high 100
LEVEL=3 check lower volume 0% muted 0
check mute-toggle mute 1 muted 30
MUTED=true check mute-toggle mute 0 high 30
DEFAULT=missing ./omarchy-volume-all raise > "$tmp/result" 2>"$tmp/error" && exit 1
[[ ! -s "$tmp/result" ]]
grep -q 'Cannot read the default output' "$tmp/error"

lua - <<'LUA'
package.path = "/usr/share/omarchy/?.lua;" .. package.path
local expected = {
    XF86AudioRaiseVolume = "raise", XF86AudioLowerVolume = "lower",
    XF86AudioMute = "mute-toggle",
    ["ALT + XF86AudioRaiseVolume"] = "+1", ["ALT + XF86AudioLowerVolume"] = "-1",
}
local removed = {}
hl = {
    dsp = { exec_cmd = function(cmd) return cmd end },
    unbind = function(key) removed[key] = true end,
    bind = function(key, cmd, opts)
        assert(removed[key] and cmd == "omarchy-volume-all " .. expected[key])
        assert(opts.locked and opts.repeating == (key ~= "XF86AudioMute"))
        expected[key] = nil
    end,
}
require("default.hypr.helpers")
dofile("volume.lua")
assert(next(expected) == nil)
LUA
echo "Volume and binding checks passed."
