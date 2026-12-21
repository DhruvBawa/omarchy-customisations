# Lock screen dashboard

I wanted to check the time, battery level and Wi-Fi signal without unlocking my laptop. I also added a side panel with up to six Calcurse tasks, their priorities and a count of the remaining tasks.

![Lock screen with a clock, battery and Wi-Fi indicators, and upcoming tasks](../../assets/screenshots/lock-screen.png)

*This preview uses sample data with `showPersonalDetails` enabled. I’ve disabled it by default in this repository.*

[LockStatus.qml](LockStatus.qml) reads battery state from UPower, checks the network every ten seconds and refreshes tasks once a minute using Calcurse’s read-only mode. The task panel hides when there isn’t room beside the password field.

**Privacy** — I’ve set `showPersonalDetails` to `false` in this copy. Changing it to `true` in `LockStatus.qml` before building displays the login name, Wi-Fi name and task titles to anyone who can see the locked screen. With it off, the widget skips Calcurse entirely.

## Build and test

```sh
./build.sh
node tests/status.mjs
./tests/preview.sh
```

I built this against Omarchy 4.6.1-1 using Git, jq and Omarchy’s plugin validator. The [patch](lock-view.patch) changes the wallpaper treatment, password field styling and layout. The build checks that Omarchy’s lock service and fingerprint model are unchanged.

The preview runs the display component offscreen in Quickshell with sample data. It never starts the lock service or asks for a password.

## Optional installation

Run `./install.sh` to copy the plugin to `~/.config/omarchy/plugins/dhruv.lock/`. It stops if that path already exists and leaves activation to you. Enabling `dhruv.lock` replaces the built-in lock service with this copy. Rebuild against the current Omarchy package after updates so the clone receives upstream authentication fixes.
