-- Companion rule for the popup example. Load after Omarchy's defaults.
o.window("^org\\.omarchy\\.calendar-tui$", {
    float = true,
    size = { 900, 600 },
    workspace = "special:calendar silent",
})
