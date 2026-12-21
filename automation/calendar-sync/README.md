# Google Calendar integration

I’d already signed in to Google through [Calcurse](../../native/calcurse-pretty/). I wrote a [Python adapter](omarchy-calendar-gws) so the Omarchy Calendar widget could use the same sign-in. The widget supplies the sync logic and five-minute systemd timer.

The adapter translates Calcurse’s saved OAuth details into the format the Google Workspace CLI (`gws`) expects. When those details change, it replaces the profile file atomically and clears the old token cache. Otherwise, the next sync can reuse the cache.

## Privacy and setup

My current setup calls `gws` directly. This optional version uses a separate directory, `~/.config/gws-calcurse-calendar/`, to avoid replacing an existing profile. It stores a plaintext copy of the authorisation details with owner-only permissions. Treat that directory like the original Calcurse sign-in and keep it out of Git and shared backups.

1. Install [Omarchy Calendar](https://github.com/tmn73/omarchy-calendar) and `gws`. The adapter expects an existing Google sign-in at `~/.config/calcurse/caldav/oauth2_cred` with the calendar permissions you need.
2. Put the executable in a private location such as `~/.local/bin/calcurse-calendar-adapter`. It finds `gws` on PATH or in the user’s mise shims.
3. In `~/.config/omarchy/calendar-sync.json`, set `gwsPath` to the adapter’s absolute path. Start with `write` set to `false`. Restore the original `gwsPath` to switch back.

For event edits, the plugin requests an unmasked sign-in over a subprocess pipe. The adapter refuses that request on an interactive terminal. Never redirect that output to a log. Disabling the adapter leaves the separate profile on disk.

## Tests

Run `python3 -B test.py -v`. The tests use temporary homes, synthetic sign-ins and a fake CLI. When the plugin is installed, they also check its Python client against simulated calendar and token responses.
