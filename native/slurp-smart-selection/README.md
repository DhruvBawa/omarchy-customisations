# Smart screenshot selection

I wanted to capture a window or drag out a region without choosing a mode first. I changed slurp’s pointer handler and added a Hyprland launcher that copies the result to the clipboard as a PNG.

![Dragging to select a region and right-clicking to select a window](../../assets/demos/smart-selection.gif)

| Input | Result |
| --- | --- |
| Left drag | Capture a region at least 5 logical pixels wide and tall. Smaller drags and bare clicks keep the picker open. |
| Right click | Capture the smallest window rectangle under the pointer, or the monitor if no window matches. |
| Escape | Cancel without changing the clipboard. |

The launcher passes window rectangles from Hyprland to slurp. The `-o` option adds monitor rectangles. With overlapping windows, the smallest rectangle wins even if another window is on top. Grim captures the pixels visible on screen.

My original wrapper relied on Omarchy calling slurp. Omarchy 4.6.1 uses Omasnap, so I now provide a separate command that leaves the default screenshot shortcut alone.

## Build and try it

On Arch Linux, the dependencies are `git`, `gcc`, `pkgconf`, `wayland`, `wayland-protocols`, `cairo`, `libxkbcommon`, `jq`, `hyprland`, `grim` and `wl-clipboard`. Run these commands from this directory.

```bash
./build.sh
./test-launcher.sh
./slurp-smart
```

The build fetches the [pinned slurp 1.5.0 revision](upstream.json), applies [my C patch](smart-selection.patch) in a temporary checkout and runs the pointer tests. For an offline build, pass an absolute path to a local slurp Git repository containing that commit as the first argument to `./build.sh`.

The launcher test uses a temporary home and simulated desktop commands. Only the last command opens the picker and can replace your clipboard.

## Optional installation

Run `./install.sh` to install under `~/.local/lib/slurp-smart` and create `~/.local/bin/slurp-smart`. The installer refuses to overwrite either path. Run `slurp-smart` with `~/.local/bin` on your PATH or bind it to a spare Hyprland shortcut.

To uninstall, remove the symlink and the dedicated directory above. The packaged slurp and Omasnap remain unchanged.

Upstream slurp is [MIT licensed](LICENSE), © 2018 emersion.
