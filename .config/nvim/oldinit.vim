let mapleader = ' ' " This is the key that precedes most custom shortcuts. I have it set to <Space>.

:so ~/.config/nvim/snippets.vim " Source snippets file. I type a few letters, Vim types hundreds. Mostly for LaTeX.

" ========== PLUGINS ==========

" Type `za` on a fold like the one below to toggle it open or closed. Type `:h zf` for more.
" Auto install Vim-plug to manage plugins {{{
if ! filereadable(system('echo -n "${XDG_CONFIG_HOME:-$HOME/.config}/nvim/autoload/plug.vim"'))
	echo "Downloading junegunn/vim-plug to manage plugins..."
	silent !mkdir -p ${XDG_CONFIG_HOME:-$HOME/.config}/nvim/autoload/
	silent !curl "https://raw.githubusercontent.com/junegunn/vim-plug/master/plug.vim" > ${XDG_CONFIG_HOME:-$HOME/.config}/nvim/autoload/plug.vim
	autocmd VimEnter * PlugInstall
endif
" }}}

call plug#begin(system('echo -n "${XDG_CONFIG_HOME:-$HOME/.config}/nvim/plugged"'))
Plug 'junegunn/fzf.vim' " Fuzzy find files (<leader>ff)
	" {{{
	nnoremap <leader>ff :Files<CR>
	nnoremap <leader>fg :GFiles<CR>
	nnoremap <leader>fb :Buffers<CR>
	nnoremap <leader>fr :Rg<CR>
	let g:fzf_preview_window = 'right:60%'

	command! -bang -nargs=? -complete=dir Files
		\ call fzf#vim#files(<q-args>, fzf#vim#with_preview(), <bang>0)
	command! -bang -nargs=? -complete=dir GFiles
		\ call fzf#vim#gitfiles(<q-args>, fzf#vim#with_preview(), <bang>0)
	command! -bang -nargs=* Rg
	  \ call fzf#vim#grep(
	  \	'rg * --column --line-number --no-heading --color=always --smart-case -- '.shellescape(<q-args>), 1,
	  \	fzf#vim#with_preview(), <bang>0) " }}}
Plug 'jreybert/vimagit' " Manage git within Vim (:Magit)
Plug 'vimwiki/vimwiki' " Vim for note-taking (similar to Org mode in Emacs) (<leader>ww or `nvim -c VimwikiIndex` from terminal)
	let g:vimwiki_folding='syntax' " {{{
	let g:vimwiki_ext2syntax = {'.Rmd': 'markdown', '.rmd': 'markdown','.md': 'markdown', '.markdown': 'markdown', '.mdown': 'markdown'}
	let g:vimwiki_list = [{'path': '~/dox/.vimwiki', 'syntax': 'markdown', 'ext': '.md', 'custom_wiki2html': 'vimwiki_markdown'}]
	autocmd BufRead,BufNewFile *.md set concealcursor=n " }}}
Plug 'tpope/vim-commentary' " Filetype-aware automatic commenting (gcc)
Plug 'tpope/vim-surround' " Quickly surround text objects with parentheses, quotation marks, etc
Plug 'terryma/vim-multiple-cursors' " Synchronised cursors at multiple locations. I use this with some snippets
Plug 'andymass/vim-matchup' " Extends Vim's ability to highlight matching parentheses
	let g:matchup_matchparen_deferred = 1
" Plug 'kyazdani42/nvim-tree.lua'
" 	" {{{
" 	map <leader>n :NvimTreeToggle<CR>
" 	map <leader>N :NvimTreeFindFile<CR>
" 	let g:nvim_tree_ignore = [ 'snap', '.git', '.npm', '.cache', '.dbus', '.nordnm', '.android', '.audacity-data', '.pki', '.pylint.d', '.rnd' ]
" 	let g:nvim_tree_auto_close = 1
" 	let g:nvim_tree_root_folder_modifier = ':~'
" 	let g:nvim_tree_indent_markers = 1

" lua << EOF
" 	local tree_cb = require'nvim-tree.config'.nvim_tree_callback
" 	vim.g.nvim_tree_bindings = {
" 		["<CR>"] = ":YourVimFunction()<cr>",
" 		["u"] = ":lua require'some_module'.some_function()<cr>",
" 		["l"]              = tree_cb("edit"),
" 		["o"]              = tree_cb("edit"),
" 		["<2-LeftMouse>"]  = tree_cb("edit"),
" 		["<2-RightMouse>"] = tree_cb("cd"),
" 		["<C-]>"]          = tree_cb("cd"),
" 		["V"]              = tree_cb("vsplit"),
" 		["H"]              = tree_cb("split"),
" 		["T"]              = tree_cb("tabnew"),
" 		["h"]              = tree_cb("close_node"),
" 		["<S-CR>"]         = tree_cb("close_node"),
" 		["<Tab>"]          = tree_cb("preview"),
" 		["I"]              = tree_cb("toggle_ignored"),
" 		["zh"]             = tree_cb("toggle_dotfiles"),
" 		["R"]              = tree_cb("refresh"),
" 		["a"]              = tree_cb("create"),
" 		["D"]              = tree_cb("remove"),
" 		["c"]              = tree_cb("rename"),
" 		["<C-r>"]          = tree_cb("full_rename"),
" 		["d"]              = tree_cb("cut"),
" 		["y"]              = tree_cb("copy"),
" 		["p"]              = tree_cb("paste"),
" 		["[c"]             = tree_cb("prev_git_item"),
" 		["]c"]             = tree_cb("next_git_item"),
" 		["-"]              = tree_cb("dir_up"),
" 		["q"]              = tree_cb("close"),
" 	}
" EOF
" " }}}
" TPOPE/VIM-VINEGAR
" {{{
	nnoremap <leader>n :Lexplore<CR>
	set wildignore=snap,.git,.npm,.cache,.dbus,.nordnm,.android,.audacity-data,.pki,.pylint.d,.rnd,.fzf
	let g:netrw_winsize = -25
	let g:netrw_liststyle = 3
	autocmd FileType netrw setl bufhidden=wipe " }}}


" Languages
Plug 'dense-analysis/ale', {'for': ['sh', 'zsh', 'bash', 'c', 'cpp', 'cmake', 'html', 'python']} " Linting and fixing. Responsible for the errors and warnings in the gutter on the extreme left
	let g:ale_enabled = 1 " {{{
	 " Run `pip install flake8 pylint yapf`
	let g:ale_linters = {
		\	'python' : ['flake8', 'pylint'],
		\	'latex' : ['chktex']
		\}

	let g:ale_fixers = {
		\	'python': ['yapf'],
		\	'sh': ['shfmt']
		\}

	nmap <F4> :ALEFix<CR> " }}}
" Plug 'neovim/nvim-lspconfig'
" " {{{
" lua << EOF
" require'lspconfig'.pyright.setup{}
" require'lspconfig'.texlab.setup{
" 	settings = {
" 			latex = {
" 				lint = { onChange = true }
" 				}
" 			}
" 		}
" EOF
" " }}}
Plug 'hrsh7th/nvim-compe'
" {{{
lua << EOF
	vim.o.completeopt = "menuone,noselect"
	require'compe'.setup {
	  enabled = true;
	  autocomplete = true;
	  debug = false;
	  min_length = 1;
	  preselect = 'enable';
	  throttle_time = 80;
	  source_timeout = 200;
	  incomplete_delay = 400;
	  max_abbr_width = 100;
	  max_kind_width = 100;
	  max_menu_width = 100;
	  documentation = true;
	  source = {
		path = true;
		buffer = true;
		calc = true;
		nvim_lsp = true;
		nvim_lua = true;
		treesitter = flase;
	  };
	}

		local t = function(str)
	  return vim.api.nvim_replace_termcodes(str, true, true, true)
	end

	local check_back_space = function()
		local col = vim.fn.col('.') - 1
		if col == 0 or vim.fn.getline('.'):sub(col, col):match('%s') then
			return true
		else
			return false
		end
	end

	-- Use (s-)tab to:
	--- move to prev/next item in completion menuone
	--- jump to prev/next snippet's placeholder
	_G.tab_complete = function()
	  if vim.fn.pumvisible() == 1 then
		return t "<C-n>"
	  elseif check_back_space() then
		return t "<Tab>"
	  else
		return vim.fn['compe#complete']()
	  end
	end
	_G.s_tab_complete = function()
	  if vim.fn.pumvisible() == 1 then
		return t "<C-p>"
	  else
		return t "<S-Tab>"
	  end
	end

--	vim.api.nvim_set_keymap("i", "<Tab>", "v:lua.tab_complete()", {expr = true})
--	vim.api.nvim_set_keymap("s", "<Tab>", "v:lua.tab_complete()", {expr = true})
--	vim.api.nvim_set_keymap("i", "<S-Tab>", "v:lua.s_tab_complete()", {expr = true})
--	vim.api.nvim_set_keymap("s", "<S-Tab>", "v:lua.s_tab_complete()", {expr = true})
EOF
" }}}
Plug 'lervag/vimtex' " Lots of useful LaTeX things
	let g:vimtex_indent_enabled=0 " {{{
	let g:vimtex_view_method='zathura'
	let g:vimtex_quickfix_mode=0
	set concealcursor=
	set conceallevel=2
	let g:vimtex_syntax_conceal={
		\	'accents': 1,
		\	'fancy': 0,
		\	'greek': 1,
		\	'math_bounds': 0,
		\	'math_delimiters': 0,
		\	'math_fracs': 0,
		\	'math_super_sub': 1,
		\	'math_symbols': 0,
		\	'styles': 1,
		\}
	let g:vimtex_fold_enabled = 0
	let g:vimtex_fold_types = {
		\	'preamble' : {},
		\	'envs' : {
		\	'blacklist' : ['figure', 'table'],
		\	},
		\	} " }}}

" Visual
Plug 'junegunn/goyo.vim' " Distraction-free mode (<leader>g)
	" Goyo plugin makes text more readable when writing prose " {{{
	let g:goyo_width=110
	map <leader>g :Goyo<CR>

	" Enable Goyo by default for mutt writting
	" autocmd BufRead,BufNewFile /tmp/neomutt* let g:goyo_width=100
	" autocmd BufRead,BufNewFile /tmp/neomutt* :Goyo | set bg=dark
	" autocmd BufRead,BufNewFile /tmp/neomutt* map ZZ :Goyo\|x!<CR>
	" autocmd BufRead,BufNewFile /tmp/neomutt* map ZQ :Goyo\|q!<CR> " }}}
Plug 'numirias/semshi', {'do': ':UpdateRemotePlugins', 'for': 'python'} " Extended python syntax highlighting
Plug 'machakann/vim-highlightedyank' " Briefly highlight yanked text for reassurance
	let g:highlightedyank_highlight_duration = 300 " {{{
	let g:highlightedyank_max_lines = 1000 " }}}
Plug 'ap/vim-css-color' " Highlight colour codes in the colour that they represent
Plug 'nathanaelkane/vim-indent-guides' " Visual indentation guide (<leader>ig)
let g:indent_guides_enable_on_vim_startup = 1 " {{{
let g:indent_guides_auto_colors = 0 " }}}
call plug#end()

" ========== SOME BASICS ==========

" Press K over any of these to learn what they do
	set encoding=utf-8
	set clipboard+=unnamedplus
	set path+=**
	syntax enable
	filetype plugin on
	filetype indent off
	set autoindent
	set noexpandtab
	set tabstop=4
	set shiftwidth=4
	set smarttab
	set number relativenumber
	set hidden
	set undofile
	set foldenable
	set foldmethod=marker
	set fillchars=fold:~
	" set scrolloff=4
	set linebreak
	set inccommand=nosplit
	set wildmode=longest:list,full
	set cursorline
	set splitbelow
	set splitright
	set history=1000
	set ruler
	set laststatus=1
	set shortmess=flmnrwx

" Searching
	set incsearch
	" press <Esc> to temporarily unhighlight search results
	nnoremap <Esc> :noh<CR><Esc>
	" Toggle highlighting of search results
	nnoremap <F3> :set hlsearch! <bar> :set hlsearch?<CR>
	" Toggle case sensitivity
	nnoremap <F2> :set ignorecase! <bar> :set smartcase! <bar> :set ignorecase?<CR>

" Colors
	set bg=dark
	set t_Co=256
	set termguicolors
	let g:gruvpops_italic = 1
	let g:gruvpops_clearbg = 1
	so ~/.config/nvim/gruvpops.vim

" Set the content of the Statusline (:h statusline for more)
set statusline=\ %<%f\ %r\ %m
set statusline+=%=\ %y\ %3.3p%%\ %3.3c%(\ %)
" Set the content of the ruler
set rulerformat=%=%m\ %3.3p%%\ %3.3c

" ========== FIX LITTLE ANNOYANCES ==========

" Do not yank when 'changing'
	nnoremap c "_c

" Fix Y so it operates from cursor to end of line, like the other capitals
	map Y y$

" Keep selection when indenting a visual block
	vmap < <gv
	vmap > >gv

" Perform dot commands over visual blocks
	vnoremap . :normal .<CR>

" Disables automatic commenting on newline
	autocmd FileType * setlocal formatoptions-=c formatoptions-=r formatoptions-=o

" ========== BINDINGS ==========

" Toggle the bottom statusbar
	nnoremap <leader>h :call ToggleHiddenAll()<CR>
	let s:hidden_all=1
	function! ToggleHiddenAll() " {{{
		if s:hidden_all==0
			let s:hidden_all=1
			set ruler
			set laststatus=1
		else
			let s:hidden_all=0
			set noruler
			set laststatus=2
		endif
	endfunction " }}}

" Replace all is aliased to S
	nnoremap S :%s//g<Left><Left>

" Clean up youtube-dl filenames (for use with vidir)
	nnoremap <C-S> :%s/-\S*\./\./g

" Spell-check set to <leader>o, 'o' for 'orthography'
	map <leader>o :setlocal spell! spelllang=en_gb<CR>

" Compile document, be it groff/LaTeX/markdown/etc (requires external script)
	map <leader>c :w! \| !compiler "<c-r>%"<CR>

" Open corresponding .pdf/.html (requires external script)
	map <leader>p :!opout <c-r>%<CR><CR>

" Notify-send word count (requires external script)
	map <leader>w :!wdcount <c-r>%<CR><CR>

" Check file with shellcheck
	map <leader>s :!clear && shellcheck -x %<CR>

" Open LaTeX bibliography file in split
	map <leader>bb :vsp<space>$BIB<CR>

" Open groff bibliography file in split
	map <leader>br :vsp<space>$REFER<CR>

" Save file as sudo on files that require root permission
	cnoremap w!! execute 'silent! write !sudo tee % >/dev/null' <bar> edit!

" Run current line as an EX command.  I use this in Vimwiki to link non-markdown
" files by adding a line like 'tabedit ~/path/to/file'
	nnoremap <leader>e :exe getline('.')<CR>

" Reload Vim config
	nnoremap <leader>r :so $MYVIMRC<CR>

" Replace ex mode with gq
	map Q gq

" Shorter split navigation, saving a keypress
	map <C-h> <C-w>h
	map <C-j> <C-w>j
	map <C-k> <C-w>k
	map <C-l> <C-w>l

" Make adjusting split sizes a bit more friendly (but still unintuitive)
	noremap <silent> <C-Left> :vertical resize +3<CR>
	noremap <silent> <C-Right> :vertical resize -3<CR>
	noremap <silent> <C-Up> :resize +3<CR>
	noremap <silent> <C-Down> :resize -3<CR>

" Change 2 split windows from vertical to horizontal or horizontal to vertical
	function! LayoutToggle() " {{{
		let layout = winlayout()[0]
		if layout == "row"
			windo wincmd J
		elseif layout == "col"
			windo wincmd H
		endif
	endfunction " }}}
	nmap <leader>lt :call<Space>LayoutToggle()<CR>

" Tabs
	nnoremap <leader><Tab>n :tabnew<CR>
	nnoremap <leader><Tab>e :tabnew<CR>:Files<CR>
	nnoremap <leader><Tab>c :tabclose<Space>
	nnoremap <leader><Tab>o :tabonly<CR>

" Import a template
	nnoremap <leader>tl :-1read<Space>$HOME/.local/share/templates/article.tex<CR>:set<Space>filetype=tex<CR>/^\\title<CR>f{a
	nnoremap <leader>tb :-1read<Space>$HOME/.local/share/templates/beamer.tex<CR>:set<Space>filetype=tex<CR>/^\\title<CR>f{a
	nnoremap <leader>tg :-1read<Space>$HOME/.local/share/templates/article.ms<CR>:set<Space>filetype=groff<CR>/^\.TL<CR>ji
	nnoremap <leader>th :-1read<Space>$HOME/.local/share/templates/file.html<CR>:set<Space>filetype=html<CR>3jf>a

" Automatically add closing parentheses. I find this annoying, but you might like it
	" inoremap ( ()<Left>
	" inoremap <expr> ) strpart(getline('.'), col('.')-1, 1) == ")" ? "\<Right>" : ")"
	" inoremap [ []<Left>
	" inoremap <expr> ] strpart(getline('.'), col('.')-1, 1) == "]" ? "\<Right>" : "]"
	" inoremap { {}<Left>
	" inoremap <expr> } strpart(getline('.'), col('.')-1, 1) == "}" ? "\<Right>" : "}"
	" inoremap ' ''<Left>
	" inoremap <expr> ' strpart(getline('.'), col('.')-1, 1) == "\'" ? "\<Right>" : "\'\'\<Left>"

" ========== MAKE VIM DO STUFF AUTOMATICALLY ==========

" Auto resize splits when terminal window is resized
	autocmd VimResized * wincmd =

" Ensure files are read as what I want
	autocmd BufRead,BufNewFile /tmp/calcurse*,~/.calcurse/notes/* set filetype=markdown
	autocmd BufRead,BufNewFile *.ms,*.me,*.mom,*.man set filetype=groff
	autocmd BufRead,BufNewFile *.tex set filetype=tex

" Automatically deletes all trailing whitespace and blank lines at end of file on save
	autocmd BufWritePre * %s/\s\+$//e
	autocmd BufWritePre * %s/\n\+\%$//e

" Cleans out tex build files whenever I close out of a .tex file (requires external script)
	autocmd VimLeave *.tex !texclear %

" Run xrdb whenever Xdefaults or Xresources are updated
	autocmd BufRead,BufNewFile xresources,xdefaults set filetype=xdefaults
	autocmd BufWritePost Xresources,Xdefaults,xresources,xdefaults !xrdb %

" Run make after editing dwmblocks config.h
	autocmd BufWritePost ~/.local/src/dwmblocks/config.h !cd ~/.local/src/dwmblocks/;sudo make install && { killall -q dwmblocks;setsid -f dwmblocks }

" Update shortcuts when shortcut files are updated (requires external script)
	autocmd BufWritePost bm-files,bm-dirs !shortcuts

" Restart dunst when dunstrc updated
	autocmd BufWritePost dunstrc !killall -q dunst;setsid dunst &
