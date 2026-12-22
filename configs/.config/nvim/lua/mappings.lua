require "nvchad.mappings"

-- add yours here

local map = vim.keymap.set

map("n", "S", ":%s//g<Left><Left>", { desc = "Replace all"})
map("n", "<leader><leader>", "/< -- ><CR>cf>", { desc = "Jump to tag"})

-- map({ "n", "i", "v" }, "<C-s>", "<cmd> w <cr>")
