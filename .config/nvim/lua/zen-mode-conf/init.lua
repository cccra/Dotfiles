require('zen-mode').setup {
	window = {
		backdrop = 1, -- shade the backdrop of the Zen window. Set to 1 to keep the same as Normal
		width = 110, -- width of the Zen window
		height = .9, -- height of the Zen window
		options = {
			signcolumn = 'no', -- disable signcolumn
			number = false, -- disable number column
			relativenumber = false, -- disable relative numbers
			-- cursorline = false, -- disable cursorline
			-- cursorcolumn = false, -- disable cursor column
			-- foldcolumn = '0', -- disable fold column
			-- list = false, -- disable whitespace characters
		},
	},
	plugins = {
		-- disable some global vim options (vim.o...)
		-- comment the lines to not apply the options
		options = {
			enabled = true,
			ruler = false, -- disables the ruler text in the cmd line area
			showcmd = false, -- disables the command in the last line of the screen
		},
		gitsigns = { enabled = false }, -- disables git signs
	},
}

-- Enable ZenMode by default for mutt writting
-- autocmd BufRead,BufNewFile /tmp/neomutt* :ZenMode
-- autocmd BufRead,BufNewFile /tmp/neomutt* map ZZ :ZenMode\|x!<CR>
-- autocmd BufRead,BufNewFile /tmp/neomutt* map ZQ :ZenMode\|q!<CR>
