local function bind_volume(key, description, action)
	o.rebind(key, description, "omarchy-volume-all " .. action, {
		locked = true,
		repeating = action ~= "mute-toggle",
	})
end

bind_volume("XF86AudioRaiseVolume", "Volume up", "raise")
bind_volume("XF86AudioLowerVolume", "Volume down", "lower")
bind_volume("XF86AudioMute", "Mute", "mute-toggle")
bind_volume("ALT + XF86AudioRaiseVolume", "Volume up precise", "+1")
bind_volume("ALT + XF86AudioLowerVolume", "Volume down precise", "-1")
