# Weekly checklists in Calcurse

I wanted to tick off recurring tasks without losing sight of what I’d done that week. I [patched Calcurse](task-groups.patch) to keep checked items under their weekday, even when I hide other completed tasks. Local tasks come first, followed by my weekly checklist and Google Tasks.

![Calcurse showing sample weekly tasks grouped by weekday alongside the calendar](../../assets/screenshots/calcurse.png)

[My Python script](bin/calcurse-weekly-tasks) checks the ISO week on startup, after a save and when a [systemd timer](systemd/calcurse-weekly-tasks-reset.timer) runs on Monday. It uses stable task IDs so renaming a task keeps its check mark. It backs up the previous list before replacing it and keeps five backups.

## Keyboard shortcuts

In my [tmux popup](popup-tmux.conf), `t` adds a weekly task and `q` hides Hyprland’s `calendar` special workspace. Both keys type normally when the English `Q Quit` hint disappears. Calcurse’s patched defaults use `T` or `!` to check a task and `Ctrl+h` / `Ctrl+l` to change days. Existing key files take precedence.

## Build and test

On Arch Linux I use Git, jq, GCC, pkgconf, ncurses, Python 3 and tmux. The build fetches [Calcurse 4.8.2](upstream.json) into a temporary checkout. Pass an absolute path to a local Git checkout to build offline.

```sh
./build.sh
python3 test.py -v
```

The tests use temporary homes, sample tasks, a private tmux server and a fake CalDAV command.

## Optional setup

Back up your Calcurse data first. This setup uses XDG directories and expects the popup to run in a Hyprland special workspace named `calendar`. Outside that workspace, run `./build/calcurse-pretty` directly.

1. Run `./install.sh`. It checks for existing destinations before copying the binary, launcher, helpers, save hook, timer units and [sample tasks](weekly-tasks.example.json).
2. Edit `~/.config/calcurse/weekly-tasks.json` before launching. Use a unique ID and a weekday from 1 (Monday) to 7 (Sunday). Removing a definition leaves the existing entry in Calcurse.
3. Run `systemctl --user daemon-reload` and `systemctl --user enable --now calcurse-weekly-tasks-reset.timer` to enable the Monday reset.
4. Launch `~/.local/bin/calcurse-google`. Despite its name, the launcher works offline.

The [sync](bin/calcurse-google-sync) and [login](bin/calcurse-google-login) helpers are optional and excluded from the installer. The launcher and save hook run sync if it’s already installed in `~/.local/bin`. They require a separately configured `calcurse-caldav` for Google Calendar. The login helper uses its legacy `--authcode` option, which can expose the temporary code in process listings. Google Tasks grouping only formats existing `[Google/…]` entries.
