-- Set omarchy_default_gestures = false before loading default.hypr.omarchy.
hl.config({
	input = {
		kb_options = "",
		touchpad = {
			natural_scroll = true,
			clickfinger_behavior = true,
			scroll_factor = 0.4,
			disable_while_typing = true,
			drag_3fg = 0, -- Reserve three fingers for swipes.
		},
	},
})

-- Match the workspace shortcuts, including empty workspaces.
local function swipe(direction, action)
	hl.gesture({ fingers = 3, direction = direction, action = action })
end

swipe("left", function()
	hl.dispatch(hl.dsp.focus({ workspace = "r+1" }))
end)
swipe("right", function()
	hl.dispatch(hl.dsp.focus({ workspace = "r-1" }))
end)
swipe("up", function()
	hl.exec_cmd("omarchy-shell expose open")
end)
swipe("down", function()
	hl.exec_cmd("omarchy-shell expose close")
end)
