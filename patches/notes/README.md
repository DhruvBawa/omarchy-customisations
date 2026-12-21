# Markdown notes and calculator

I wanted to keep several notes without copying text out of the bar’s scratchpad. I added a [note picker](notes.patch), automatic saving and a way to recover deleted notes. The panel remembers which file I had open.

My [Python helper](note-files.py) writes each note to a temporary file in the same directory, then replaces the original. If I keep typing during a save, the editor compares my current text with the saved copy and schedules another save.

I exposed [OmaCalc’s C++ backend](omacalc/SOURCE.md) to QML and adapted its keypad to fit the panel. The arithmetic comes from OmaCalc.

<img src="../../assets/screenshots/notes.png" alt="Notes panel with a sample note open and the embedded calculator showing 480" width="500">

| Shortcut | Action |
| --- | --- |
| Ctrl + N | Save the current note and create a new one |
| Ctrl + S | Save immediately |
| Ctrl + K | Switch between the note and calculator |
| Escape in the calculator | Return to the note |

Notes use the widget’s configured `dir`, which defaults to `~/.local/share/omarchy-notes`. To recover a deleted note, move its Markdown file from `.trash/` back into that directory under an unused name.

## Build and test

Run `./build.sh` on Omarchy with Git, jq, Python 3, Quickshell, Qt 6 development tools, Make and a C++17 compiler. For an offline build, run `./build.sh "$HOME/.config/omarchy/plugins/rdf.notes"` with a checkout containing the [pinned commit](upstream.json).

The [tests](tests/) use temporary notes and an offscreen calculator. They cover switching notes during autosave, rename collisions, recovery, interrupted writes, long notes and calculator shortcuts.

## Optional installation

Run `./install.sh` to install into an unused `rdf.notes` directory. The installer generates paths for the native module and Python helper. It leaves existing plugins and bar settings alone. Rebuild after incompatible Qt upgrades.
