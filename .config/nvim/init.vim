let mapleader = ' ' " This is the key that precedes most custom shortcuts. I have it set to <Space>.

so ~/.config/nvim/snippets.vim " Source snippets file. I type a few letters, Vim types hundreds. Mostly for LaTeX.

" ========== PLUGINS ==========

lua require('plugins')

" Plugin Settings {{{
" JUNEGUNN/FZF.VIM : Fuzzy find files (<leader>ff)
nnoremap <leader>ff :Files<CR>
nnoremap <leader>fg :GFiles<CR>
nnoremap <leader>fb :Buffers<CR>
nnoremap <leader>fr :Rg<CR>
command! -bang -nargs=? -complete=dir Files
			\ call fzf#vim#files(<q-args>, fzf#vim#with_preview(), <bang>0)
command! -bang -nargs=? -complete=dir GFiles
			\ call fzf#vim#gitfiles(<q-args>, fzf#vim#with_preview(), <bang>0)
command! -bang -nargs=* Rg
			\ call fzf#vim#grep(
			\	'rg * --column --line-number --no-heading --color=always --smart-case -- '.shellescape(<q-args>), 1,
			\	fzf#vim#with_preview(), <bang>0)

" VIMWIKI/VIMWIKI : Vim for note-taking (<leader>ww or `nvim -c VimwikiIndex` from terminal)
let g:vimwiki_folding='syntax'
let g:vimwiki_ext2syntax = {'.Rmd': 'markdown', '.rmd': 'markdown','.md': 'markdown', '.markdown': 'markdown', '.mdown': 'markdown'}
let g:vimwiki_list = [{'path': '~/dox/.vimwiki', 'syntax': 'markdown', 'ext': '.md', 'custom_wiki2html': 'vimwiki_markdown'}]
autocmd BufRead,BufNewFile *.md set concealcursor=n

" ANDYMASS/VIM-MATCHUP : Extends Vim's ability to highlight matching parentheses
let g:matchup_matchparen_deferred = 1
let g:matchup_matchparen_offscreen = {}

" " KYAZDANI42/NVIM-TREE.LUA
" 	map <leader>n :NvimTreeToggle<CR>
" 	map <leader>N :NvimTreeFindFile<CR>
" 	let g:nvim_tree_ignore = [ 'snap', '.git', '.npm', '.cache', '.dbus', '.nordnm', '.android', '.audacity-data', '.pki', '.pylint.d', '.rnd' ]
" 	let g:nvim_tree_hijack_netrw = 1
" 	let g:nvim_tree_disable_netrw = 1
" 	let g:nvim_tree_auto_close = 1
" 	let g:nvim_tree_root_folder_modifier = ':~'
" 	let g:nvim_tree_indent_markers = 1

" lua require('nvim-tree')

" TPOPE/VIM-VINEGAR
	nnoremap <leader>n :Lexplore<CR>
	set wildignore=snap,.git,.npm,.cache,.dbus,.nordnm,.android,.audacity-data,.pki,.pylint.d,.rnd,.fzf
	let g:netrw_winsize = -25
	let g:netrw_liststyle = 3
	autocmd FileType netrw setl bufhidden=wipe

" NEOVIM/NVIM-LSPCONFIG
lua require('nvim-lspconfig')

" HRSH7TH/NVIM-COMPE
lua require('nvim-compe')

" LERVAG/VIMTEX " Lots of useful LaTeX things
let g:vimtex_indent_enabled=0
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

" JUNEGUNN/GOYO.VIM : Distraction-free mode (<leader>g)
let g:goyo_width=110
map <leader>g :Goyo<CR>

" Enable Goyo by default for mutt writting
" autocmd BufRead,BufNewFile /tmp/neomutt* let g:goyo_width=100
" autocmd BufRead,BufNewFile /tmp/neomutt* :Goyo | set bg=dark
" autocmd BufRead,BufNewFile /tmp/neomutt* map ZZ :Goyo\|x!<CR>
" autocmd BufRead,BufNewFile /tmp/neomutt* map ZQ :Goyo\|q!<CR>

" MACHAKANN/VIM-HIGHLIGHTEDYANK : Briefly highlight yanked text for reassurance
let g:highlightedyank_highlight_duration = 300
let g:highlightedyank_max_lines = 1000

" NATHANAELKANE/VIM-INDENT-GUIDES : Visual indentation guide (<leader>ig)
let g:indent_guides_enable_on_vim_startup = 1
let g:indent_guides_auto_colors = 0
" }}}

" ========== SOME BASICS ==========

" Press K over any of these to learn what they do
	set encoding=utf-8
	set clipboard+=unnamedplus
	set path+=**
	syntax enable
	filetype plugin on
	" filetype indent off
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
	set wildmode=longest,list,full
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
	set nohlsearch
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
