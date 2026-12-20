-- Run Omarchy's binding helpers against a simulated Hyprland compositor.
local dir = (arg[0]:match("^(.*)/") or ".") .. "/"
package.path = "/usr/share/omarchy/?.lua;" .. package.path
-- Keep bind_hold away from the running compositor's hold markers.
local getenv = os.getenv
os.getenv = function(key)
	if key == "HYPRLAND_INSTANCE_SIGNATURE" or key == "XDG_RUNTIME_DIR" then return nil end
	return getenv(key)
end
local bindings, gestures, events, timers = {}, {}, {}, {}
local input
local function record(event)
	table.insert(events, event)
end

-- Hyprland dispatchers are opaque objects to Omarchy. Functions stand in
-- for them so the tests can trigger a shortcut without launching anything.
local function dispatcher(value)
	return function() record(value) end
end

hl = {
	dsp = { focus = dispatcher, send_key_state = dispatcher, exec_cmd = dispatcher, global = dispatcher },
	dispatch = function(action) action() end,
	exec_cmd = record,
	timer = function(callback, options)
		table.insert(timers, { callback = callback, options = options })
	end,
	bind = function(key, action, opts)
		local phase = opts.release and "up" or "down"
		bindings[key] = bindings[key] or {}
		assert(not bindings[key][phase], "duplicate binding: " .. key)
		bindings[key][phase] = { action = action, opts = opts }
	end,
	unbind = function(key) bindings[key] = nil end,
	config = function(config) input = config.input end,
	gesture = function(g)
		assert(g.fingers == 3 and not gestures[g.direction])
		gestures[g.direction] = g.action
	end,
}
require("default.hypr.helpers")
local function trigger(key, phase)
	local before = #events
	bindings[key][phase or "down"].action()
	assert(#events == before + 1, key)
	return events[#events]
end

o.bind("SUPER + M", "Minimise", "minimise")
dofile(dir .. "plugins.lua")
assert(trigger("SUPER + M"):find("expose.window-overview", 1, true))
bindings = {}
for _, key in ipairs({ "SUPER + ALT + L", "SUPER + CTRL + H", "SUPER + CTRL + L", "F10" }) do
	o.bind(key, "Existing binding", "existing")
end
o.dictation_installed = function() return false end
dofile(dir .. "bindings.lua")
assert(not bindings["SUPER + CTRL + X"])
bindings = {}
o.dictation_installed = function() return true end
for _, module in ipairs({ "bindings", "apps", "plugins", "gestures" }) do
	dofile(dir .. module .. ".lua")
end

events = {}
local down = trigger("ALT + HOME")
assert(down.key == "End" and down.state == "down" and down.mods == "")
assert(#timers == 1 and timers[1].options.timeout == 50 and timers[1].options.type == "oneshot")
timers[1].callback()
assert(#events == 2 and events[2].key == "End" and events[2].state == "up")

assert(trigger("F9").workspace == "previous" and trigger("code:248").workspace == "previous")
local before = #events
bindings.F10.up.action()
assert(#events == before and bindings.F10.up.opts.ignore_mods)
assert(trigger("F10") == "voxtype record start")
assert(trigger("F10", "up") == "voxtype record stop")
assert(trigger("SUPER + CTRL + X") == "omarchy-dictation toggle")
assert(trigger("SUPER + SHIFT + code:201") == "wtype -s 150 -k Menu")
assert(bindings["SUPER + P"].down.opts.locked)
assert(trigger("SUPER + ALT + L") == "omarchy-hyprland-workspace-layout-toggle")
assert(trigger("SUPER + CTRL + ALT + L") == "omarchy-system-lock")
assert(trigger("SUPER + H").direction == "l" and trigger("SUPER + L").direction == "r")
assert(trigger("SUPER + M"):find("expose.window-overview", 1, true))
assert(trigger("SUPER + SHIFT + B"):find("'Personal'", 1, true))
assert(trigger("SUPER + SHIFT + RETURN"):find("'Work'", 1, true))
assert(trigger("SUPER + SHIFT + ALT + B"):find("--private-window", 1, true))
assert(trigger("SUPER + SHIFT + O"):find("^md\\.obsidian\\.Obsidian$", 1, true))

assert(input.kb_options == "" and input.touchpad.drag_3fg == 0 and input.touchpad.natural_scroll)
for direction, expected in pairs({ left = "r+1", right = "r-1" }) do
	local before = #events
	gestures[direction]()
	assert(#events == before + 1 and events[#events].workspace == expected)
	local keys = direction == "left" and { "RIGHT", "L" } or { "LEFT", "H" }
	for _, key in ipairs(keys) do
		assert(trigger("SUPER + CTRL + " .. key).workspace == expected)
	end
end
gestures.up()
assert(events[#events] == "omarchy-shell expose open")
gestures.down()
assert(events[#events] == "omarchy-shell expose close")
print("Passed keyboard, timer, launcher and three-finger gesture checks")
