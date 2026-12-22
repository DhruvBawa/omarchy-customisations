return {
  { "folke/persistence.nvim", enabled = false },
  {
    "folke/snacks.nvim",
    opts = function(_, opts)
      opts.dashboard.preset.header = [[
███╗   ██╗                   ██╗   ██╗ ██╗
████╗  ██║                   ██║   ██║ ╚═╝
██╔██╗ ██║  █████╗   █████╗  ██║   ██║ ██╗ ███╗███╗
██║╚██╗██║ ██╔══██╗ ██╔══██╗ ██║   ██║ ██║ ██╔██╔██╗
██║ ╚████║ ███████║ ██║  ██║ ╚██╗ ██╔╝ ██║ ██║██║██║
██║  ╚███║ ██╔════╝ ██║  ██║  ╚██╗██║  ██║ ██║██║██║
██║   ╚██║ ╚██████╗ ╚█████╔╝   ╚███╔╝  ██║ ██║██║██║
╚═╝    ╚═╝  ╚═════╝  ╚════╝     ╚══╝   ╚═╝ ╚═╝╚═╝╚═╝
]]
      -- Center the whole logo, keeping every row on the same character grid.
      local header_lines = vim.split(vim.trim(opts.dashboard.preset.header), "\n", { plain = true })
      local header_width = 0
      for _, line in ipairs(header_lines) do
        header_width = math.max(header_width, vim.fn.strdisplaywidth(line))
      end
      for i, line in ipairs(header_lines) do
        header_lines[i] = line .. string.rep(" ", header_width - vim.fn.strdisplaywidth(line))
      end
      opts.dashboard.preset.header = table.concat(header_lines, "\n")
      local keys = opts.dashboard.preset.keys
      for i = #keys, 1, -1 do
        if keys[i].section == "session" or keys[i].desc == "Restore Session" then
          table.remove(keys, i)
          table.insert(keys, i, {
            icon = " ",
            key = "W",
            desc = "New Workspace",
            action = function()
              require("config.workspaces").new()
            end,
          })
          table.insert(keys, i, {
            icon = " ",
            key = "w",
            desc = "Workspaces",
            action = function()
              require("config.workspaces").pick()
            end,
          })
        end
      end
      require("config.workspaces").setup()
    end,
    keys = {
      {
        "<leader>qs",
        function()
          require("config.workspaces").leave(true)
        end,
        desc = "Save All and Leave Workspace",
      },
      {
        "<leader>ql",
        function()
          require("config.workspaces").leave(false)
        end,
        desc = "Leave Workspace (Discard Edits)",
      },
      {
        "<leader>qw",
        function()
          require("config.workspaces").pick()
        end,
        desc = "Workspaces",
      },
      {
        "<leader>qW",
        function()
          require("config.workspaces").new()
        end,
        desc = "New Workspace",
      },
      {
        "<leader>qD",
        function()
          require("config.workspaces").delete()
        end,
        desc = "Delete Active Workspace",
      },
    },
  },
}
