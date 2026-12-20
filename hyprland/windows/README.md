# Hyprland window rules

I open Yazi in a centred 900 × 600 floating terminal. My [rules](rules.lua) match the window class `org.omarchy.yazi` so other terminals keep their usual layout. I disable shadows on other windows and leave Yazi’s shadow to my [appearance settings](../appearance/).

Omarchy already floats OmaCalc. I set its size to 400 × 568 and its opacity to 80% whether it has focus or not. To keep it below my bar, I place it 46 pixels from the top. Hyprland evaluates `monitor_w - window_w - 20` when the window opens, leaving a 20-pixel gap on the right.

## Check the rules

Run these commands from this directory on Omarchy.

```sh
lua test.lua
./verify.sh
```

The Lua test captures the rules registered through Omarchy’s helper and checks the placement calculation at three monitor widths. The verifier loads a temporary configuration without starting a desktop or reloading the current session.

## Using the rules

Copy `rules.lua` to `~/.config/hypr/personal/windows.lua` and load it after Omarchy’s defaults in `hyprland.lua` with `require("hypr.personal.windows")`. Remove any duplicate rules first. Yazi needs a terminal launched with the matching class.
