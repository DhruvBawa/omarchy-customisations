# Live VSCodium themes

I wanted VSCodium to change colours with my desktop without having to reload the editor. Omarchy 4.6.1-1 already enables file watching, but it deletes and recreates the generated theme file on each switch. A watcher can lose track of the file when that happens.

My [theme-set hook](codium-live-theme) points the Omarchy extension at a separate file and writes new colours to it in place. It checks the JSON first and skips identical content. It also respects the VSCodium opt-out and leaves themes with their own `vscode.json` alone.

## Try it

Run `python3 test.py` here. The [tests](test.py) use a temporary home directory. One keeps the original file open across a simulated theme switch and reads the new colours through the same handle.

To use it with Omarchy’s generated VSCodium extension, run `omarchy hook install theme-set ./codium-live-theme` from this folder. This replaces any hook with the same name. Switch to a generated theme and reload VSCodium once so it reads the new extension path.

The first run that updates the extension saves its original manifest in `~/.local/state/omarchy/backups/codium-live-theme-package.json`. To revert, move `~/.config/omarchy/hooks/theme-set.d/codium-live-theme` out of the hooks directory, reapply a generated theme and reload the editor.
