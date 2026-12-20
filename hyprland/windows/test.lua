-- Capture the rules Omarchy would register without opening any windows.
local dir = (arg[0]:match("^(.*)/") or ".") .. "/"
package.path = "/usr/share/omarchy/?.lua;" .. package.path
local rules = {}
hl = {
	window_rule = function(rule)
		local class = rule.match.class
		assert(not rules[class], "Duplicate rule for " .. class)
		rules[class] = rule
	end,
}
require("default.hypr.helpers")
dofile(dir .. "rules.lua")

local class = "^org\\.omarchy\\.yazi$"
local yazi = assert(rules[class])
assert(yazi.float and yazi.center)
assert(yazi.size[1] == 900 and yazi.size[2] == 600)
assert(rules["negative:" .. class].no_shadow and not yazi.no_shadow)

local calc = assert(rules["^omacalc$"])
assert(calc.float and calc.size[1] == 400 and calc.size[2] == 568)
assert(calc.opacity == "0.80 override 0.80 override")
assert(calc.move[2] == 46)

-- Check the right edge for several logical monitor widths.
local margin = assert(calc.move[1]:match("^%(monitor_w%-window_w%-(%d+)%)$"))
for _, width in ipairs({ 1280, 1920, 2560 }) do
	local left = width - calc.size[1] - tonumber(margin)
	assert(left >= 0 and left + calc.size[1] == width - 20)
end
print("Passed Yazi, shadow exclusion and OmaCalc placement checks")
