return {
  {
    "linux-cultist/venv-selector.nvim",
    opts = function(_, opts)
      opts.options = opts.options or {}
      opts.options.on_venv_activate_callback = function()
        local python = require("venv-selector").python()
        if python then
          vim.notify("Python environment: " .. python, vim.log.levels.INFO)
        end
      end
    end,
  },
  {
    "nvim-lualine/lualine.nvim",
    opts = function(_, opts)
      opts.sections = opts.sections or {}
      opts.sections.lualine_x = opts.sections.lualine_x or {}
      table.insert(opts.sections.lualine_x, 1, function()
        if vim.bo.filetype ~= "python" then
          return ""
        end
        local python = vim.b.venv_selector_last_python
        if not python then
          local ok, selector = pcall(require, "venv-selector")
          python = ok and selector.python() or nil
        end
        if not python then
          return ""
        end
        local env_dir = vim.fs.dirname(vim.fs.dirname(python))
        return "Python: " .. vim.fs.basename(vim.fs.dirname(env_dir)) .. "/" .. vim.fs.basename(env_dir)
      end)
    end,
  },
}
