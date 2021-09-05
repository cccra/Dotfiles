local map = vim.api.nvim_set_keymap
vim.g.mapleader = ' '

-- SEARCHING

-- press <Esc> to temporarily unhighlight search results
map('n', '<Esc>', ':noh<CR><Esc>', { noremap = true, silent = true })
-- Toggle highlighting of search results
map('n', '<F3>', ':set hlsearch! <bar> :set hlsearch?<CR>', { noremap = true, silent = true })
-- Toggle case sensitivity
map('n', '<F2>', ':set ignorecase! <bar> :set smartcase! <bar> :set ignorecase?<CR>', { noremap = true, silent = true })

-- ANNOYANCES

-- Do not yank when 'changing'
map('n', 'c', '"_c', { noremap = true, silent = true })

-- Fix Y so it operates from cursor to end of line, like the other capitals
map('n', 'Y', 'y$', { silent = true })

-- Keep selection when indenting a visual block
map('v', '<', '<gv', { silent = true })
map('v', '>', '>gv', { silent = true })

-- Perform dot commands over visual blocks
map('v', '.', ':normal .<CR>', { noremap = true, silent = true })

-- Undo break points
map('i', ',', ',<c-g>u', { noremap = true })
map('i', '.', '.<c-g>u', { noremap = true })
map('i', '?', '?<c-g>u', { noremap = true })
map('i', '!', '!<c-g>u', { noremap = true })
map('i', ':', ':<c-g>u', { noremap = true })
map('i', '"', '"<c-g>u', { noremap = true })
map('i', '(', '(<c-g>u', { noremap = true })
map('i', ')', ')<c-g>u', { noremap = true })

-- Vertical help
function HelpfulHelp()
	local width = vim.fn.winwidth(0)
	local term = vim.fn.input(':h ', '', 'help')
	if not (term == '') then
		if width < 160 then
				vim.cmd("h " .. term)
		else
				vim.cmd("vert h " .. term)
		end
	end
end
map('c', 'h ', 'lua HelpfulHelp()<CR>', { noremap = true })

-- Close help buffer with q
vim.cmd("autocmd FileType help nnoremap <buffer> q ZQ")

-- PLUGIN BINDINGS
-- nvim-tree
map('n', '<leader>n', ':NvimTreeToggle<CR>', { noremap = true, silent = true })
map('n', '<leader>N', ':NvimTreeFindFile<CR>', { noremap = true, silent = true })
-- Telescope
function EditConfig()
	if (vim.fn.bufname() == "") then
		vim.cmd("lua require('telescope.builtin').find_files({prompt_title = 'Vim Config', cwd = '~/.config/nvim/'})")
	else
		vim.cmd("tabnew | lua require('telescope.builtin').find_files({prompt_title = 'Vim Config', cwd = '~/.config/nvim/'})")
	end
end
map('n', '<leader>ff', ":lua require('telescope.builtin').find_files({find_command = {'rg', '--files', '--hidden', '--no-ignore', '--ignore-file', '.config/nvim/lua/telescope-conf/ignore'}})<CR>", { noremap = true, silent = true })
map('n', '<leader>fb', ":lua require('telescope.builtin').buffers()<CR>", { noremap = true, silent = true })
map('n', '<leader>fr', ":lua require('telescope.builtin').grep_string({cwd = vim.fn.input('Search In: ')})<CR>", { noremap = true, silent = true })
map('n', '<leader>fR', ":lua require('telescope.builtin').grep_string()<CR>", { noremap = true, silent = true })
map('n', '<leader>fe', ":lua EditConfig()<CR>", { noremap = true, silent = true })
-- zen-mode
map('n', '<leader>z', ':ZenMode<CR>', { noremap = true, silent = true })
-- mundo
map('n', '<leader>u', ':MundoToggle<CR>',  { noremap = true, silent = true })
-- magit
map('n', '<leader>g', ':Neogit<CR>',  { noremap = true, silent = true })


-- BINDINGS

-- Change surrent word changed to ss to avoid vim-sandwich conflict
map('n', 'ss', 's', { noremap = true })

-- Replace all is aliased to S
map('n', 'S', ':%s//g<Left><Left>', { noremap = true })

-- Clean up youtube-dl filenames (for use with vidir)
map('n', '<C-S>', ':%s/-\\S*\\./\\./g', { noremap = true })

-- Spell-check set to <leader>o, 'o' for 'orthography'
map('n', '<leader>o', ':setlocal spell! spelllang=en_gb<CR>', { silent = true })

-- Compile document, be it groff/LaTeX/markdown/etc (requires external script)
map('n', '<leader>c', ':w! | !compiler "<c-r>%"<CR>', { silent = true })

-- Open corresponding .pdf/.html (requires external script)
map('n', '<leader>p', ':!opout <c-r>%<CR><CR>', { silent = true })

-- Notify-send word count (requires external script)
map('n', '<leader>W', ':!wdcount <c-r>%<CR><CR>', { silent = true })

-- Check file with shellcheck
map('n', '<leader>s', ':!clear && shellcheck -x %<CR>', { silent = true })

-- Open LaTeX bibliography file in split
map('n', '<leader>bb', ':vsp<space>$BIB<CR>', { silent = true })

-- Open groff bibliography file in split
map('n', '<leader>br', ':vsp<space>$REFER<CR>', { silent = true })

-- Save file as sudo on files that require root permission
map('c', 'w!!', 'execute \'silent! write !sudo tee % >/dev/null\' <bar> edit!', { noremap = true })

-- -- Reload Vim config
-- map('n', '<leader>r', ':so $MYVIMRC<CR>', { noremap = true, silent = true })

-- Replace ex mode with gq
map('n', 'Q', 'gq', { silent = true })

-- Shorter split navigation, saving a keypress
map('n', '<C-h>', '<C-w>h', { silent = true })
map('n', '<C-j>', '<C-w>j', { silent = true })
map('n', '<C-k>', '<C-w>k', { silent = true })
map('n', '<C-l>', '<C-w>l', { silent = true })

-- Make adjusting split sizes a bit more friendly (but still unintuitive)
map('n', '<C-Left>', ':vertical resize +3<CR>', { noremap = true, silent = true })
map('n', '<C-Right>', ':vertical resize -3<CR>', { noremap = true, silent = true })
map('n', '<C-Up>', ':resize +3<CR>', { noremap = true, silent = true })
map('n', '<C-Down>', ':resize -3<CR>', { noremap = true, silent = true })

-- Change 2 split windows from vertical to horizontal or horizontal to vertical
vim.cmd([[
function! LayoutToggle() " {{{
	let layout = winlayout()[0]
	if layout == "row"
		windo wincmd J
	elseif layout == "col"
		windo wincmd H
	endif
endfunction
]])-- }}}
map('n', '<leader>lt', ':call<Space>LayoutToggle()<CR>', { noremap = true, silent = true })

-- Tabs
map('n', '<leader><Tab>n', ':tabnew<CR>', { noremap = true, silent = true })
map('n', '<leader><Tab>e', ":tabnew<CR>:lua require('telescope.builtin').find_files({no_ignore = true})<CR>", { noremap = true, silent = true })
map('n', '<leader><Tab>c', ':tabclose<Space><CR>', { noremap = true, silent = true })
map('n', '<leader><Tab>o', ':tabonly<CR>', { noremap = true, silent = true })

-- Import a template
map('n', '<leader>tl', ':-1read<Space>$HOME/.local/share/templates/article.tex<CR>:set<Space>filetype=tex<CR>/^\\\\title<CR>f{a', { noremap = true, silent = true })
map('n', '<leader>tb', ':-1read<Space>$HOME/.local/share/templates/beamer.tex<CR>:set<Space>filetype=tex<CR>/^\\\\title<CR>f{a', { noremap = true, silent = true })
map('n', '<leader>tg', ':-1read<Space>$HOME/.local/share/templates/article.ms<CR>:set<Space>filetype=groff<CR>/^\\.TL<CR>ji', { noremap = true, silent = true })
map('n', '<leader>th', ':-1read<Space>$HOME/.local/share/templates/file.html<CR>:set<Space>filetype=html<CR>3jf>a', { noremap = true, silent = true })

-- Fix annoyances

-- Do not yank when 'changing'
	map('n', 'c', '"_c', { noremap = true })
	map('n', 'C', '"_C', { noremap = true })

-- Fix Y so it operates from cursor to end of line, like the other capitals
	map('n', 'Y', 'y$', { noremap = true, silent = true })

-- Keep selection when indenting a visual block
	map('v', '<', '<gv', { silent = true })
	map('v', '>', '>gv', { silent = true })

-- Perform dot commands over visual blocks
	map('v', '.', ':normal .<CR>', { noremap = true, silent = true })
