------------------
-- leader 
------------------
vim.g.mapleader = " "


--vim.keymap.set("n", "<leader>cd", vim.cmd.Ex)

vim.keymap.set("n", "gl", function() vim.diagnostic.open_float() end,
    {desc="Open Dignostics in Float"})

vim.keymap.set("n", "<leader>wh", "<C-w>h", { desc = "Go to left pane" })
vim.keymap.set("n", "<leader>wj", "<C-w>j", { desc = "Go to pane below" })
vim.keymap.set("n", "<leader>wk", "<C-w>k", { desc = "Go to pane above" })
vim.keymap.set("n", "<leader>wl", "<C-w>l", { desc = "Go to right pane" })


vim.keymap.set("n", "<leader>tj", "<cmd>tabnext<CR>", { desc = "Next tab" })
vim.keymap.set("n", "<leader>tk", "<cmd>tabprevious<CR>", { desc = "Previous tab" })

