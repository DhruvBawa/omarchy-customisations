# Workspace app icons

I used to switch between workspaces just to find a window. Now I keep all ten slots visible on each monitor, with an icon for each window beside its workspace number. Hovering shows the app names. On a vertical bar, I keep the labels compact and use the tooltip for details.

[My icon lookup](WorkspaceApps.js) checks the window class, initial class and Wayland app ID. I normalise them and try exact matches first so a generic class like `kitty-extra` doesn’t hide a more specific app ID.

Omarchy assigns ten workspace IDs per monitor. On the second monitor, IDs 11–20 appear as `1` through `9` and `0`. [My patch](workspace-icons.patch) keeps empty slots visible and leaves visiting workspaces after the ten local ones. It retains Omarchy’s scrolling and layout controls.

I published [ChromaSpaces](https://github.com/DhruvBawa/omarchy-chromaspaces) as a standalone plugin with a compact mode for crowded bars. The instructions below are for my original `dhruv.workspaces` patch.

## Build and test

```sh
./build.sh
node tests/workspaces.mjs
```

The build uses Git, jq and Omarchy’s plugin validator. I tested against Omarchy 4.6.1-1. The [tests](tests/workspaces.mjs) simulate monitors, visiting workspaces and window identities without switching desktops.

## Optional installation

The horizontal bar uses JetBrainsMono Nerd Font. Run `./install.sh` to copy the widget into `~/.config/omarchy/plugins/dhruv.workspaces/`. It stops if that directory exists. Run `omarchy plugin enable dhruv.workspaces` to switch to the clone. Enable `omarchy.workspaces` to switch back.
