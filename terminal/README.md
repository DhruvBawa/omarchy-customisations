# Terminal and shell

## Positioning terminal popups

I wanted my calendar to open just below the clock, even when my monitors use different scales. [My Bash helper](omarchy-tui-popup) divides the focused monitor’s width by its scale, centres the window in that space and adds the monitor’s offset. It leaves 12 pixels below the area reserved for the bar.

The helper reuses a running terminal on the named special workspace. If I’ve quit the terminal while the workspace is still visible, it starts a new one without immediately hiding it.

The popup needs a matching Hyprland rule. I included [an example](calendar-example.lua) for [Calcurse](../native/calcurse-pretty/). With that rule loaded after Omarchy’s defaults and the launcher installed, I can run the following from this directory.

```bash
./omarchy-tui-popup calendar org.omarchy.calendar-tui "$HOME/.local/bin/calcurse-google"
```

## Bash, Kitty and tmux

- [Bash](bashrc.sh) — `codex-personal` and `codexwork` set `CODEX_HOME` for one command. These are the same two homes my [Agents widget](../plugins/dhruv.agents/) reads. I also load direnv when available.
- [Kitty](kitty.conf) — I added a cursor trail and disabled window alerts on terminal bells so an agent finishing a task doesn’t interrupt my current workspace.
- **tmux** — I enabled OSC 52 clipboard forwarding for copying from remote Neovim sessions. Omarchy 4.6.1 already includes that setting. My [popup-specific tmux shortcuts](../native/calcurse-pretty/popup-tmux.conf) live alongside Calcurse.

To use these snippets, source `bashrc.sh` after Omarchy’s Bash defaults and append the Kitty settings below the existing theme include.

## Tests

Run `python3 test.py -v` with Bash, jq and Kitty installed. The tests use temporary homes, simulated Hyprland responses and Kitty’s configuration parser.
