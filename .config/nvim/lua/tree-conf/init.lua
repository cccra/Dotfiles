local tree_cb = require'nvim-tree.config'.nvim_tree_callback
vim.g.nvim_tree_bindings = {
	{ key = {"l", "o", "<2-LeftMouse>"}, cb = tree_cb("edit") },
	{ key = "o",                         cb = tree_cb("edit") },
	{ key = "<2-LeftMouse>",             cb = tree_cb("edit") },
	{ key = "V",                         cb = tree_cb("vsplit") },
	{ key = "H",                         cb = tree_cb("split") },
	{ key = "T",                         cb = tree_cb("tabnew") },
	{ key = {"h", "<S-CR>"},             cb = tree_cb("close_node") },
	{ key = "<S-CR>",                    cb = tree_cb("close_node") },
	{ key = "<Tab>",                     cb = tree_cb("preview") },
	{ key = "I",                         cb = tree_cb("toggle_ignored") },
	{ key = "zh",                        cb = tree_cb("toggle_dotfiles") },
	{ key = "R",                         cb = tree_cb("refresh") },
	{ key = "a",                         cb = tree_cb("create") },
	{ key = "D",                         cb = tree_cb("remove") },
	{ key = "c",                         cb = tree_cb("rename") },
	{ key = "<C-r>",                     cb = tree_cb("full_rename") },
	{ key = "d",                         cb = tree_cb("cut") },
	{ key = "y",                         cb = tree_cb("copy") },
	{ key = "p",                         cb = tree_cb("paste") },
	{ key = "[c",                        cb = tree_cb("prev_git_item") },
	{ key = ",c",                        cb = tree_cb("next_git_item") },
	{ key = "-",                         cb = tree_cb("dir_up") },
	{ key = "q",                         cb = tree_cb("close") },
}

vim.api.nvim_command("let g:nvim_tree_ignore = ['snap', '.git', '.npm', '.cache', '.dbus', '.nordnm', '.android', '.audacity-data', '.pki', '.pylint.d', '.rnd', '.mozilla' ]")
vim.api.nvim_command("let g:nvim_tree_disable_netrw = 1")
vim.api.nvim_command("let g:nvim_tree_auto_close = 1")
vim.api.nvim_command("let g:nvim_tree_root_folder_modifier = ':~'")
vim.api.nvim_command("let g:nvim_tree_indent_markers = 1")
