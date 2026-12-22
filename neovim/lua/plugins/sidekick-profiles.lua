return {
  {
    "folke/sidekick.nvim",
    opts = {
      cli = {
        tools = {
          codex = {
            env = { CODEX_HOME = vim.fn.expand("~/.codex") },
          },
          codexwork = {
            cmd = { "codex" },
            env = { CODEX_HOME = vim.fn.expand("~/.codex-work") },
            resume = { "resume" },
            continue = { "resume", "--last" },
            url = "https://github.com/openai/codex",
          },
        },
      },
    },
  },
}
