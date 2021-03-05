" This is the key that precedes most of my custom shortcuts. I have it set to <Space>.
let mapleader = " "

" Source snippets file. I type a few letters, vim types hundreds. Mostly for LaTeX.
:so ~/.config/nvim/snippets.vim

"========================================
" PLUGINS
"========================================

" If you're new, line 13 is a `fold`. Folds are used to hide lines for the sake of readability.
" Type `za` on a fold to toggle it open or closed. Type `:h zf` for more.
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
      \   'rg --column --line-number --no-heading --color=always --smart-case -- '.shellescape(<q-args>), 1,
      \   fzf#vim#with_preview(), <bang>0)
" }}}
Plug 'jreybert/vimagit' " Manage git within Vim (:Magit)
Plug 'vimwiki/vimwiki' " Vim for note-taking (similar to Org mode in Emacs) (<leader>ww or `nvim -c VimwikiIndex` from terminal)
" {{{
    let g:vimwiki_folding='syntax'
    autocmd BufRead,BufNewFile *.md set concealcursor=n
" }}}
Plug 'tpope/vim-commentary' " Filetype-aware automatic commenting (gcc)
Plug 'tpope/vim-surround' " Quickly surround text objects with parentheses, quotation marks, etc
Plug 'terryma/vim-multiple-cursors' " Synchronised cursors at multiple locations. I use this with some snippets
Plug 'andymass/vim-matchup' " Extends Vim's ability to highlight matching parentheses
" {{{
    let g:matchup_matchparen_deferred = 1
" }}}
Plug 'takac/vim-hardtime' " Disable scrolling with hjlk, to force you to learn to move efficiently. Disabled by default
" {{{
    let g:hardtime_default_on = 0 " Make vim punish me for inefficient useage
    let g:hardtime_maxcount = 2 " 2j vs jj is not a saving. It's actually worse
" }}}
Plug 'glacambre/firenvim', { 'do': { _ -> firenvim#install(0) } } " Puts Vim in all text boxes on the interweb (need browser add-on)
Plug 'lambdalisue/fern.vim' " Visual file viewer (<leader>n)
" {{{
    let g:fern#default_hidden = 1

    map <leader>n :Fern<Space>.<Space>-drawer<Space>-toggle<CR>
    function! s:init_fern() abort
        nmap <buffer> H <Plug>(fern-action-open:split)
        nmap <buffer> V <Plug>(fern-action-open:vsplit)
        nmap <buffer> c <Plug>(fern-action-rename)
        nmap <buffer> d <Plug>(fern-action-move)
        nmap <buffer> y <Plug>(fern-action-new-copy)
        nmap <buffer> D <Plug>(fern-action-trash)
        nmap <buffer> zh <Plug>(fern-action-hidden-toggle)
        nmap <buffer> n <Plug>(fern-action-new-path)
        nmap <buffer> <Space> <Plug>(fern-action-mark)
    endfunction

    augroup fern-custom
        autocmd! *
        autocmd Filetype fern call s:init_fern()
    augroup END
" }}}
Plug 'dhruvasagar/vim-vinegar' " Make netrw (built in [bad] file viewer) a little better. You really don't need a file viewer anyway.

" Languages
Plug 'dense-analysis/ale' " Linting and fixing. Responsible for the errors and warnings in the gutter on the extreme left
" {{{
    let g:ale_enabled = 1
     " Run `pip install flake8 pylint yapf`
    let g:ale_linters = {
        \   'python' : ['flake8', 'pylint'],
        \   'latex' : ['chktex']
        \}

    let g:ale_fixers = {
        \   'python': ['yapf'],
        \   'sh': ['shfmt']
        \}

    nmap <F10> :ALEFix<CR>
" }}}
Plug 'lervag/vimtex' " Lots of useful LaTeX things
" {{{
    let g:vimtex_indent_enabled=0
    let g:vimtex_view_method='zathura'
    let g:vimtex_quickfix_mode=0
    set concealcursor=
    set conceallevel=2
    let g:vimtex_syntax_conceal={
        \ 'accents': 1,
        \ 'fancy': 0,
        \ 'greek': 1,
        \ 'math_bounds': 0,
        \ 'math_delimiters': 0,
        \ 'math_fracs': 0,
        \ 'math_super_sub': 1,
        \ 'math_symbols': 0,
        \ 'styles': 1,
        \}
    let g:vimtex_fold_enabled = 0
    let g:vimtex_fold_types = {
        \    'preamble' : {},
        \    'envs' : {
        \    'blacklist' : ['figure', 'table'],
        \    },
        \    }
" }}}

" Visual
Plug 'junegunn/goyo.vim' " Distraction-free mode (<leader>g)
" {{{
    " Goyo plugin makes text more readable when writing prose
    let g:goyo_width=100
    map <leader>g :Goyo \| set linebreak<CR>

    " Enable Goyo by default for mutt writting
    " autocmd BufRead,BufNewFile /tmp/neomutt* let g:goyo_width=100
    " autocmd BufRead,BufNewFile /tmp/neomutt* :Goyo | set bg=dark
    " autocmd BufRead,BufNewFile /tmp/neomutt* map ZZ :Goyo\|x!<CR>
    " autocmd BufRead,BufNewFile /tmp/neomutt* map ZQ :Goyo\|q!<CR>
" }}}
Plug 'itchyny/lightline.vim' " The status bar at the bottom (<leader>h)
" {{{
    let g:lightline = {
        \    'colorscheme': 'gruvpops',
        \    'active': {
            \    'left': [ [ 'mode', 'paste' ],
            \        [ 'relativepath', 'readonly' ] ],
            \    'right': [ [ 'lineinfo' ],
            \        [ 'percent' ],
            \        [ 'fileformat', 'fileencoding', 'filetype' ] ]
        \    },
        \    'component_function': {
            \    'relativepath': 'LightlineRelativepath',
            \    'readonly': 'LightlineReadonly',
            \    'fileformat': 'LightlineFileformat',
            \    'filetype': 'LightlineFiletype',
            \    'fileencoding': 'LightlineFileencoding',
        \    },
        \    'mode_map': {
            \    'n' : 'N',
            \    'i' : 'I',
            \    'R' : 'R',
            \    'v' : 'V',
            \    'V' : 'VL',
            \    "\<C-v>": 'VB',
            \    'c' : 'C',
            \    's' : 'S',
            \    'S' : 'SL',
            \    "\<C-s>": 'SB',
            \    't': 'T',
        \    },
        \    }

    function! LightlineRelativepath()
    let relativepath = expand('%:f') !=# '' ? expand('%:f') : '[No Name]'
    let modified = &modified ? ' [+]' : ''
    return relativepath . modified
    endfunction

    function! LightlineReadonly()
    return &readonly && &filetype !=# 'help' ? 'RO' : ''
    endfunction

    function! LightlineFileformat()
    return winwidth(0) > 70 ? &fileformat : ''
    endfunction

    function! LightlineFileencoding()
    return winwidth(0) > 70 ? &fileencoding : ''
    endfunction

    function! LightlineFiletype()
    return winwidth(0) > 70 ? (&filetype !=# '' ? &filetype : 'no ft') : ''
    endfunction
" }}}
Plug 'numirias/semshi', {'do': ':UpdateRemotePlugins'} " Extended python syntax highlighting
Plug 'machakann/vim-highlightedyank' " Briefly highlight yanked text for reassurance
" {{{
    let g:highlightedyank_highlight_duration = 300
	let g:highlightedyank_max_lines = 1000
" }}}
Plug 'ap/vim-css-color' " Highlight colour codes in the colour that they represent
" {{{
    let g:netrw_list_hide = '\(^\|\s\s\)\zs\.\S\+'
" }}}
Plug 'nathanaelkane/vim-indent-guides' " Visual indentation guide (<leader>ig)
" {{{
let g:indent_guides_enable_on_vim_startup = 1
" let g:indent_guides_start_level = 2
let g:indent_guides_auto_colors = 0
" }}}
call plug#end()

"========================================
" SOME BASICS
"========================================

" Press K over any of these to learn what they do

    set encoding=utf-8
    set title
    set mouse=
    set clipboard+=unnamedplus
    set path=.,,**
    set nocompatible
    syntax enable
    filetype plugin on
    filetype indent off
    set autoindent
    set expandtab
    set tabstop=4
    set shiftwidth=4
    set number relativenumber
    set hidden
    set foldenable
    set foldmethod=marker
    set fillchars=fold:~
    " set scrolloff=4
    set linebreak
    set noshowmode
    set noshowcmd
    set noruler
    set inccommand=nosplit
    set wildmode=longest,list,full
    set wildmenu
    set cursorline
    set splitbelow
    set splitright

" Searching
    " set ignorecase
    " set smartcase
    set incsearch
    " set nohlsearch
    nnoremap <Esc> :noh<CR><Esc>
    " Toggle highlighting of search results with <F3>
    nnoremap <F3> :set hlsearch!<CR>

" Colors
    set bg=dark
    set termguicolors
    set t_Co=256
    let g:gruvpops_italic = 1
    let g:gruvpops_clearbg = 1
    colorscheme gruvpops

" Persistent undo between vim sessions
    let vimDir = '$HOME/.config/nvim'
    " Add vimDir to runtimepath
    if stridx(&runtimepath, expand(vimDir)) == -1
        let &runtimepath.=','.vimDir
    endif
    " Keep undo history across sessions by storing it in a file
    if has('persistent_undo')
        let myUndoDir = expand(vimDir . '/undodir')
        call system('mkdir -p' . myUndoDir)
        let &undodir = myUndoDir
        set undofile
    endif

" Auto resize splits when terminal window is resized
    autocmd VimResized * wincmd =

"========================================
" FIX LITTLE NIGGLES
"========================================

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

"========================================
" BINDINGS
"========================================

" Toggle the bottom statusbar
    nnoremap <leader>h :call ToggleHiddenAll()<CR>
    set laststatus=2
    let s:hidden_all=0
    function! ToggleHiddenAll() " {{{
        if s:hidden_all==0
            let s:hidden_all=1
            set showmode
            set ruler
            set laststatus=0
            set noshowcmd
        else
            let s:hidden_all=0
            set noshowmode
            set noruler
            set laststatus=2
            set noshowcmd
        endif
    endfunction "}}}

" Replace all is aliased to S
    nnoremap S :%s//g<Left><Left>

" Clean up youtube-dl filenames (for use with vidir)
    nnoremap <C-S> :%s/-\S*\./\./g

" Spell-check set to <leader>o, 'o' for 'orthography'
    map <leader>o :setlocal spell! spelllang=en_gb<CR>

" Compile document, be it groff/LaTeX/markdown/etc. (External script required.)
    map <leader>c :w! \| !compiler "<c-r>%"<CR>

" Open corresponding .pdf/.html. (External script required.)
    map <leader>p :!opout <c-r>%<CR><CR>

" Notify-send word count. (External script required.)
    map <leader>w :!wdcount <c-r>%<CR><CR>

" Check file with shellcheck
    map <leader>s :!clear && shellcheck -x %<CR>

" Open LaTeX bibliography file in split
    map <leader>bb :vsp<space>$BIB<CR>

" Open groff bibliography file in split
    map <leader>br :vsp<space>$REFER<CR>

" Save file as sudo on files that require root permission
    cnoremap w!! execute 'silent! write !sudo tee % >/dev/null' <bar> edit!

" Run text object as an EX command.  I use this in Vimwiki to link non-
" markdown files by adding a line like 'tabedit ~/path/to/tex/file' and
" using <leader>ee execute the current line.
    function! s:DoAction(algorithm,type) "{{{
        " backup settings that we will change
        let sel_save = &selection
        let cb_save = &clipboard
        " make selection and clipboard work the way we need
        set selection=inclusive clipboard-=unnamed clipboard-=unnamedplus
        " backup the unnamed register, which we will be yanking into
        let reg_save = @@
        " yank the relevant text, and also set the visual selection (which will be reused if the text
        " needs to be replaced)
        if a:type =~ '^\d\+$'
        " if type is a number, then select that many lines
        silent exe 'normal! V'.a:type.'$y'
        elseif a:type =~ '^.$'
        " if type is 'v', 'V', or '<C-V>' (i.e. 0x16) then reselect the visual region
        silent exe "normal! `<" . a:type . "`>y"
        elseif a:type == 'line'
        " line-based text motion
        silent exe "normal! '[V']y"
        elseif a:type == 'block'
        " block-based text motion
        silent exe "normal! `[\<C-V>`]y"
        else
        " char-based text motion
        silent exe "normal! `[v`]y"
        endif
        " call the user-defined function, passing it the contents of the unnamed register
        let repl = s:{a:algorithm}(@@)
        " if the function returned a value, then replace the text
        if type(repl) == 1
        " put the replacement text into the unnamed register, and also set it to be a
        " characterwise, linewise, or blockwise selection, based upon the selection type of the
        " yank we did above
        call setreg('@', repl, getregtype('@'))
        " relect the visual region and paste
        normal! gvp
        endif
        " restore saved settings and register value
        let @@ = reg_save
        let &selection = sel_save
        let &clipboard = cb_save
    endfunction

    function! s:ActionOpfunc(type)
        return s:DoAction(s:encode_algorithm, a:type)
    endfunction

    function! s:ActionSetup(algorithm)
        let s:encode_algorithm = a:algorithm
        let &opfunc = matchstr(expand('<sfile>'), '<SNR>\d\+_').'ActionOpfunc'
    endfunction

    function! MapAction(algorithm, key)
        exe 'nnoremap <silent> <Plug>actions'    .a:algorithm.' :<C-U>call <SID>ActionSetup("'.a:algorithm.'")<CR>g@'
        exe 'xnoremap <silent> <Plug>actions'    .a:algorithm.' :<C-U>call <SID>DoAction("'.a:algorithm.'",visualmode())<CR>'
        exe 'nnoremap <silent> <Plug>actionsLine'.a:algorithm.' :<C-U>call <SID>DoAction("'.a:algorithm.'",v:count1)<CR>'
        exe 'nmap '.a:key.'  <Plug>actions'.a:algorithm
        exe 'xmap '.a:key.'  <Plug>actions'.a:algorithm
        exe 'nmap '.a:key.a:key[strlen(a:key)-1].' <Plug>actionsLine'.a:algorithm
    endfunction
    function! s:ExecString(str)
        exe a:str
    endfunction "}}}
    call MapAction('ExecString', '<leader>e')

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

" Allow mistakes
    cnoreabbrev W! w!
    cnoreabbrev Q! q!
    cnoreabbrev Qall! qall!
    cnoreabbrev Wq wq
    cnoreabbrev Wa wa
    cnoreabbrev wQ wq
    cnoreabbrev WQ wq
    cnoreabbrev W w
    cnoreabbrev Q q
    cnoreabbrev Qall qall

" Import a template
    nnoremap <leader>tl :-1read<Space>$HOME/.local/share/templates/article.tex<CR>:set<Space>filetype=tex<CR>/^\\title<CR>f{a
    nnoremap <leader>tb :-1read<Space>$HOME/.local/share/templates/beamer.tex<CR>:set<Space>filetype=tex<CR>/^\\title<CR>f{a
    nnoremap <leader>tg :-1read<Space>$HOME/.local/share/templates/article.ms<CR>:set<Space>filetype=groff<CR>/^\.TL<CR>ji
    nnoremap <leader>th :-1read<Space>$HOME/.local/share/templates/file.html<CR>:set<Space>filetype=html<CR>3jf>a

" Automatically add closing parentheses. I find this annoying, but you might like it
    " inoremap ( ()<Left>
    " inoremap <expr> ) strpart(getline('.'), col('.')-1, 1) = ")" ? "\<Right>" : ")"
    " inoremap [ []<Left>
    " inoremap <expr> ] strpart(getline('.'), col('.')-1, 1) = "]" ? "\<Right>" : "]"
    " inoremap { {}<Left>
    " inoremap <expr> } strpart(getline('.'), col('.')-1, 1) = "}" ? "\<Right>" : "}"

" Reload Vim config
    nnoremap <leader>r :so $MYVIMRC<CR>

"========================================
" MAKE VIM DO STUFF AUTOMATICALLY
"========================================

" Ensure files are read as what I want
    let g:vimwiki_ext2syntax = {'.Rmd': 'markdown', '.rmd': 'markdown','.md': 'markdown', '.markdown': 'markdown', '.mdown': 'markdown'}
    let g:vimwiki_list = [{'path': '~/dox/.vimwiki', 'syntax': 'markdown', 'ext': '.md', 'custom_wiki2html': 'vimwiki_markdown'}]
    autocmd BufRead,BufNewFile /tmp/calcurse*,~/.calcurse/notes/* set filetype=markdown
    autocmd BufRead,BufNewFile *.ms,*.me,*.mom,*.man set filetype=groff
    autocmd BufRead,BufNewFile *.tex set filetype=tex

" Automatically deletes all trailing whitespace and blank lines at end of file on save
    autocmd BufWritePre * %s/\s\+$//e
    autocmd BufWritePre * %s/\n\+\%$//e
    autocmd BufWritePre *.[ch] %s/\%$/\r/e

" Runs a script that cleans out tex build files whenever I close out of a .tex file. (Requires external script.)
    autocmd VimLeave *.tex !texclear %

" Run xrdb whenever Xdefaults or Xresources are updated
    autocmd BufRead,BufNewFile xresources,xdefaults set filetype=xdefaults
    autocmd BufWritePost Xresources,Xdefaults,xresources,xdefaults !xrdb %

" Run make after editing dwmblocks config.h
    autocmd BufWritePost ~/.local/src/dwmblocks/config.h !cd ~/.local/src/dwmblocks/; sudo make install && { killall -q dwmblocks;setsid -f dwmblocks }

" When shortcut files are updated, renew bash and ranger configs with new material. (Requires external script.)
    autocmd BufWritePost bm-files,bm-dirs !shortcuts

" Restart dunst when dunstrc updated
    autocmd BufWritePost dunstrc !killall -q dunst;setsid dunst &

" Turns off highlighting on changed code, so the changed line is highlighted but the changed text stands out on the line and is readable
if &diff
    highlight! link DiffText MatchParen
endif
