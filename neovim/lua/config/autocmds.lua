-- Drac's generated Aether palette gives selections and LSP references a light
-- background without a contrasting foreground, making highlighted text vanish.
local highlight_group = vim.api.nvim_create_augroup("aether_readable_highlights", { clear = true })

local function fix_aether_highlights()
	if vim.g.colors_name ~= "aether" then
		return
	end

	vim.api.nvim_set_hl(0, "Visual", { bg = "#f2f4f8", fg = "#101428" })
	vim.api.nvim_set_hl(0, "VisualNOS", { bg = "#f2f4f8", fg = "#101428" })
	-- Aether colors Python's word operators like plain text by default.
	vim.api.nvim_set_hl(0, "@keyword.operator.python", { link = "@keyword" })

	for _, name in ipairs({ "LspReferenceText", "LspReferenceRead", "LspReferenceWrite", "LspReferenceTarget" }) do
		vim.api.nvim_set_hl(0, name, { bg = "#24324f" })
	end
end

vim.api.nvim_create_autocmd("ColorScheme", {
	group = highlight_group,
	callback = fix_aether_highlights,
})

fix_aether_highlights()

-- Return to the home page after deleting the last file buffer.
local dashboard_pending = false
vim.api.nvim_create_autocmd("BufDelete", {
	group = vim.api.nvim_create_augroup("dashboard_after_last_file", { clear = true }),
	callback = function(event)
		if dashboard_pending or require("config.workspaces").busy or vim.bo[event.buf].buftype ~= "" then
			return
		end
		dashboard_pending = true
		vim.schedule(function()
			dashboard_pending = false
			if require("config.workspaces").busy or vim.v.exiting ~= vim.NIL or vim.bo.filetype == "snacks_dashboard" then
				return
			end
			for _, buf in ipairs(vim.api.nvim_list_bufs()) do
				if vim.bo[buf].buflisted then
					if vim.bo[buf].buftype ~= "" or vim.bo[buf].modified or vim.api.nvim_buf_get_name(buf) ~= "" then
						return
					end
				end
			end
			-- Keep a normal window available even when Neo-tree is the only window.
			if vim.bo.filetype == "neo-tree" and #vim.api.nvim_tabpage_list_wins(0) == 1 then
				vim.cmd("enew")
			end
			if package.loaded["neo-tree.command"] then
				require("neo-tree.command").execute({ action = "close" })
			end
			if vim.bo.filetype ~= "snacks_dashboard" then
				Snacks.dashboard({ win = vim.api.nvim_get_current_win() })
			end
		end)
	end,
})

-- Follow CS2103T's four-space indentation requirement for Java only.
vim.api.nvim_create_autocmd("FileType", {
	pattern = "java",
	callback = function()
		vim.opt_local.shiftwidth = 4
		vim.opt_local.tabstop = 4
		vim.opt_local.softtabstop = 4
		vim.opt_local.expandtab = true
	end,
})

-- Let terminal buffers use the same transparent background as the editor.
-- The indexed flags make NONE inherit the host terminal's default colors.
local terminal_highlight_group = vim.api.nvim_create_augroup("transparent_terminal", { clear = true })
local terminal_normal = "TerminalTransparentNormal"

local function set_terminal_highlight()
	vim.api.nvim_set_hl(0, terminal_normal, {
		fg = "NONE",
		bg = "NONE",
		fg_indexed = true,
		bg_indexed = true,
	})
end

local function apply_terminal_highlight()
	if vim.bo.buftype ~= "terminal" then
		return
	end

	local winhighlight = vim.wo.winhighlight
	if not winhighlight:find("Normal:TerminalTransparentNormal", 1, true) then
		vim.wo.winhighlight = winhighlight .. (winhighlight == "" and "" or ",") .. "Normal:" .. terminal_normal
	end
end

vim.api.nvim_create_autocmd("ColorScheme", {
	group = terminal_highlight_group,
	callback = set_terminal_highlight,
})
vim.api.nvim_create_autocmd({ "TermOpen", "BufWinEnter" }, {
	group = terminal_highlight_group,
	callback = apply_terminal_highlight,
})

set_terminal_highlight()

-- Install a package into the Python environment selected for the current project.
vim.api.nvim_create_user_command("InstallPackage", function(args)
	local python = require("venv-selector").python()
	if not python then
		local file_dir = vim.fn.expand("%:p:h")
		for _, venv_dir in ipairs(vim.fs.find({ ".venv", "venv" }, {
			path = file_dir,
			upward = true,
			type = "directory",
		})) do
			local candidate = venv_dir .. "/bin/python"
			if vim.fn.executable(candidate) == 1 then
				python = candidate
				require("venv-selector").activate_from_path(python, "venv")
				break
			end
		end
	end
	if not python or vim.fn.executable(python) ~= 1 then
		vim.notify("No project Python environment found; create one with uv venv", vim.log.levels.ERROR)
		return
	end

	vim.system({ "uv", "pip", "install", "--python", python, args.args }, { text = true }, function(result)
		vim.schedule(function()
			if result.code == 0 then
				require("venv-selector").restart_lsp_servers()
				vim.notify("Installed " .. args.args)
			else
				vim.notify(result.stderr or "Package installation failed", vim.log.levels.ERROR)
			end
		end)
	end)
end, { nargs = 1, desc = "Install a package into the selected Python environment" })
