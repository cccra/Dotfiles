	vim.cmd('syntax enable')
	vim.cmd('filetype plugin on')
	vim.cmd('filetype indent on')
	vim.o.encoding = 'utf-8'
	vim.o.clipboard = vim.o.clipboard .. 'unnamedplus'
	vim.o.path = vim.o.path .. '**'
	vim.o.autoindent = true
	vim.o.expandtab = false
	vim.o.tabstop = 4
	vim.o.shiftwidth = 4
	vim.o.smarttab = true
	vim.wo.number = true
	vim.wo.relativenumber = true
	vim.o.hidden = true
	vim.o.undofile = true
	vim.o.foldenable = true
	vim.o.foldmethod = 'marker'
	vim.o.fillchars = 'fold:~'
	vim.o.scrolloff = 2
	vim.o.linebreak = true
	vim.o.inccommand = 'nosplit'
	vim.o.wildmode = 'longest:list,full'
	vim.o.cursorline = true
	vim.o.splitbelow = true
	vim.o.splitright = true
	vim.o.history = 1000
	vim.o.ruler = true
	vim.o.laststatus = 1
	vim.o.shortmess = 'flmnrwx'
	vim.o.completeopt = 'menuone,noselect'
	vim.o.concealcursor = ''
	vim.o.conceallevel = 2
	vim.o.ignorecase = true
	vim.o.smartcase = true
	vim.cmd('autocmd TextYankPost * silent! lua vim.highlight.on_yank {higroup="IncSearch", timeout=200}')

-- Searching
	vim.o.incsearch = true
	vim.o.hlsearch = false

-- Colors
	vim.o.bg = 'dark'
	vim.g.t_Co=256
	vim.o.termguicolors = true
	vim.api.nvim_command('let g:gruvpops_italic = 1')
	vim.cmd('let g:gruvpops_clearbg = 1')
	vim.cmd('colorscheme gruvpops')

-- Set the content of the statusline
	vim.o.statusline = ' %<%f %r %m %= %y %3.3p%% %3.3c%( %)'
-- Set the content of the ruler
	vim.o.rulerformat = '%= %m %3.3p%% %3.3c'
