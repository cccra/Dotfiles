	vim.cmd('syntax enable')
	vim.cmd('filetype indent off')
	vim.o.clipboard = vim.o.clipboard .. 'unnamedplus'
	vim.o.path = vim.o.path .. '**'
	vim.o.tabstop = 4
	vim.o.shiftwidth = 4
	vim.wo.number = true
	vim.wo.relativenumber = true
	vim.o.hidden = true
	vim.o.undofile = true
	vim.o.foldmethod = 'marker'
	vim.o.linebreak = true
	vim.o.inccommand = 'nosplit'
	vim.o.wildmode = 'longest:full'
	vim.o.cursorline = true
	vim.o.laststatus = 1
	vim.o.completeopt = 'menuone,preview,noselect,noinsert'
	vim.g.completion_matching_strategy_list = {'exact', 'substring', 'fuzzy'}
	vim.o.ignorecase = true
	vim.o.smartcase = true
	vim.cmd('autocmd TextYankPost * silent! lua vim.highlight.on_yank {higroup="IncSearch", timeout=200}')
	vim.o.timeoutlen = 400
	vim.o.conceallevel = 2
	vim.o.showmode = false
	vim.o.hlsearch = false

-- Colors
	vim.g.t_Co=256
	vim.o.termguicolors = true
	vim.cmd('let g:gruvpops_italic = 1')
	vim.cmd('let g:gruvpops_clearbg = 1')

-- Set the content of the statusline
	vim.o.statusline = ' %<%f %r %m %= %y %3.3p%% %3.3c%( %)'
-- Set the content of the ruler
	vim.o.rulerformat = '%= %m %3.3p%% %3.3c'

-- Netrw
	vim.cmd('let g:netrw_banner = 0')
	vim.cmd("let g:netrw_list_hide = 'snap,.git,.npm,.cache,.dbus,.nordnm,.android,.audacity-data,.pki,.pylint.d,.rnd,.mozilla'")
	vim.cmd('let g:netrw_hide = 1')
