# Clickable Herdr notifications

When several agents are running, I want to click a notification and go straight to the pane that sent it. My Python service saves the workspace, tab and pane IDs with each alert.

The service checks Herdr’s default local session every 0.75 seconds. It alerts me when an agent becomes blocked and [waits 1.5 seconds](../../Lessons/CP2106.md#handling-rapid-updates) before reporting completion. If the agent resumes work, it cancels the pending alert.

If the agent has exited, clicking the alert tries the original tab. If no attached terminal is found, the helper opens Herdr in Kitty. Named and remote sessions aren’t supported.

## Test

Run from this directory with Python 3. The [tests](tests/test_herdr_notify.py) simulate agent activity and notification clicks without opening windows or sending alerts.

```bash
python3 -B -m unittest discover -s tests -v
systemd-analyze --user verify ./herdr-notify.service
```

## Install

The helper expects Omarchy with clickable notifications, Hyprland, systemd, Kitty and Herdr at `/usr/bin/herdr`. It uses the Python standard library.

```bash
./install.sh
systemctl --user daemon-reload
systemctl --user enable --now herdr-notify.service
```

The installer refuses to overwrite existing files. If you see duplicate alerts, set `delivery = "off"` under `[ui.toast]` in `~/.config/herdr/config.toml` and run `herdr server reload-config`. Check logs with `journalctl --user -u herdr-notify.service`.

## Remove

Run `systemctl --user disable --now herdr-notify.service`. Remove `~/.local/lib/herdr-notify/herdr_notify.py` and `herdr-notify.service` from your user systemd directory, then run `systemctl --user daemon-reload`. Restore your previous Herdr toast setting if you changed it.
