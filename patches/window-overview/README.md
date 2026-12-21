# Touchpad dragging in Exposé

I wanted to move a window across workspaces even when I ran out of room on my touchpad. I changed Exposé so I can right-click a window card, lift my finger to reposition it and keep dragging. Lifting over a workspace drops the window there.

![Dragging the Projects window from workspace 1 to 8 across two touchpad gestures](../../assets/demos/expose.gif)

*I used simulated touchpad events and sample windows to demonstrate the drag and drop in an isolated QML preview.*

## How it works

While a card is held, [a Python helper](touchpad-contact) reads Linux input events. It checks `BTN_TOUCH` at the end of each event frame so a button release or a pause in movement doesn’t count as a finger lift. If events are lost, it reads the current contact state again without reporting a false drop.

On a lift, QML waits 16 ms for the final pointer movement and checks whether the card is over a workspace. Touching down again cancels the timer. The [patch](overview.patch) also orders cards by workspace, shows all ten workspace slots and highlights keyboard selection.

## Build and test

On Omarchy, use Git, jq, Python 3, Lua and Qt 6 Declarative. Run from this directory.

```bash
./build.sh
```

This applies the patch to [Exposé 6.6.2](upstream.json) and runs the [contact tests](tests/test_touchpad_contact.py), offscreen QML tests, workspace gesture check and manifest validation. No input device access is needed. See [my CS2103T notes](../../Lessons/CS2103T.md#testing-edge-cases) for the edge cases.

For an offline build, pass an absolute path to a local upstream Git checkout. Move any previous `build/expose.window-overview` directory aside before rebuilding.

## Optional setup

The helper needs read access to one touchpad. I replaced my laptop’s hardcoded device name with a stable link, `/dev/input/expose-touchpad`.

1. Identify your touchpad with `libinput list-devices`. Check its exact name in `/sys/class/input/eventN/device/name`, replacing `eventN` with its kernel event node.
2. Copy the [udev template](70-expose-touchpad.rules.example) to a working file and replace the placeholder with that exact name. Use a unique name without wildcards. The rule grants the active local session access to raw events from the matched touchpad. Other processes in that session can also read those events.
3. Verify the edited file with `udevadm verify 70-expose-touchpad.rules`. Have an administrator place it in `/etc/udev/rules.d/` without overwriting an existing rule. After rebooting, check that `readlink -f /dev/input/expose-touchpad` points to the intended device and `test -r /dev/input/expose-touchpad` succeeds.
4. For a fresh installation, run `./install.sh`. It copies the plugin into the user’s Omarchy plugin directory and refuses to replace an existing installation. Enable Exposé in Omarchy and restart the shell after closing the overview.

To remove it, disable Exposé, move the installed plugin out of the plugins directory and remove only the rule you added. Reboot to clear the device permissions.

[Upstream Exposé](https://github.com/kristofferR/omarchy-expose) is [MIT licensed](LICENSE), © 2026 Harel Malka and kristofferR.
