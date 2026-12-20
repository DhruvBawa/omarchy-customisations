-- Leave Yazi eligible for the shadow enabled in my appearance settings.
local yazi = "^org\\.omarchy\\.yazi$"
o.window("negative:" .. yazi, { no_shadow = true })

o.window(yazi, {
	float = true,
	size = { 900, 600 },
	center = true,
})

-- Keep the right margin fixed when the monitor width changes.
o.window("^omacalc$", {
	float = true,
	size = { 400, 568 },
	move = { "(monitor_w-window_w-20)", 46 },
	opacity = "0.80 override 0.80 override",
})
