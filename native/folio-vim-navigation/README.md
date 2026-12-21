# Vim-style navigation in Folio

I wanted to browse files with `h`, `j`, `k` and `l` and still type those letters when renaming a file. I mapped the keys in Folio’s file views so the shortcuts only apply when a view has keyboard focus.

![Navigating with h, j, k and l, then typing the same keys to rename a file to hjkl-map.md](../../assets/demos/folio-navigation.gif)

`j` moves down and `k` moves up. The other two keys follow the view’s existing left and right arrow actions.

| View | `h` | `l` |
| --- | --- | --- |
| Grid | Move left | Move right |
| List | Collapse a folder or move to its parent | Expand a folder or move to its first child |
| Columns | Go up a directory | Enter the selected folder |

The table assumes a left-to-right layout. The [QML patch](vim-navigation.patch) reuses Folio’s selection logic and respects mirrored layouts in list and column views. I used the [same approach to keyboard focus in MindMesh](../../Lessons/CP2106.md#context-aware-keyboard-shortcuts).

## Build and try it

On Arch Linux, use `base-devel`, `git`, `jq`, `cmake`, `qt6-base`, `qt6-declarative`, `glib2`, `fontconfig`, `wayland` and `zlib`. Run these commands from this directory.

```bash
./build.sh
./build/folio-hjkl
```

The script checks out [Folio v0.8.4](upstream.json) in a temporary directory, applies the patch and builds the application. To build offline, pass an absolute path to a local Folio Git repository containing the pinned commit as the first argument to `./build.sh`.

Before saving the binary, the script runs the affected Qt tests offscreen. They check navigation in all three views, modifier handling and typing `hjkl` into the path bar.

## Optional installation

Run `./install.sh` to add `~/.local/bin/folio-hjkl`. It refuses to overwrite an existing command at that path. To uninstall, remove that file.

The command leaves the default file manager unchanged. It uses Folio’s existing settings and looks for bundled plugins in `/usr/share/folio/plugins`.

Upstream Folio is [MIT licensed](LICENSE), © 2026 David Heinemeier Hansson.
