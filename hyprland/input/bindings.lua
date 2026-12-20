-- Treat Alt+Home as End in the focused application.
local function send_end_key()
	hl.dispatch(hl.dsp.send_key_state({ mods = "", key = "End", state = "down" }))

	hl.timer(function()
		hl.dispatch(hl.dsp.send_key_state({ mods = "", key = "End", state = "up" }))
	end, { timeout = 50, type = "oneshot" })
end

o.bind("ALT + HOME", "Move cursor to end of line", send_end_key)

-- My laptop sends code 248 instead of F9 when Fn Lock is off.
o.rebind("code:248", "Former workspace", hl.dsp.focus({ workspace = "previous" }))
o.rebind("F9", "Former workspace", hl.dsp.focus({ workspace = "previous" }))

-- A modifier change during dictation must not suppress the release.
hl.unbind("F10")
o.bind_hold("F10", "Start dictation (push-to-talk)", "voxtype record start",
	"Stop dictation (push-to-talk)", "voxtype record stop")
if o.dictation_installed and o.dictation_installed() then
	o.rebind("SUPER + CTRL + X", "Toggle dictation", "omarchy-dictation toggle")
end

-- Wait for the Copilot key's synthetic Super and Shift modifiers to clear.
o.rebind("SUPER + SHIFT + code:201", "Open context menu", "wtype -s 150 -k Menu")

o.rebind("SUPER + H", "Focus on left window", hl.dsp.focus({ direction = "l" }))
o.rebind("SUPER + L", "Focus on right window", hl.dsp.focus({ direction = "r" }))
for _, key in ipairs({ "LEFT", "H" }) do
	o.rebind("SUPER + CTRL + " .. key, "Previous workspace", hl.dsp.focus({ workspace = "r-1" }))
end
for _, key in ipairs({ "RIGHT", "L" }) do
	o.rebind("SUPER + CTRL + " .. key, "Next workspace", hl.dsp.focus({ workspace = "r+1" }))
end

-- Keep the commands displaced by H and L accessible.
o.rebind("SUPER + ALT + H", "Hardware menu", { menu = "hardware" })
o.rebind("SUPER + CTRL + ALT + L", "Lock system", "omarchy-system-lock")
o.rebind("SUPER + ALT + L", "Toggle workspace layout", "omarchy-hyprland-workspace-layout-toggle")
o.rebind("SUPER + P", "Play/pause media", "omarchy-shell media playPause", { locked = true })

hl.unbind("SUPER + CTRL + K") -- Herdr shortcuts
hl.unbind("SUPER + SHIFT + SPACE") -- Hide the bar
