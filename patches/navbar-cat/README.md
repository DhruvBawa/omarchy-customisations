# Navbar Cat clock avoidance

Navbar Cat already avoided the clock when choosing where to rest. It could still stop over the time if I moved my pointer there or started playing music while it was crossing.

I [changed how the cat picks a destination](clock.patch) so it continues to the far side of the clock. If I leave the pointer in the middle, it remembers which side it chose. Otherwise, reaching the opposite side would send it straight back.

I reserve the middle 20% of the bar with `"avoidCenter": 0.2`. Setting it to `0` disables the rule. The plugin watches its entry in Omarchy’s `shell.json` and resolves its assets and cursor helper relative to the QML file.

## Build and test

Run `./build.sh` on Omarchy with Git, jq, Node.js and Qt 6’s qmlformat. It fetches the [pinned version](upstream.json), applies the patch, validates the plugin and runs the behaviour tests. To use an existing checkout offline, run `./build.sh "$HOME/.config/omarchy/plugins/io.github.tallsam.navbar-cat"`.

The repository version also recalculates the chosen edge when the bar, clock area or cat changes size. Two regression tests cover these cases.

## Optional installation

Run `./install.sh` to copy the build into an unused plugin directory. It leaves existing plugins and shell settings alone. The cursor helper requires Python 3 and Hyprland.
