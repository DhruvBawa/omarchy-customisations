vim.opt.relativenumber = true
vim.g.autoformat = true

-- Use the dedicated Python environment for Neovim's Python provider.
vim.g.python3_host_prog = vim.fn.stdpath("config") .. "/.venv/bin/python"

-- Use two-space indentation by default. Java is overridden in autocmds.lua.
vim.opt.shiftwidth = 2 -- Number of spaces for each step of indent
vim.opt.tabstop = 2 -- Number of spaces that a <Tab> in the file counts for
vim.opt.softtabstop = 2 -- Number of spaces that a <Tab> counts for while editing
vim.opt.expandtab = true -- Convert tabs to spaces
vim.opt.smartindent = true
vim.opt.autoindent = true
require("config.python_env").setup()
