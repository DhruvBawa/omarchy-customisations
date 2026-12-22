# Neovim

I use LazyVim on Omarchy. These are the parts of my configuration I changed, with the same paths they have under `~/.config/nvim/`. I left out the plugin manager, generated theme, virtual environment and saved sessions.

## Named workspaces

I sometimes need two different sets of files open in the same project. I replaced LazyVim’s default session plugin with a [Lua workspace manager](lua/config/workspaces.lua) that identifies each workspace by its folder and name.

I use `W` on the [dashboard](lua/plugins/workspaces.lua) to choose a folder in Yazi and name the workspace. Pressing `w` lets me reopen one. Neovim saves the active layout when I switch workspaces or exit. It restores tabs, splits, folds and each tab’s Neo-tree directory.

| Shortcut | Action |
| --- | --- |
| `<leader>qw` | Pick a workspace |
| `<leader>qW` | Create a workspace |
| `<leader>qs` | Save all edits and leave |
| `<leader>ql` | Discard edits and leave after confirmation |
| `<leader>qD` | Delete the active workspace |
| `Ctrl+x` in the picker | Delete the selected workspace |

Saving a layout doesn’t save unsaved text. When I switch workspaces with modified buffers, I can save, discard or cancel. Deleting a workspace removes its session and registry entry and leaves the project files alone.

## Development tools

### Learning Python in Neovim

The Python tutorials I followed used PyCharm, which automatically created a virtual environment for each new project. I wanted to learn Python in Neovim because I planned to keep using it long term, so I added that convenience to my setup.

When I open a Python file, [my Lua helper](lua/config/python_env.lua) looks for an existing virtual environment and uses `uv` to create one if needed. I can see the [active environment](lua/plugins/python-env.lua) in the status line and install packages into it with `:InstallPackage`.

### Other tools

- [Java](lua/plugins/java.lua) — I point JDTLS directly at the JDK managed by mise. My [Java file settings](lua/config/autocmds.lua) use four spaces for CS2103T while my [default](lua/config/options.lua) is two.
- [QML and YAML](lua/plugins/languages.lua) — I use the system Qt language server and run `yamllint` on YAML files.
- [Sidekick](lua/plugins/sidekick-profiles.lua) — I give my personal and work Codex sessions separate home directories.

## Navigation and appearance

I added [shortcuts](lua/config/keymaps.lua) to open my Omarchy config, plugins and development folders. I keep [Neo-tree](lua/plugins/neo-tree.lua) at 35 columns and scroll long filenames horizontally. I also adjusted [completion](lua/plugins/blink.lua), [modifier labels](lua/plugins/which-key-labels.lua), [terminal transparency](lua/plugins/snacks-terminal-transparency.lua) and [highlight colours](lua/config/autocmds.lua).

## Trying the workspace manager

My setup uses LazyVim with the Neo-tree extra, Snacks and Yazi. Merge the two `workspaces.lua` files into their respective `lua/config/` and `lua/plugins/` folders. The optional `BufDelete` callback in [autocmds.lua](lua/config/autocmds.lua) returns to the dashboard after the last file closes. The other settings in that file are independent of sessions.

Session files under `stdpath("state")/workspaces` contain local paths and executable Vim commands. Keep them private and only load sessions you trust.

Run `./tests/run.sh` from this folder with Bash and Neovim (tested on 0.12.6). The [headless test](tests/workspaces.lua) uses temporary files and real Neovim sessions. It substitutes the plugin interfaces, so it doesn’t exercise the interactive pickers.
