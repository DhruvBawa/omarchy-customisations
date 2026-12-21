# Click-to-open tray

I changed [Tray](io.github.tyrichards.tray/tray.patch) so I can move the pointer across the bar without opening the drawer. A click reveals the icons and widgets. Right-click opens the management panel.

<img src="../../assets/screenshots/tray.png" alt="Open tray drawer showing app icons and widgets below the bar" width="412">

When a widget moves into the drawer, the shell may only know where it’s installed. I read its manifest to find the QML file to load. When the widget opens its own panel, the drawer closes. I pass the tray’s position to [Screentime](rimuru.screentime/tray.patch) and [Omaplug](omaplug/tray.patch) so their panels stay anchored even after the button disappears.

Omaplug also recognises widgets stored inside tray entries and skips unlisted ones. Outside the tray, both plugins still anchor to their own buttons.

## Build and test

Run `./build.sh` on Omarchy with Git, jq, Node.js, Python 3 and Qt 6’s qmlformat and qmltestrunner. For an offline build using existing checkouts, run `./build.sh "$HOME/.config/omarchy/plugins"`. The Omaplug build includes my [update checks](../omaplug/).

The [handler tests](test.mjs) simulate clicks, drawer dismissal, popup positioning and nested widgets. The [offscreen Qt test](test_loader.py) loads a temporary widget when the shell has no component for it. The build also runs Screentime’s model tests and Omaplug’s nested widget and bulk update tests.

## Optional installation

Run `./install.sh io.github.tyrichards.tray`, `./install.sh rimuru.screentime` or `./install.sh omaplug` for the plugins you want. Each command copies one built plugin into an unused directory and leaves the bar layout unchanged. These copies have no Git metadata, so Omaplug treats them as local plugins.
