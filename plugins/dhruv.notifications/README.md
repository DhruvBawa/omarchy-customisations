# Chat notification focus

I keep automatic window focus disabled so incoming messages don’t interrupt me. But when I clicked a WhatsApp or Telegram notification, the app could open the right chat and stay behind another window.

My [patch](chat-focus.patch) lets the app open the conversation, then asks Hyprland to focus its window after the notification closes. I look for the sender’s process ID first and fall back to the notification source.

Omarchy 4.6.1 also handles windows marked urgent. If that happens first, or I click another notification, the queued focus request steps aside.

## Build and test

```sh
./build.sh
node tests/activation.mjs
```

The build uses Git, jq and Omarchy’s plugin validator to assemble the service under `build/dhruv.notifications/`. The [tests](tests/activation.mjs) run functions from the patched QML with simulated windows and sender actions. They check focus order, missing windows, explicit commands and other apps without starting a notification daemon.

## Optional installation

Run `./install.sh` to copy the service to `~/.config/omarchy/plugins/dhruv.notifications/`. It stops if that directory already exists. Run `omarchy plugin enable dhruv.notifications` to switch to the clone. Enable `omarchy.notifications` to switch back.

The extra focus step applies to senders named `WhatsApp Desktop` and `Telegram Desktop`. It needs an open window it can match.
