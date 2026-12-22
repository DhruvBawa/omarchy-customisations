vim.keymap.set("n", "<C-[>", "<C-w>h", { desc = "Go to Left Window", remap = true })
vim.keymap.set("n", "<C-]>", "<C-w>l", { desc = "Go to Right Window", remap = true })

vim.keymap.set("n", "{", "<cmd>bprevious<cr>", { desc = "Prev Buffer" })
vim.keymap.set("n", "}", "<cmd>bnext<cr>", { desc = "Next Buffer" })

-- Mirror the permanent Yazi folder shortcuts under LazyVim's file/find prefix.
local function open_folder(path)
  return function()
    require("neo-tree.command").execute({ dir = vim.fn.expand(path), source = "filesystem", position = "left" })
  end
end

vim.keymap.set("n", "<leader>fm", open_folder("~/.config/omarchy"), { desc = "Go to Omarchy" })
vim.keymap.set("n", "<leader>fP", open_folder("~/.config/omarchy/plugins"), { desc = "Go to Omarchy Plugins" })
vim.keymap.set("n", "<leader>fd", open_folder("~/dev"), { desc = "Go to Dev" })
