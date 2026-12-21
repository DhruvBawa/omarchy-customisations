# System-wide volume controls

When one app played through my laptop and another through a Bluetooth speaker, the volume keys only adjusted one output. I made [a Bash script](omarchy-volume-all) that reads the default output once and applies the same target to every output. If the laptop is at 30% and Bluetooth is at 60%, pressing volume up with the laptop as default sets both to 35%.

The volume keys move in steps of 5 percentage points, or 1 with Alt, within 0–100%. Mute reverses the default output’s mute state and applies it to all outputs. I use `flock` so repeated key presses take turns reading and updating the volume.

I also use a [WirePlumber rule](../jbl-volume/) for my JBL Flip 6 so changes to its output level take effect in software.

## Using it

I ported my old Hyprland shortcuts to [Lua](volume.lua) and replaced the SwayOSD call with `omarchy-osd` for Omarchy 4.6.1-1. This version is optional. My current desktop still uses the stock volume bindings.

From this folder, copy `omarchy-volume-all` into `~/.local/bin/` on your PATH and `volume.lua` into `~/.config/hypr/personal/`. Add `require("hypr.personal.volume")` after the existing bindings in `hyprland.lua`. This replaces five shortcuts and leaves Shift + Mute available to switch outputs.

Start at a low level. Volume changes set **every** sink reported by `pactl`, including virtual outputs, to the same percentage and reset channel balance. Equal percentages can sound very different on different devices.

Run `bash test.sh` with Bash, jq, flock and Lua on Omarchy. The tests simulate the audio server and display, and check all five keybindings.
