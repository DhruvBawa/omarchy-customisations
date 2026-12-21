# Upstream projects

These are the projects I’ve customised on my machine. The revisions below identify the source I worked from. This index covers planned additions as well as published code.

| Project | Local changes | Upstream baseline | Licence |
| --- | --- | --- | --- |
| [Omarchy](https://github.com/omacom/omarchy) | [Network latency fallback](plugins/dhruv.network/), [separate Codex usage](plugins/dhruv.agents/), [chat notification focus](plugins/dhruv.notifications/), [workspace app icons](plugins/dhruv.workspaces/), [lock screen dashboard](plugins/dhruv.lock/), [Hyprland keybindings and gestures](hyprland/input/), [window rules](hyprland/windows/), [appearance](hyprland/appearance/), [power-aware refresh rate](hyprland/refresh-rate/), [terminal and shell](terminal/), [system-wide volume controls](automation/volume-all/), [dictation](automation/dictation/) [live VSCodium themes](automation/codium-live-theme/) and [Windows VM isolation](automation/windows-vm/) | Installed package 4.6.1-1 | MIT |
| [Voxtype](https://voxtype.io) | [Paste output and compact waveform](automation/dictation/) | voxtype-bin 1.3.2-1 | MIT |
| [slurp](https://github.com/emersion/slurp) | Right-click window selection and accidental-click handling | [fc921b6](https://github.com/emersion/slurp/commit/fc921b603ee02afff42aba9eb073e82fab900048) | MIT · © 2018 emersion |
| [Folio](https://github.com/omacom/folio) | [Vim-style file navigation and keyboard tests](native/folio-vim-navigation/) | [e759cc9](https://github.com/omacom/folio/commit/e759cc99ce18edfa1c59a0c206d8f160019fb20c) | MIT · © 2026 David Heinemeier Hansson |
| [Calcurse](https://github.com/lfos/calcurse) | [Task groups, weekly checklists and popup shortcuts](native/calcurse-pretty/) | [68cab14](https://github.com/lfos/calcurse/commit/68cab1481452a5735c776cf0df9a8d4fab0af3fa) | BSD-2-Clause · © 2004–2023 calcurse Development Team |
| [Omarchy Calendar](https://github.com/tmn73/omarchy-calendar) | [Calcurse sign-in adapter](automation/calendar-sync/) | [6d6c22f](https://github.com/tmn73/omarchy-calendar/commit/6d6c22fa24674f636781528e98f400b33ead0797) | MIT · © 2026 tmn73 and Omarchy contributors |
| [OmarchyBuds](https://github.com/jzuijlek/omarchy-buds) | [Passive Bluetooth connection mode for the Galaxy Buds daemon](patches/omarchybuds/) | [27e66c0](https://github.com/jzuijlek/omarchy-buds/commit/27e66c0afbfa9bb9d4bea406fc642f2fc50190e1) | MIT · © 2026 Jonathan van Zuijlekom |
| [Exposé](https://github.com/kristofferR/omarchy-expose) | [Touchpad dragging and workspace ordering](patches/window-overview/) | [54fa498](https://github.com/kristofferR/omarchy-expose/commit/54fa49816dafd676fb053f5f5343bf4847637830) | MIT · © 2026 Harel Malka and kristofferR |
| [Better Media](https://github.com/BibekBhusal0/omarchy-better-media) | [Playback state and feedback](patches/media-controls/bibek.media/) | [7961cdc](https://github.com/BibekBhusal0/omarchy-better-media/commit/7961cdcac344257f07452d83e002c56871919c70) | MIT · © 2026 Bibek Bhusal |
| [Player Widget](https://github.com/Saikomantisu/omarchy-playerwidget) | [Popup commands and keyboard controls](patches/media-controls/io.github.saikomantisu.playerwidget/) | [daf19dd](https://github.com/Saikomantisu/omarchy-playerwidget/commit/daf19ddd87cb610b1ae82c4c0827649f2060fde2) | MIT · © 2026 Saikomantisu |
| [Omaplug](https://github.com/fross100/omaplug) | [Update checks for customised plugins](patches/omaplug/) | [48c119d](https://github.com/fross100/omaplug/commit/48c119d09680ab723484a21fe635a23fcdf2858e) | MIT · © 2026 Fross |
| [Omarchy Notes](https://github.com/Robindfuller/omarchy-notes) | [Markdown note library and calculator integration](patches/notes/) | [21835eb](https://github.com/Robindfuller/omarchy-notes/commit/21835eb0ca1a477695dd8662f2ec2eaccb1312ee) | MIT · © 2026 Robin Fuller |
| [OmaCalc](https://github.com/omacom/omacalc) | [Embedded calculator and QML plugin](patches/notes/omacalc/) | [573d710](https://github.com/omacom/omacalc/commit/573d7106f5c6c0225864eb8634ae37ddcb657f63) | MIT · © 2026 David Heinemeier Hansson |

The Omarchy package version is a comparison point. Individual plugins may have been cloned from earlier releases. The licences above apply to the respective upstream projects.

Omarchy’s notification engine began as [Omapager](https://github.com/omacom/omapager), © 2026 Neil Jagdish Patel, licensed under MIT.
