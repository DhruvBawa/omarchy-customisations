# Power-aware refresh rate

I wanted 120 Hz when plugged in and 60 Hz on battery without changing my laptop’s resolution. My [Bash watcher](refresh-rate-on-power) listens for UPower events and uses Omarchy’s power detector to decide which rate to request.

My original script replaced a generated monitor file whenever the power source changed. After the switch to Lua, my desktop stopped loading that file. I adapted the script for Omarchy 4.6.1 to update just the running panel’s mode through Hyprland. My saved monitor configuration stays intact.

## Check and run

The script targets my `eDP-1` panel at 2880 × 1800. Check the constants against `hyprctl monitors -j` before using it on another machine. It needs Bash, jq, flock, UPower and Omarchy’s `omarchy-power-present`.

| Command | Behaviour |
| --- | --- |
| `./refresh-rate-on-power` | Print the current and target rates without applying changes |
| `./refresh-rate-on-power --once` | Apply the target rate once |
| `./refresh-rate-on-power --watch` | Apply it at startup and recheck on UPower events |

The watcher skips inactive panels, other resolutions and redundant changes. It checks the advertised modes before switching. A file lock prevents duplicate watchers.

Stop the watcher with Ctrl+C. The current mode remains until another change or a configuration reload. A reload can restore the saved rate until the next power event.

## Tests

Run `python3 test.py -v`. The [tests](test.py) point Omarchy’s power detector at temporary power-supply files and simulate UPower and Hyprland. They never change a display.
