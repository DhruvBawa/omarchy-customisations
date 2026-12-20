-- Optional integrations. Omit shortcuts already registered by a plugin installer.
o.rebind("SUPER + CTRL + M", "Toggle Better Media", { panel = "bibek.media" })
o.rebind("SUPER + SHIFT + C", "Toggle Calendar", { panel = "tmn73.calendar" })
o.rebind("SUPER + SPACE", "Spotlight", "omarchy-shell shell toggle io.github.maajix.spotlight '{}'")
o.rebind("SUPER + M", "Window overview", { panel = "expose.window-overview" })
o.rebind("SUPER + ALT + N", "Toggle Notes", "omarchy-shell rdf.notes toggle")

local display = o.shell_quote(os.getenv("HOME") .. "/.config/omarchy/plugins/im0001gt.screens/scripts/display-ctl")
o.rebind("SUPER + SLASH", "Monitor scaling up", display .. " scale up")
o.rebind("SUPER + ALT + SLASH", "Monitor scaling down", display .. " scale down")
