-- Check the overrides against the animation curves shipped by Omarchy.
local dir = (arg[0]:match("^(.*)/") or ".") .. "/"
local curves, animations, settings = {}, {}, {}
hl = {
	curve = function(name) curves[name] = true end,
	get_config = function() return nil end,
	animation = function(spec) animations[spec.leaf] = spec end,
	config = function(config)
		for key, value in pairs(config) do settings[key] = value end
	end,
}

dofile("/usr/share/omarchy/default/hypr/looknfeel.lua")
local close = animations.windowsOut
settings = {}
dofile(dir .. "appearance.lua")

local general, decoration = settings.general, settings.decoration
assert(general.gaps_in == 3 and general.gaps_out == 6 and general.border_size == 0)
assert(general.layout == nil and decoration.blur == nil)
assert(decoration.active_opacity > decoration.inactive_opacity)
assert(decoration.fullscreen_opacity == 1 and decoration.rounding == 20)
assert(decoration.shadow.enabled and decoration.shadow.range == 24)

for _, leaf in ipairs({ "workspaces", "windowsIn" }) do
	local animation = animations[leaf]
	assert(animation.enabled and curves[animation.bezier], "Missing curve for " .. leaf)
end
assert(animations.workspaces.style == "slide" and animations.workspaces.speed == 4)
assert(animations.windowsIn.style == "popin 0%" and animations.windowsIn.speed == 7 / 1.5)
assert(animations.windowsOut == close, "Keep Omarchy's closing animation")
print("Passed appearance and animation checks")
