-- Run through run.sh so the test never opens the user's registry.
local root = vim.fn.getcwd()
vim.opt.runtimepath:prepend(root)
for _, path in ipairs(vim.fn.glob("lua/*/*.lua", false, true)) do
  assert(loadfile(path))
end

local project = vim.fn.tempname() .. " sample"
vim.fn.mkdir(project, "p")
vim.env.XDG_STATE_HOME = project .. "/state"
assert(vim.fn.stdpath("state"):find(project, 1, true) == 1)
local ws = require("config.workspaces")
local function settle()
  assert(vim.wait(1000, function() return not ws.busy end))
end

-- Keep Neovim's real session commands and replace the plugin UI.
local trees = {}
package.loaded["neo-tree"] = { ensure_config = function() end }
package.loaded["neo-tree.sources.manager"] = {
  get_state = function(_, tab)
    trees[tab] = trees[tab] or {}
    return trees[tab]
  end,
}
package.loaded["neo-tree.command"] = { execute = function() end }
local dashboard = false
Snacks = { dashboard = function() dashboard = true end }
local opts = { dashboard = { preset = { keys = { { section = "session" } } } } }
require("plugins.workspaces")[2].opts(nil, opts)
local keys = opts.dashboard.preset.keys
assert(keys[1].key == "w" and keys[2].key == "W")

local original = vim.o.sessionoptions
ws.create(project, "Editing")
settle()
local first = assert(ws.active)
vim.fn.writefile({ "saved" }, "file.txt")
vim.cmd("edit file.txt")
vim.cmd("tabnew second.txt")
vim.api.nvim_buf_set_lines(0, 0, -1, false, { "unsaved" })
vim.ui.select = function(_, _, choose) choose("Cancel") end
ws.create(project, "Review")
assert(ws.active == first and vim.bo.modified and #ws.list() == 1)

vim.ui.select = function(_, _, choose) choose("Save") end
ws.create(project, "Review")
settle()
assert(ws.active and ws.active ~= first and #ws.list() == 2)
assert(vim.fn.readfile("second.txt")[1] == "unsaved")
ws.open(first)
settle()
assert(ws.active == first and vim.fn.tabpagenr("$") == 2)
assert(vim.fn.expand("%:t") == "second.txt" and vim.o.sessionoptions == original)
vim.ui.select = function(_, _, choose) choose("Delete") end
ws.delete()
settle()
assert(dashboard and not ws.active and #ws.list() == 1)
assert(vim.fn.filereadable("file.txt") == 1)
print("Workspace checks passed")
