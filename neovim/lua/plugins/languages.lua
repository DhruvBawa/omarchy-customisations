return {
  {
    "neovim/nvim-lspconfig",
    opts = {
      servers = {
        qmlls = {
          -- Use the system Qt build; Mason's binary needs unavailable libraries.
          mason = false,
          cmd = { "/usr/lib/qt6/bin/qmlls" },
          root_markers = { ".qmlls.ini", "CMakeLists.txt", ".git" },
        },
      },
    },
  },
  {
    "mfussenegger/nvim-lint",
    opts = {
      linters_by_ft = {
        yaml = { "yamllint" },
      },
    },
  },
  {
    "mason-org/mason.nvim",
    opts = {
      ensure_installed = { "yamllint" },
    },
  },
}
