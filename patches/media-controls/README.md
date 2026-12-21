# Media controls

I use [Better Media](bibek.media/controls.patch) to see whether music is playing without opening the panel. The bar shows the current state, while the popup button shows what clicking it will do. I read the playback state once when toggling so the command and on-screen feedback agree.

In [Player Widget](io.github.saikomantisu.playerwidget/controls.patch), I added commands to open and toggle the popup from a shortcut. With the popup focused, Left and Right change tracks, Space toggles playback and Escape closes it. I ignore repeated key events so holding Right doesn’t skip several songs.

Both patches work through the widgets’ existing media controls. They don’t require a Spotify account or include the OmaSpotify backend.

## Build and test

Run `./build.sh` on Omarchy with Git, jq, Qt 6’s qmlformat and Node.js. It fetches the revisions listed in each `upstream.json`, applies the patches and validates both plugins. For an offline build using existing Git checkouts, run `./build.sh "$HOME/.config/omarchy/plugins"`.

Run `node test.mjs` to repeat the [tests](test.mjs) against the built files with simulated players and key events.

## Optional installation

Run `./install.sh bibek.media` or `./install.sh io.github.saikomantisu.playerwidget` to copy one plugin. The installer leaves existing plugins and shell settings untouched.

With Player Widget enabled in the bar, run `omarchy-shell io.github.saikomantisu.playerwidget toggle` to toggle its popup. My [current shortcut](../../hyprland/input/plugins.lua) opens Better Media instead.
