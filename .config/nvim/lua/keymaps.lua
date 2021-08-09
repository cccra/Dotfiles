vim.g.mapleader = ' '

-- SEARCHING

-- press <Esc> to temporarily unhighlight search results
vim.api.nvim_set_keymap('n', '<Esc>', ':noh<CR><Esc>', { noremap = true, silent = true })
-- Toggle highlighting of search results
vim.api.nvim_set_keymap('n', '<F3>', ':set hlsearch! <bar> :set hlsearch?<CR>', { noremap = true, silent = true })
-- Toggle case sensitivity
vim.api.nvim_set_keymap('n', '<F2>', ':set ignorecase! <bar> :set smartcase! <bar> :set ignorecase?<CR>', { noremap = true, silent = true })

-- ANNOYANCES

-- Do not yank when 'changing'
vim.api.nvim_set_keymap('n', 'c', '"_c', { noremap = true, silent = true })

-- Fix Y so it operates from cursor to end of line, like the other capitals
vim.api.nvim_set_keymap('n', 'Y', 'y$', { silent = true })

-- Keep selection when indenting a visual block
vim.api.nvim_set_keymap('v', '<', '<gv', { silent = true })
vim.api.nvim_set_keymap('v', '>', '>gv', { silent = true })

-- Perform dot commands over visual blocks
vim.api.nvim_set_keymap('v', '.', ':normal .<CR>', { noremap = true, silent = true })

-- Undo break points
vim.api.nvim_set_keymap('i', ',', ',<c-g>u', { noremap = true })
vim.api.nvim_set_keymap('i', '.', '.<c-g>u', { noremap = true })
vim.api.nvim_set_keymap('i', '?', '?<c-g>u', { noremap = true })
vim.api.nvim_set_keymap('i', '!', '!<c-g>u', { noremap = true })
vim.api.nvim_set_keymap('i', ':', ':<c-g>u', { noremap = true })
vim.api.nvim_set_keymap('i', '"', '"<c-g>u', { noremap = true })
vim.api.nvim_set_keymap('i', '(', '(<c-g>u', { noremap = true })
vim.api.nvim_set_keymap('i', ')', ')<c-g>u', { noremap = true })

-- PLUGIN BINDINGS
-- nvim-tree
vim.api.nvim_set_keymap('n', '<leader>n', ':NvimTreeToggle<CR>', { noremap = true, silent = true })
vim.api.nvim_set_keymap('n', '<leader>N', ':NvimTreeFindFile<CR>', { noremap = true, silent = true })
-- fzf
vim.api.nvim_set_keymap('n', '<leader>ff', ':Files<CR>', { noremap = true, silent = true })
vim.api.nvim_set_keymap('n', '<leader>fg', ':GFiles<CR>', { noremap = true, silent = true })
vim.api.nvim_set_keymap('n', '<leader>fb', ':Buffers<CR>', { noremap = true, silent = true })
vim.api.nvim_set_keymap('n', '<leader>fr', ':Rg<CR>', { noremap = true, silent = true })
-- zen-mode
vim.api.nvim_set_keymap('n', '<leader>z', ':ZenMode<CR>', { noremap = true, silent = true })
-- mundo
vim.api.nvim_set_keymap('n', '<leader>u', ':MundoToggle<CR>',  { noremap = true, silent = true })
-- magit
vim.api.nvim_set_keymap('n', '<leader>gg', ':tabnew | Magit<CR>',  { noremap = true, silent = true })
vim.api.nvim_set_keymap('n', '<leader>gp', ':!git push<CR>',  { noremap = true })


-- BINDINGS

-- Change surrent word changed to ss to avoid vim-sandwich conflict
vim.api.nvim_set_keymap('n', 'ss', 's', { noremap = true })

-- Replace all is aliased to S
vim.api.nvim_set_keymap('n', 'S', ':%s//g<Left><Left>', { noremap = true })

-- Clean up youtube-dl filenames (for use with vidir)
vim.api.nvim_set_keymap('n', '<C-S>', ':%s/-\\S*\\./\\./g', { noremap = true })

-- Spell-check set to <leader>o, 'o' for 'orthography'
vim.api.nvim_set_keymap('n', '<leader>o', ':setlocal spell! spelllang=en_gb<CR>', { silent = true })

-- Compile document, be it groff/LaTeX/markdown/etc (requires external script)
vim.api.nvim_set_keymap('n', '<leader>c', ':w! | !compiler "<c-r>%"<CR>', { silent = true })

-- Open corresponding .pdf/.html (requires external script)
vim.api.nvim_set_keymap('n', '<leader>p', ':!opout <c-r>%<CR><CR>', { silent = true })

-- Notify-send word count (requires external script)
vim.api.nvim_set_keymap('n', '<leader>W', ':!wdcount <c-r>%<CR><CR>', { silent = true })

-- Check file with shellcheck
vim.api.nvim_set_keymap('n', '<leader>s', ':!clear && shellcheck -x %<CR>', { silent = true })

-- Open LaTeX bibliography file in split
vim.api.nvim_set_keymap('n', '<leader>bb', ':vsp<space>$BIB<CR>', { silent = true })

-- Open groff bibliography file in split
vim.api.nvim_set_keymap('n', '<leader>br', ':vsp<space>$REFER<CR>', { silent = true })

-- Save file as sudo on files that require root permission
vim.api.nvim_set_keymap('c', 'w!!', 'execute \'silent! write !sudo tee % >/dev/null\' <bar> edit!', { noremap = true })

-- Reload Vim config
vim.api.nvim_set_keymap('n', '<leader>r', ':so $MYVIMRC<CR>', { noremap = true, silent = true })

-- Replace ex mode with gq
vim.api.nvim_set_keymap('n', 'Q', 'gq', { silent = true })

-- Shorter split navigation, saving a keypress
vim.api.nvim_set_keymap('n', '<C-h>', '<C-w>h', { silent = true })
vim.api.nvim_set_keymap('n', '<C-j>', '<C-w>j', { silent = true })
vim.api.nvim_set_keymap('n', '<C-k>', '<C-w>k', { silent = true })
vim.api.nvim_set_keymap('n', '<C-l>', '<C-w>l', { silent = true })

-- Make adjusting split sizes a bit more friendly (but still unintuitive)
vim.api.nvim_set_keymap('n', '<C-Left>', ':vertical resize +3<CR>', { noremap = true, silent = true })
vim.api.nvim_set_keymap('n', '<C-Right>', ':vertical resize -3<CR>', { noremap = true, silent = true })
vim.api.nvim_set_keymap('n', '<C-Up>', ':resize +3<CR>', { noremap = true, silent = true })
vim.api.nvim_set_keymap('n', '<C-Down>', ':resize -3<CR>', { noremap = true, silent = true })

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
vim.api.nvim_set_keymap('n', '<leader>lt', ':call<Space>LayoutToggle()<CR>', { noremap = true, silent = true })

-- Tabs
vim.api.nvim_set_keymap('n', '<leader><Tab>n', ':tabnew<CR>', { noremap = true, silent = true })
vim.api.nvim_set_keymap('n', '<leader><Tab>e', ':tabnew<CR>:Files<CR>', { noremap = true, silent = true })
vim.api.nvim_set_keymap('n', '<leader><Tab>c', ':tabclose<Space><CR>', { noremap = true, silent = true })
vim.api.nvim_set_keymap('n', '<leader><Tab>o', ':tabonly<CR>', { noremap = true, silent = true })

-- Import a template
vim.api.nvim_set_keymap('n', '<leader>tl', ':-1read<Space>$HOME/.local/share/templates/article.tex<CR>:set<Space>filetype=tex<CR>/^\\\\title<CR>f{a', { noremap = true, silent = true })
vim.api.nvim_set_keymap('n', '<leader>tb', ':-1read<Space>$HOME/.local/share/templates/beamer.tex<CR>:set<Space>filetype=tex<CR>/^\\\\title<CR>f{a', { noremap = true, silent = true })
vim.api.nvim_set_keymap('n', '<leader>tg', ':-1read<Space>$HOME/.local/share/templates/article.ms<CR>:set<Space>filetype=groff<CR>/^\\.TL<CR>ji', { noremap = true, silent = true })
vim.api.nvim_set_keymap('n', '<leader>th', ':-1read<Space>$HOME/.local/share/templates/file.html<CR>:set<Space>filetype=html<CR>3jf>a', { noremap = true, silent = true })

-- Fix annoyances

-- Do not yank when 'changing'
	vim.api.nvim_set_keymap('n', 'c', '"_c', { noremap = true })
	vim.api.nvim_set_keymap('n', 'C', '"_C', { noremap = true })

-- Fix Y so it operates from cursor to end of line, like the other capitals
	vim.api.nvim_set_keymap('n', 'Y', 'y$', { noremap = true, silent = true })

-- Keep selection when indenting a visual block
	vim.api.nvim_set_keymap('v', '<', '<gv', { silent = true })
	vim.api.nvim_set_keymap('v', '>', '>gv', { silent = true })

-- Perform dot commands over visual blocks
	vim.api.nvim_set_keymap('v', '.', ':normal .<CR>', { noremap = true, silent = true })
