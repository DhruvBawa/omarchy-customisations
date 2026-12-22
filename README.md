# Omarchy customisations

I keep my Omarchy customisations here to document how I’ve adapted my Linux system to suit my needs and preferences. Along the way, I’ve worked with C, C++, Python, Rust, Bash, Lua, JavaScript and QML.

![My Omarchy desktop with Neovim and a terminal tiled below the workspace bar](assets/screenshots/desktop.png)

I also use this project to put what I’ve learnt in my university modules into practice. In [Lessons](Lessons/), I’ve written about where those ideas came up again as I customised my desktop.

- [CP2106 · Orbital](Lessons/CP2106.md) — How building MindMesh influenced the way I handle keyboard shortcuts and background updates.
- [CS2103T · Software Engineering](Lessons/CS2103T.md) — How I use Git and regression tests to make my changes easier to understand and maintain.

## About my setup

I run Omarchy on Arch Linux with Hyprland. I used Omarchy 4.6.1-1 as a reference when documenting these changes. Some settings depend on my hardware, like the [refresh rates supported by my laptop display](hyprland/refresh-rate/).

I also keep earlier and optional customisations here. For example, I now use Omarchy’s default volume keys, but I’ve kept my [script for adjusting all audio outputs together](automation/volume-all/).

## Customisations

### Navigation and screenshots

- [Smart screenshot selection](native/slurp-smart-selection/) — I patched slurp so I can drag to capture a region or right-click to capture a window or monitor. [Demo](assets/demos/smart-selection.gif)
- [Vim-style navigation in Folio](native/folio-vim-navigation/) — I added `h`, `j`, `k` and `l` shortcuts to the grid, list and column views while keeping text fields editable. [Demo](assets/demos/folio-navigation.gif)
- [Touchpad dragging in Exposé](patches/window-overview/) — I can lift my finger to reposition it mid-drag and drop a window by lifting over a workspace. [Demo](assets/demos/expose.gif)
- [Hyprland keybindings and gestures](hyprland/input/) — I use H and L to move between windows and workspaces, hold F10 to dictate and swipe up with three fingers to open Exposé.
- [Spotlight menu shortcuts](patches/spotlight/) — I added ten searches that open Omarchy menus directly, so I can type `install editors` or `power options` and choose an action. [Screenshot](assets/screenshots/spotlight.png)

### Desktop and window management

- [ChromaSpaces](https://github.com/DhruvBawa/omarchy-chromaspaces) — I turned my [workspace bar customisation](plugins/dhruv.workspaces/) into a standalone Omarchy plugin. It shows one icon per window in colours that follow the desktop theme.
- [Hyprland window rules](hyprland/windows/) — I centre Yazi and keep OmaCalc 20 pixels from the right edge, regardless of monitor width.
- [Hyprland appearance](hyprland/appearance/) — I use tighter gaps, rounded corners and a small change in opacity to distinguish the focused window without borders.
- [Power-aware refresh rate](hyprland/refresh-rate/) — I wrote a Bash watcher to switch my laptop display between 120 Hz on external power and 60 Hz on battery.
- [Lock screen dashboard](plugins/dhruv.lock/) — I added a clock, battery and network indicators, and an optional list of my next six Calcurse tasks. [Screenshot](assets/screenshots/lock-screen.png)
- [Click-to-open tray](patches/tray/) — I moved tray icons and widgets into a drawer that opens on click. Screentime and Omaplug use the tray’s position when opening their own panels. [Screenshot](assets/screenshots/tray.png)
- [Navbar Cat clock avoidance](patches/navbar-cat/) — I let the cat cross the clock without stopping over it or pacing back and forth when I leave my pointer there.

### Notes, tasks and notifications

- [Weekly checklists in Calcurse](native/calcurse-pretty/) — I grouped recurring tasks by weekday so I can see what I’ve finished until the checklist resets on Monday. [Screenshot](assets/screenshots/calcurse.png)
- [Google Calendar integration](automation/calendar-sync/) — I wrote a Python adapter so the Omarchy Calendar widget can reuse my Calcurse sign-in.
- [Markdown notes and calculator](patches/notes/) — I turned a single scratchpad into a library of Markdown notes and embedded OmaCalc so I can work out a number without leaving the panel. [Screenshot](assets/screenshots/notes.png)
- [Clickable Herdr notifications](automation/herdr-notify/) — I can jump from a desktop alert to the agent pane that needs my attention.
- [Chat notification focus](plugins/dhruv.notifications/) — Clicking a WhatsApp or Telegram notification opens the conversation and brings its window forward.

### Audio and dictation

- [Passive mode for OmarchyBuds](patches/omarchybuds/) — I changed the Bluetooth daemon to wait for my Galaxy Buds to connect so I can switch devices without it trying to reconnect.
- [Media controls](patches/media-controls/) — I made the bar show playback state and added keyboard shortcuts to control music from a popup.
- [System-wide volume controls](automation/volume-all/) — I made the volume keys adjust both my laptop speakers and Bluetooth speaker, even when different apps use each output.
- [JBL Flip 6 volume fix](automation/jbl-volume/) — My speaker didn’t respond reliably to Bluetooth volume changes, so I configured PipeWire to adjust the volume in software for that speaker alone.
- [Voice dictation and microphone controls](automation/dictation/) — I hold F10 to dictate, watch the waveform and release to paste the transcript without sending it.

### Neovim

- [Named workspaces](neovim/#named-workspaces) — I can keep different sets of tabs and splits for the same project and reopen them from the dashboard.
- [Development tools](neovim/#development-tools) — I select Python environments per project, configure Java and QML language servers and switch between Codex profiles.
- [Navigation and appearance](neovim/#navigation-and-appearance) — I added shortcuts to my Omarchy folders and made long filenames readable in a narrow Neo-tree sidebar.

### Development and system tools

- [Terminal and shell](terminal/) — I switch Codex accounts from Bash and centre terminal popups below the bar on whichever monitor I’m using.
- [Separate Codex usage in Agents](plugins/dhruv.agents/) — I split my personal and work sessions so I can check each account’s usage and limits in the same panel.
- [Live VSCodium themes](automation/codium-live-theme/) — I keep the file VSCodium watches in place so it can pick up new colours when I switch desktop themes.
- [Windows VM isolation](automation/windows-vm/) — I check the VM configuration before launch, restrict access to my local network and keep my clipboard, drives and microphone out of the RDP session.
- [Omaplug update checks](patches/omaplug/) — I can see when a plugin I’ve customised has an upstream update without including it in a bulk update.
- [Network latency fallback](plugins/dhruv.network/) — I added a second ping target and a TCP fallback so the panel can still show a reading when a network filters ping requests. [Screenshot](assets/screenshots/network.png)

## Acknowledgements

Thanks to the maintainers of Omarchy and the open-source projects I’ve customised. I’ve listed the [upstream projects, authors, revisions and licences](ATTRIBUTION.md) alongside my changes.

## Licence

I’ve released my original contributions under the [MIT licence](LICENSE). Third-party code and assets retain their original licences and copyright notices.
