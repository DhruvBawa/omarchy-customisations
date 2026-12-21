# Hyprland keybindings and gestures

I use the same left and right keys to navigate at two levels. `Super + H/L` moves focus between windows. Adding `Ctrl` moves between numbered workspaces, including empty ones.

| Shortcut | What I use it for |
| --- | --- |
| Alt + Home | Send End, releasing it 50 ms later |
| F9 or keycode 248 | Return to the previous workspace in either Fn mode |
| Hold F10 | Start [Voxtype](../../automation/dictation/) on press and stop on release |
| Copilot key | Wait 150 ms for the modifiers to clear, then open the context menu with wtype |
| Super + Alt + H/L | Open the hardware menu or cycle the workspace layout |
| Super + Ctrl + Alt + L | Lock the session |
| Three fingers left / right | Move to the next / previous workspace |
| Three fingers up / down | Open / close [Exposé](../../patches/window-overview/) |

I adapted [my bindings](bindings.lua) to Omarchy 4.6.1-1. I use `o.bind_hold` so changing modifiers while dictating won’t swallow the release. [Horizontal swipes](gestures.lua) dispatch directly through Lua, saving a call to `hyprctl`.

## Try the logic

Run `lua test.lua` from this folder on Omarchy. The [tests](test.lua) use the installed binding helpers and simulate Hyprland events. They don’t launch apps or change the running desktop.

## Using the overrides

Copy the modules you want into `~/.config/hypr/personal/`. In `hyprland.lua`, set `omarchy_default_gestures = false` **before** the existing `require("default.hypr.omarchy")` if using my gestures. This disables the stock four-finger gestures too. Load the selected modules after the existing input and binding imports.

```lua
require("hypr.personal.bindings")
require("hypr.personal.gestures")
require("hypr.personal.apps")
require("hypr.personal.plugins")
```

Check your keyboard’s keycodes and edit the sample Firefox profile names in [apps.lua](apps.lua). [plugins.lua](plugins.lua) assumes my installed shell plugins and replaces `Super + M` with Exposé. Skip any shortcuts already managed by your plugins. Remove duplicate gestures before loading these files.
