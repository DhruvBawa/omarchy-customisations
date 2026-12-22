return {
  {
    "mfussenegger/nvim-jdtls",
    opts = function(_, opts)
      -- Bypass the mise shim when the JDTLS launcher starts Java.
      local java = vim.fn.expand("~/.local/share/mise/installs/java/latest/bin/java")
      table.insert(opts.cmd, "--java-executable=" .. vim.fn.resolve(java))
    end,
  },
}
