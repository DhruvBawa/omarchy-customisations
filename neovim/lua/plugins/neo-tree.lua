return {
  {
    "nvim-neo-tree/neo-tree.nvim",
    opts = {
      enable_cursor_hijack = false,
      -- Render full names without the width-limited container so they can scroll.
      renderers = {
        directory = {
          { "indent" },
          { "icon" },
          { "current_filter" },
          { "name" },
          { "symlink_target" },
          { "clipboard" },
          { "diagnostics", errors_only = true, hide_when_expanded = true },
          { "git_status", hide_when_expanded = true },
        },
        file = {
          { "indent" },
          { "icon" },
          { "name" },
          { "symlink_target" },
          { "clipboard" },
          { "bufnr" },
          { "modified" },
          { "diagnostics" },
          { "git_status" },
        },
      },
      filesystem = {
        follow_current_file = { enabled = true },
        bind_to_cwd = true,
      },
      window = {
        position = "left",
        width = 35,
        auto_expand_width = false,
        mappings = {
          ["e"] = "none",
          ["zh"] = function()
            vim.cmd("normal! zh")
          end,
          ["zl"] = function()
            vim.cmd("normal! zl")
          end,
          ["zH"] = function()
            vim.cmd("normal! zH")
          end,
          ["zL"] = function()
            vim.cmd("normal! zL")
          end,
        },
      },
    },
  },
}
