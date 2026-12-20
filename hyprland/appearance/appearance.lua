hl.config({
	general = {
		gaps_in = 3,
		gaps_out = 6,
		border_size = 0,
	},
	decoration = {
		rounding = 20,
		active_opacity = 0.96,
		inactive_opacity = 0.93,
		fullscreen_opacity = 1.0,

		-- The window rules restrict this shadow to the floating Yazi terminal.
		shadow = {
			enabled = true,
			range = 24,
			render_power = 2,
			color = "rgba(000000bb)",
		},
	},
})

-- Omarchy defines easeOutQuint before loading personal settings.
hl.animation({
	leaf = "workspaces",
	enabled = true,
	speed = 4,
	bezier = "easeOutQuint",
	style = "slide",
})

-- Grow from the centre instead of starting at 87% of the final size.
hl.animation({
	leaf = "windowsIn",
	enabled = true,
	speed = 7 / 1.5,
	bezier = "easeOutQuint",
	style = "popin 0%",
})
