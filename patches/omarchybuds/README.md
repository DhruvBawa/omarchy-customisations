# Passive mode for OmarchyBuds

When I switch my Galaxy Buds to another device, I want them to stay there. I added `--passive` to the Rust daemon so I can keep the Omarchy panel running without asking BlueZ to reconnect my earbuds.

## How it works

The daemon checks the Bluetooth connection every 1.5 seconds. Once the Buds are connected, it opens Samsung’s separate control channel for battery updates and listening modes. If the Buds disconnect while that channel is opening, the daemon returns to waiting.

I also changed the status reporting. The audio connection can survive a control channel failure, so the panel marks the control link as disconnected when that session ends.

The [patch](passive-mode.patch) enables passive mode in the systemd user service. Running the daemon without the flag retains automatic connection attempts. Other Bluetooth clients can still initiate a connection.

## Build and test

On Arch Linux, install `base-devel`, `git`, `jq`, `rust`, `dbus` and `pkgconf`. The optional simulation also uses `python-dbus` and `python-gobject`. Run from this directory.

```bash
./build.sh
python3 test-passive.py
```

The build applies the patch to the [pinned upstream commit](upstream.json), builds both binaries with Cargo’s lockfile and runs the upstream tests. To use a local checkout, pass its absolute path to `./build.sh`. Cargo still needs the dependencies cached for an offline build.

The simulation runs the built daemon on a private D-Bus. It reports a brief connection, then disconnects before the control channel opens. The test checks that the daemon resumes polling without calling BlueZ’s `Connect` method. It does not require earbuds.

## Optional installation

For a fresh installation, run `./install.sh`. It installs `galaxybudsd` and `galaxybudsctl` in `~/.local/bin` and the user service in `${XDG_CONFIG_HOME:-$HOME/.config}/systemd/user`. It refuses to overwrite existing files. The [OmarchyBuds panel](https://github.com/jzuijlek/omarchy-buds) is separate.

With BlueZ running and the Buds paired, start the service with `systemctl --user daemon-reload` followed by `systemctl --user enable --now galaxybudsd.service`.

To uninstall, run `systemctl --user disable --now galaxybudsd.service`, remove the three installed files and run `systemctl --user daemon-reload`.

Upstream OmarchyBuds is [MIT licensed](LICENSE), © 2026 Jonathan van Zuijlekom.
