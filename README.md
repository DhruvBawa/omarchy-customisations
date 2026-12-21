# Omarchy customisations

I keep my Omarchy customisations here to document how I’ve adapted my Linux system to suit my needs and preferences. Along the way, I’ve worked with C, C++, Python, Rust, Bash, Lua, JavaScript and QML.

I also use this project to put what I’ve learnt in my university modules into practice. In [Lessons](Lessons/), I’ve written about where those ideas came up again as I customised my desktop.

- [CP2106 · Orbital](Lessons/CP2106.md) — How building MindMesh influenced the way I handle keyboard shortcuts and background updates.
- [CS2103T · Software Engineering](Lessons/CS2103T.md) — How I use Git and regression tests to make my changes easier to understand and maintain.

## Customisations

- [Smart screenshot selection](native/slurp-smart-selection/) — I patched slurp so I can drag to capture a region or right-click to capture a window or monitor.
- [Vim-style navigation in Folio](native/folio-vim-navigation/) — I added `h`, `j`, `k` and `l` shortcuts to the grid, list and column views while keeping text fields editable.
- [Passive mode for OmarchyBuds](patches/omarchybuds/) — I changed the Bluetooth daemon to wait for my Galaxy Buds to connect so I can switch devices without it trying to reconnect.
- [Touchpad dragging in Exposé](patches/window-overview/) — I can lift my finger to reposition it mid-drag and drop a window by lifting over a workspace.
- [Clickable Herdr notifications](automation/herdr-notify/) — I can jump from a desktop alert to the agent pane that needs my attention.
- [Weekly checklists in Calcurse](native/calcurse-pretty/) — I grouped recurring tasks by weekday so I can see what I’ve finished until the checklist resets on Monday.
- [Network latency fallback](plugins/dhruv.network/) — I added a second ping target and a TCP fallback so the panel can still show a reading when a network filters ping requests.
- [Separate Codex usage in Agents](plugins/dhruv.agents/) — I split my personal and work sessions so I can check each account’s usage and limits in the same panel.
- [Chat notification focus](plugins/dhruv.notifications/) — Clicking a WhatsApp or Telegram notification opens the conversation and brings its window forward.
- [Workspace app icons](plugins/dhruv.workspaces/) — I keep all ten workspace numbers visible on each monitor and show an icon for every open window so I can find an app at a glance.
- [Lock screen dashboard](plugins/dhruv.lock/) — I added a clock, battery and network indicators, and an optional list of my next six Calcurse tasks.
- [Hyprland keybindings and gestures](hyprland/input/) — I use H and L to move between windows and workspaces, hold F10 to dictate and swipe up with three fingers to open Exposé.
- [Hyprland window rules](hyprland/windows/) — I centre Yazi and keep OmaCalc 20 pixels from the right edge, regardless of monitor width.
- [Hyprland appearance](hyprland/appearance/) — I use tighter gaps, rounded corners and a small change in opacity to distinguish the focused window without borders.
- [Power-aware refresh rate](hyprland/refresh-rate/) — I wrote a Bash watcher to switch my laptop display between 120 Hz on external power and 60 Hz on battery.
- [Terminal and shell](terminal/) — I switch Codex accounts from Bash and centre terminal popups below the bar on whichever monitor I’m using.
- [Google Calendar integration](automation/calendar-sync/) — I wrote a Python adapter so the Omarchy Calendar widget can reuse my Calcurse sign-in.
- [Media controls](patches/media-controls/) — I made the bar show playback state and added keyboard shortcuts to control music from a popup.
- [System-wide volume controls](automation/volume-all/) — I made the volume keys adjust both my laptop speakers and Bluetooth speaker, even when different apps use each output.
- [Voice dictation and microphone controls](automation/dictation/) — I hold F10 to dictate, watch the waveform and release to paste the transcript without sending it.
- [Live VSCodium themes](automation/codium-live-theme/) — I keep the file VSCodium watches in place so it can pick up new colours when I switch desktop themes.
- [Windows VM isolation](automation/windows-vm/) — I check the VM configuration before launch, restrict access to my local network and keep my clipboard, drives and microphone out of the RDP session.
- [Omaplug update checks](patches/omaplug/) — I can see when a plugin I’ve customised has an upstream update without including it in a bulk update.
- [Markdown notes and calculator](patches/notes/) — I turned a single scratchpad into a library of Markdown notes and embedded OmaCalc so I can work out a number without leaving the panel.
- [Click-to-open tray](patches/tray/) — I moved tray icons and widgets into a drawer that opens on click. Screentime and Omaplug use the tray’s position when opening their own panels.
- [Navbar Cat clock avoidance](patches/navbar-cat/) — I let the cat cross the clock without stopping over it or pacing back and forth when I leave my pointer there.
- [Spotlight menu shortcuts](patches/spotlight/) — I added ten searches that open Omarchy menus directly, so I can type `install editors` or `power options` and choose an action.
- [JBL Flip 6 volume fix](automation/jbl-volume/) — My speaker didn’t respond reliably to Bluetooth volume changes, so I configured PipeWire to adjust the volume in software for that speaker alone.
