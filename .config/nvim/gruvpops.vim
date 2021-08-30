" Supporting code -------------------------------------------------------------
" Initialisation: {{{

if version > 580
  hi clear
  if exists("syntax_on")
    syntax reset
  endif
endif

let g:colors_name='gruvpops'

if !(has('termguicolors') && &termguicolors) && !has('gui_running') && &t_Co != 256
  finish
endif

" }}}
" Global Settings: {{{

if !exists('g:gruvpops_bold')
  let g:gruvpops_bold=1
endif
if !exists('g:gruvpops_italic')
  if has('gui_running') || $TERM_ITALICS == 'true'
    let g:gruvpops_italic=1
  else
    let g:gruvpops_italic=0
  endif
endif
if !exists('g:gruvpops_undercurl')
  let g:gruvpops_undercurl=1
endif
if !exists('g:gruvpops_underline')
  let g:gruvpops_underline=1
endif
if !exists('g:gruvpops_inverse')
  let g:gruvpops_inverse=1
endif

if !exists('g:gruvpops_guisp_fallback') || index(['fg', 'bg'], g:gruvpops_guisp_fallback) == -1
  let g:gruvpops_guisp_fallback='NONE'
endif

if !exists('g:gruvpops_improved_strings')
  let g:gruvpops_improved_strings=0
endif

if !exists('g:gruvpops_improved_warnings')
  let g:gruvpops_improved_warnings=0
endif

if !exists('g:gruvpops_termcolors')
  let g:gruvpops_termcolors=256
endif

if !exists('g:gruvpops_invert_indent_guides')
  let g:gruvpops_invert_indent_guides=0
endif

if exists('g:gruvpops_contrast')
  echo 'g:gruvpops_contrast is deprecated; use g:gruvpops_contrast_light and g:gruvpops_contrast_dark instead'
endif

if !exists('g:gruvpops_contrast_dark')
  let g:gruvpops_contrast_dark='medium'
endif

if !exists('g:gruvpops_contrast_light')
  let g:gruvpops_contrast_light='medium'
endif

let s:is_dark=(&background == 'dark')

" }}}
" Palette: {{{

" setup palette dictionary
let s:gb = {}

" fill it with absolute colors
let s:gb.dark0_hard  = ['#131111', 234]     " 29-32-33
" let s:gb.dark0       = ['#282626', 235]     " 40-40-40
let s:gb.dark0       = ['#191717', 235]     " 40-40-40
let s:gb.dark0_soft  = ['#222020', 236]     " 50-48-47
let s:gb.dark1       = ['#292727', 237]     " 60-56-54
let s:gb.dark2       = ['#443c39', 239]     " 80-73-69
let s:gb.dark3       = ['#665c54', 241]     " 102-92-84
let s:gb.dark4       = ['#7c6f64', 243]     " 124-111-100
let s:gb.dark4_256   = ['#7c6f64', 243]     " 124-111-100

let s:gb.gray_245    = ['#928374', 245]     " 146-131-116
let s:gb.gray_244    = ['#928374', 244]     " 146-131-116

let s:gb.light0_hard = ['#f9f5d7', 230]     " 249-245-215
let s:gb.light0      = ['#fbf1c7', 229]     " 253-244-193
let s:gb.light0_soft = ['#f2e5bc', 228]     " 242-229-188
let s:gb.light1      = ['#ebdbb2', 223]     " 235-219-178
let s:gb.light2      = ['#d5c4a1', 250]     " 213-196-161
let s:gb.light3      = ['#bdae93', 248]     " 189-174-147
let s:gb.light4      = ['#a89984', 246]     " 168-153-132
let s:gb.light4_256  = ['#a89984', 246]     " 168-153-132

let s:gb.bright_red     = ['#ea6962', 167]     " 251-73-52
let s:gb.bright_green   = ['#7cd87c', 142]     " 184-187-38
let s:gb.bright_yellow  = ['#ffb64d', 214]     " 250-189-47
let s:gb.bright_blue    = ['#7daea3', 109]     " 131-165-152
let s:gb.bright_purple  = ['#d3869b', 175]     " 211-134-155
let s:gb.bright_aqua    = ['#89b482', 108]     " 142-192-124
let s:gb.bright_orange  = ['#f28534', 208]     " 254-128-25

let s:gb.neutral_red    = ['#cc241d', 124]     " 204-36-29
let s:gb.neutral_green  = ['#aee486', 106]     " 152-151-26
let s:gb.neutral_yellow = ['#d79921', 172]     " 215-153-33
let s:gb.neutral_blue   = ['#458588', 66]      " 69-133-136
let s:gb.neutral_purple = ['#b16286', 132]     " 177-98-134
let s:gb.neutral_aqua   = ['#689d6a', 72]      " 104-157-106
let s:gb.neutral_orange = ['#d65d0e', 166]     " 214-93-14

let s:gb.faded_red      = ['#e77263', 88]      " 157-0-6
let s:gb.faded_green    = ['#79740e', 100]     " 121-116-14
let s:gb.faded_yellow   = ['#b57614', 136]     " 181-118-20
let s:gb.faded_blue     = ['#90c3d5', 24]      " 7-102-120
let s:gb.faded_purple   = ['#ce99de', 96]      " 143-63-113
let s:gb.faded_aqua     = ['#427b58', 66]      " 66-123-88
let s:gb.faded_orange   = ['#af3a03', 130]     " 175-58-3

let s:gb.header_1  = ['#ffb64d', 167]     " 251-73-52
let s:gb.header_2  = ['#f38b35', 142]     " 184-187-38
let s:gb.header_3  = ['#ee5634', 214]     " 250-189-47
let s:gb.header_4  = ['#e24b81', 109]     " 131-165-152
let s:gb.header_5  = ['#e25ad1', 175]     " 211-134-155
let s:gb.header_6  = ['#bd7ed8', 108]     " 142-192-124
" }}}
" Setup Emphasis: {{{

let s:bold = 'bold,'
if g:gruvpops_bold == 0
  let s:bold = ''
endif

let s:italic = 'italic,'
if g:gruvpops_italic == 0
  let s:italic = ''
endif

let s:underline = 'underline,'
if g:gruvpops_underline == 0
  let s:underline = ''
endif

let s:undercurl = 'undercurl,'
if g:gruvpops_undercurl == 0
  let s:undercurl = ''
endif

let s:inverse = 'inverse,'
if g:gruvpops_inverse == 0
  let s:inverse = ''
endif

" }}}
" Setup Colors: {{{

let s:vim_bg = ['bg', 'bg']
let s:vim_fg = ['fg', 'fg']
let s:none = ['NONE', 'NONE']

" determine relative colors
if s:is_dark
  let s:bg0  = s:gb.dark0_hard
  let s:bg01 = s:gb.dark0
  let s:bg1  = s:gb.dark1
  let s:bg2  = s:gb.dark2
  let s:bg3  = s:gb.dark3
  let s:bg4  = s:gb.dark4

  let s:gray = s:gb.gray_245

  let s:fg0 = s:gb.light0
  let s:fg1 = s:gb.light1
  let s:fg2 = s:gb.light2
  let s:fg3 = s:gb.light3
  let s:fg4 = s:gb.light4

  let s:fg4_256 = s:gb.light4_256

  let s:red    = s:gb.bright_red
  let s:green  = s:gb.bright_green
  let s:yellow = s:gb.bright_yellow
  let s:blue   = s:gb.bright_blue
  let s:purple = s:gb.bright_purple
  let s:aqua   = s:gb.bright_aqua
  let s:orange = s:gb.bright_orange


  let s:mdh1 = s:gb.header_1
  let s:mdh2 = s:gb.header_2
  let s:mdh3 = s:gb.header_3
  let s:mdh4 = s:gb.header_4
  let s:mdh5 = s:gb.header_5
  let s:mdh6 = s:gb.header_6
else
  let s:bg0  = s:gb.light0
  if g:gruvpops_contrast_light == 'soft'
    let s:bg0  = s:gb.light0_soft
  elseif g:gruvpops_contrast_light == 'hard'
    let s:bg0  = s:gb.light0_hard
  endif

  let s:bg01 = s:gb.light1
  let s:bg1  = s:gb.light1
  let s:bg2  = s:gb.light2
  let s:bg3  = s:gb.light3
  let s:bg4  = s:gb.light4

  let s:gray = s:gb.gray_244

  let s:fg0 = s:gb.dark0
  let s:fg1 = s:gb.dark1
  let s:fg2 = s:gb.dark2
  let s:fg3 = s:gb.dark3
  let s:fg4 = s:gb.dark4

  let s:fg4_256 = s:gb.dark4_256

  let s:red    = s:gb.faded_red
  let s:green  = s:gb.faded_green
  let s:yellow = s:gb.faded_yellow
  let s:blue   = s:gb.faded_blue
  let s:purple = s:gb.faded_purple
  let s:aqua   = s:gb.faded_aqua
  let s:orange = s:gb.faded_orange
endif

" reset to 16 colors fallback
if g:gruvpops_termcolors == 16
  let s:bg0[1]    = 0
  let s:fg4[1]    = 7
  let s:gray[1]   = 8
  let s:red[1]    = 9
  let s:green[1]  = 10
  let s:yellow[1] = 11
  let s:blue[1]   = 12
  let s:purple[1] = 13
  let s:aqua[1]   = 14
  let s:fg1[1]    = 15
endif

" save current relative colors back to palette dictionary
let s:gb.bg0 = s:bg0
let s:gb.bg1 = s:bg1
let s:gb.bg2 = s:bg2
let s:gb.bg3 = s:bg3
let s:gb.bg4 = s:bg4

let s:gb.gray = s:gray

let s:gb.fg0 = s:fg0
let s:gb.fg1 = s:fg1
let s:gb.fg2 = s:fg2
let s:gb.fg3 = s:fg3
let s:gb.fg4 = s:fg4

let s:gb.fg4_256 = s:fg4_256

let s:gb.red    = s:red
let s:gb.green  = s:green
let s:gb.yellow = s:yellow
let s:gb.blue   = s:blue
let s:gb.purple = s:purple
let s:gb.aqua   = s:aqua
let s:gb.orange = s:orange

" }}}
" Setup Terminal Colors For Neovim: {{{

if has('nvim')
  let g:terminal_color_0 = s:bg0[0]
  let g:terminal_color_8 = s:gray[0]

  let g:terminal_color_1 = s:gb.neutral_red[0]
  let g:terminal_color_9 = s:red[0]

  let g:terminal_color_2 = s:gb.neutral_green[0]
  let g:terminal_color_10 = s:green[0]

  let g:terminal_color_3 = s:gb.neutral_yellow[0]
  let g:terminal_color_11 = s:yellow[0]

  let g:terminal_color_4 = s:gb.neutral_blue[0]
  let g:terminal_color_12 = s:blue[0]

  let g:terminal_color_5 = s:gb.neutral_purple[0]
  let g:terminal_color_13 = s:purple[0]

  let g:terminal_color_6 = s:gb.neutral_aqua[0]
  let g:terminal_color_14 = s:aqua[0]

  let g:terminal_color_7 = s:fg4[0]
  let g:terminal_color_15 = s:fg1[0]
endif

" }}}
" Overload Setting: {{{

let s:hls_cursor = s:orange
if exists('g:gruvpops_hls_cursor')
  let s:hls_cursor = get(s:gb, g:gruvpops_hls_cursor)
endif

let s:number_column = s:none
if exists('g:gruvpops_number_column')
  let s:number_column = get(s:gb, g:gruvpops_number_column)
endif

let s:sign_column = s:bg1

if exists('g:gitgutter_override_sign_column_highlight') &&
      \ g:gitgutter_override_sign_column_highlight == 1
  let s:sign_column = s:number_column
else
  let g:gitgutter_override_sign_column_highlight = 0

  if exists('g:gruvpops_sign_column')
    let s:sign_column = get(s:gb, g:gruvpops_sign_column)
  endif
endif

let s:color_column = s:bg1
if exists('g:gruvpops_color_column')
  let s:color_column = get(s:gb, g:gruvpops_color_column)
endif

let s:vert_split = s:bg1
if exists('g:gruvpops_vert_split')
  let s:vert_split = get(s:gb, g:gruvpops_vert_split)
endif

let s:invert_signs = ''
if exists('g:gruvpops_invert_signs')
  if g:gruvpops_invert_signs == 1
    let s:invert_signs = s:inverse
  endif
endif

let s:invert_selection = s:inverse
if exists('g:gruvpops_invert_selection')
  if g:gruvpops_invert_selection == 0
    let s:invert_selection = ''
  endif
endif

let s:invert_tabline = ''
if exists('g:gruvpops_invert_tabline')
  if g:gruvpops_invert_tabline == 1
    let s:invert_tabline = s:inverse
  endif
endif

let s:italicize_comments = s:italic
if exists('g:gruvpops_italicize_comments')
  if g:gruvpops_italicize_comments == 0
    let s:italicize_comments = ''
  endif
endif

let s:italicize_strings = ''
if exists('g:gruvpops_italicize_strings')
  if g:gruvpops_italicize_strings == 1
    let s:italicize_strings = s:italic
  endif
endif

" }}}
" Highlighting Function: {{{

function! s:HL(group, fg, ...)
  " Arguments: group, guifg, guibg, gui, guisp

  " foreground
  let fg = a:fg

  " background
  if a:0 >= 1
    let bg = a:1
  else
    let bg = s:none
  endif

  " emphasis
  if a:0 >= 2 && strlen(a:2)
    let emstr = a:2
  else
    let emstr = 'NONE,'
  endif

  " special fallback
  if a:0 >= 3
    if g:gruvpops_guisp_fallback != 'NONE'
      let fg = a:3
    endif

    " bg fallback mode should invert higlighting
    if g:gruvpops_guisp_fallback == 'bg'
      let emstr .= 'inverse,'
    endif
  endif

  let histring = [ 'hi', a:group,
        \ 'guifg=' . fg[0], 'ctermfg=' . fg[1],
        \ 'guibg=' . bg[0], 'ctermbg=' . bg[1],
        \ 'gui=' . emstr[:-2], 'cterm=' . emstr[:-2]
        \ ]

  " special
  if a:0 >= 3
    call add(histring, 'guisp=' . a:3[0])
  endif

  execute join(histring, ' ')
endfunction

" }}}
" Gruvpops Hi Groups: {{{

" memoize common hi groups
call s:HL('GruvpopsFg0', s:fg0)
call s:HL('GruvpopsFg1', s:fg1)
call s:HL('GruvpopsFg2', s:fg2)
call s:HL('GruvpopsFg3', s:fg3)
call s:HL('GruvpopsFg4', s:fg4)
call s:HL('GruvpopsGray', s:gray)
call s:HL('GruvpopsBg0', s:bg0)
call s:HL('GruvpopsBg1', s:bg1)
call s:HL('GruvpopsBg2', s:bg2)
call s:HL('GruvpopsBg3', s:bg3)
call s:HL('GruvpopsBg4', s:bg4)

call s:HL('GruvpopsRed', s:red)
call s:HL('GruvpopsRedBold', s:red, s:none, s:bold)
call s:HL('GruvpopsGreen', s:green)
call s:HL('GruvpopsGreenBold', s:green, s:none, s:bold)
call s:HL('GruvpopsYellow', s:yellow)
call s:HL('GruvpopsYellowBold', s:yellow, s:none, s:bold)
call s:HL('GruvpopsBlue', s:blue)
call s:HL('GruvpopsBlueBold', s:blue, s:none, s:bold)
call s:HL('GruvpopsPurple', s:purple)
call s:HL('GruvpopsPurpleBold', s:purple, s:none, s:bold)
call s:HL('GruvpopsAqua', s:aqua)
call s:HL('GruvpopsAquaBold', s:aqua, s:none, s:bold)
call s:HL('GruvpopsOrange', s:orange)
call s:HL('GruvpopsOrangeBold', s:orange, s:none, s:bold)

call s:HL('GruvpopsRedSign', s:red, s:sign_column, s:invert_signs)
call s:HL('GruvpopsGreenSign', s:green, s:sign_column, s:invert_signs)
call s:HL('GruvpopsYellowSign', s:yellow, s:sign_column, s:invert_signs)
call s:HL('GruvpopsBlueSign', s:blue, s:sign_column, s:invert_signs)
call s:HL('GruvpopsPurpleSign', s:purple, s:sign_column, s:invert_signs)
call s:HL('GruvpopsAquaSign', s:aqua, s:sign_column, s:invert_signs)

call s:HL('GruvpopsAquaUL', s:aqua, s:none, s:underline)

call s:HL('GruvpopsHeader1', s:mdh1, s:none, s:bold)
call s:HL('GruvpopsHeader2', s:mdh2, s:none, s:bold)
call s:HL('GruvpopsHeader3', s:mdh3, s:none, s:bold)
call s:HL('GruvpopsHeader4', s:mdh4, s:none, s:bold)
call s:HL('GruvpopsHeader5', s:mdh5, s:none, s:bold)
call s:HL('GruvpopsHeader6', s:mdh6, s:none, s:bold)
" }}}

" Vanilla colorscheme ---------------------------------------------------------
" General UI: {{{

" Normal text
call s:HL('Normal', s:fg1, s:bg0)

" Correct background (see issue #7):
" --- Problem with changing between dark and light on 256 color terminal
" --- https://github.com/morhetz/gruvbox/issues/7
if s:is_dark
  set background=dark
else
  set background=light
endif

if version >= 700
  " Screen line that the cursor is
  call s:HL('CursorLine', s:none, s:bg01)
  " Screen column that the cursor is
  hi! link CursorColumn CursorLine

  " Tab pages line filler
  call s:HL('TabLineFill', s:bg4, s:bg1, s:invert_tabline)
  " Active tab page label
  call s:HL('TabLineSel', s:green, s:bg1, s:invert_tabline)
  " Not active tab page label
  hi! link TabLine TabLineFill

  " Match paired bracket under the cursor
  call s:HL('MatchParen', s:red, s:bg2, s:bold)
endif

if version >= 703
  " Highlighted screen columns
  call s:HL('ColorColumn',  s:none, s:color_column)

  " Concealed element: \lambda → λ
  call s:HL('Conceal', s:blue, s:none)

  " Line number of CursorLine
  call s:HL('CursorLineNr', s:yellow, s:bg1, s:bold)
endif

hi! link NonText GruvpopsBg2
hi! link SpecialKey GruvpopsBg2

call s:HL('Visual',    s:none,  s:bg3, s:invert_selection)
hi! link VisualNOS Visual

call s:HL('Search',    s:yellow, s:bg0, s:inverse)
call s:HL('IncSearch', s:hls_cursor, s:bg0, s:inverse)

call s:HL('Underlined', s:blue, s:none, s:underline)

call s:HL('StatusLine',   s:bg1, s:fg3, s:inverse)
call s:HL('StatusLineNC', s:bg1, s:bg3, s:inverse)

" The column separating vertically split windows
call s:HL('VertSplit', s:bg2, s:none)

" Current match in wildmenu completion
call s:HL('WildMenu', s:blue, s:bg2, s:bold)

" Directory names, special names in listing
hi! link Directory GruvpopsGreenBold

" Titles for output from :set all, :autocmd, etc.
hi! link Title GruvpopsGreenBold

" Error messages on the command line
call s:HL('ErrorMsg',   s:bg0, s:red, s:bold)
" More prompt: -- More --
hi! link MoreMsg GruvpopsYellowBold
" Current mode message: -- INSERT --
hi! link ModeMsg GruvpopsYellowBold
" 'Press enter' prompt and yes/no questions
hi! link Question GruvpopsOrangeBold
" Warning messages
hi! link WarningMsg GruvpopsRedBold

" }}}
" Gutter: {{{

" Line number for :number and :# commands
call s:HL('LineNr', s:bg4, s:number_column)

" Column where signs are displayed
call s:HL('SignColumn', s:none, s:sign_column)

" Line used for closed folds
call s:HL('Folded', s:fg3, s:none, s:italic)
" Column where folds are displayed
call s:HL('FoldColumn', s:fg3, s:none, s:italic)

" }}}
" Cursor: {{{

" Character under cursor
call s:HL('Cursor', s:none, s:none, s:inverse)
" Visual mode cursor, selection
hi! link vCursor Cursor
" Input moder cursor
hi! link iCursor Cursor
" Language mapping cursor
hi! link lCursor Cursor

" }}}
" Syntax Highlighting: {{{

if g:gruvpops_improved_strings == 0
  hi! link Special GruvpopsOrange
else
  call s:HL('Special', s:orange, s:bg1, s:italicize_strings)
endif

call s:HL('Comment', s:gray, s:none, s:italicize_comments)
call s:HL('Todo', s:vim_fg, s:vim_bg, s:bold . s:italic)
call s:HL('Error', s:red, s:vim_bg, s:bold . s:inverse)

" Generic statement
hi! link Statement GruvpopsRed
" if, then, else, endif, swicth, etc.
hi! link Conditional GruvpopsRed
" for, do, while, etc.
hi! link Repeat GruvpopsRed
" case, default, etc.
hi! link Label GruvpopsRed
" try, catch, throw
hi! link Exception GruvpopsRed
" sizeof, "+", "*", etc.
hi! link Operator Normal
" Any other keyword
hi! link Keyword GruvpopsRed

" Variable name
hi! link Identifier GruvpopsBlue
" Function name
hi! link Function GruvpopsGreenBold

" Generic preprocessor
hi! link PreProc GruvpopsAqua
" Preprocessor #include
hi! link Include GruvpopsAqua
" Preprocessor #define
hi! link Define GruvpopsAqua
" Same as Define
hi! link Macro GruvpopsAqua
" Preprocessor #if, #else, #endif, etc.
hi! link PreCondit GruvpopsAqua

" Generic constant
hi! link Constant GruvpopsPurple
" Character constant: 'c', '/n'
hi! link Character GruvpopsPurple
" String constant: "this is a string"
if g:gruvpops_improved_strings == 0
  call s:HL('String',  s:green, s:none, s:italicize_strings)
else
  call s:HL('String',  s:fg1, s:bg1, s:italicize_strings)
endif
" Boolean constant: TRUE, false
hi! link Boolean GruvpopsPurple
" Number constant: 234, 0xff
hi! link Number GruvpopsPurple
" Floating point constant: 2.3e10
hi! link Float GruvpopsPurple

" Generic type
hi! link Type GruvpopsYellow
" static, register, volatile, etc
hi! link StorageClass GruvpopsOrange
" struct, union, enum, etc.
hi! link Structure GruvpopsAqua
" typedef
hi! link Typedef GruvpopsYellow

" }}}
" Completion Menu: {{{

if version >= 700
  " Popup menu: normal item
  call s:HL('Pmenu', s:fg1, s:bg1)
  " Popup menu: selected item
  call s:HL('PmenuSel', s:bg2, s:blue, s:bold)
  " Popup menu: scrollbar
  call s:HL('PmenuSbar', s:gray, s:bg1)
  " Popup menu: scrollbar thumb
  call s:HL('PmenuThumb', s:none, s:bg2)
endif

" }}}
" Diffs: {{{

call s:HL('DiffDelete', s:red, s:bg0, s:inverse)
call s:HL('DiffAdd',    s:green, s:bg0, s:inverse)
"call s:HL('DiffChange', s:bg0, s:blue)
"call s:HL('DiffText',   s:bg0, s:yellow)

" Alternative setting
call s:HL('DiffChange', s:aqua, s:bg0, s:inverse)
call s:HL('DiffText',   s:yellow, s:bg0, s:inverse)

" }}}
" Spelling: {{{

if has("spell")
  " Not capitalised word, or compile warnings
  if g:gruvpops_improved_warnings == 0
    call s:HL('SpellCap',   s:bg0, s:blue, s:bold, s:red)
  else
    call s:HL('SpellCap',   s:bg0, s:blue, s:bold . s:italic)
  endif
  " Not recognized word
  call s:HL('SpellBad',   s:bg0, s:red, s:bold, s:blue)
  " Wrong spelling for selected region
  call s:HL('SpellLocal', s:bg0, s:green, s:bold, s:aqua)
  " Rare word
  call s:HL('SpellRare',  s:none, s:none, s:undercurl, s:purple)
endif

" }}}

" Plugin specific -------------------------------------------------------------
" IndentBlankLine: {{{
hi IndentBlanklineChar guifg=#484646 gui=nocombine
" }}}
" GitGutter: {{{

hi! link GitGutterAdd GruvpopsGreenSign
hi! link GitGutterChange GruvpopsAquaSign
hi! link GitGutterDelete GruvpopsRedSign
hi! link GitGutterChangeDelete GruvpopsAquaSign

" }}}
" Netrw: {{{

hi! link netrwDir GruvpopsAqua
hi! link netrwClassify GruvpopsAqua
hi! link netrwLink GruvpopsGray
hi! link netrwSymLink GruvpopsFg1
hi! link netrwExe GruvpopsYellow
hi! link netrwComment GruvpopsGray
hi! link netrwList GruvpopsBlue
hi! link netrwHelpCmd GruvpopsAqua
hi! link netrwCmdSep GruvpopsFg3
hi! link netrwVersion GruvpopsGreen

" }}}
" Vim Multiple Cursors: {{{

call s:HL('multiple_cursors_cursor', s:none, s:none, s:inverse)
call s:HL('multiple_cursors_visual', s:none, s:bg2)

" }}}
" Vimwiki: {{{

hi! link VimwikiHeader1 GruvpopsHeader1
hi! link VimwikiHeader2 GruvpopsHeader2
hi! link VimwikiHeader3 GruvpopsHeader3
hi! link VimwikiHeader4 GruvpopsHeader4
hi! link VimwikiHeader5 GruvpopsHeader5
hi! link VimwikiHeader6 GruvpopsHeader6
hi! link VimwikiHeaderChar GruvpopsBg2
hi! link VimwikiLink GruvpopsAquaUL
hi! link VimwikiCode GruvpopsGreen

" }}}
" Illuminate: {{{
call s:HL('illuminatedWord', s:yellow, s:bg1, s:bold)
call s:HL('illuminatedCurWord', s:none, s:none)
" }}}
" ft_begin: NvimTree {{{
" https://github.com/kyazdani42/nvim-tree.lua
highlight! link NvimTreeSymlink GruvpopsFg1
highlight! link NvimTreeFolderName GruvpopsGreen
highlight! link NvimTreeRootFolder GruvpopsGrey
highlight! link NvimTreeFolderIcon GruvpopsOrange
highlight! link NvimTreeEmptyFolderName GruvpopsGreen
highlight! link NvimTreeOpenedFolderName GruvpopsGreen
highlight! link NvimTreeExecFile GruvpopsFg1
highlight! link NvimTreeOpenedFile GruvpopsFg1
highlight! link NvimTreeSpecialFile GruvpopsFg1
highlight! link NvimTreeImageFile GruvpopsFg1
highlight! link NvimTreeMarkdownFile GruvpopsFg1
highlight! link NvimTreeIndentMarker GruvpopsGrey
highlight! link NvimTreeGitDirty GruvpopsYellow
highlight! link NvimTreeGitStaged GruvpopsBlue
highlight! link NvimTreeGitMerge GruvpopsOrange
highlight! link NvimTreeGitRenamed GruvpopsPurple
highlight! link NvimTreeGitNew GruvpopsAqua
highlight! link NvimTreeGitDeleted GruvpopsRed
" ft_end }}}
" Neogit: {{{
call s:HL('NeogitDiffAddHighlight', s:none, s:bg01, s:bold)
call s:HL('NeogitDiffDeleteHighlight', s:none, s:bg01, s:bold)
call s:HL('NeogitDiffContextHighlight', s:none, s:bg01)
call s:HL('NeogitHunkHeader', s:yellow, s:bg1)
call s:HL('NeogitHunkHeaderHighlight', s:yellow, s:bg1, s:bold)
" }}}

" Functions -------------------------------------------------------------------
" Search Highlighting Cursor {{{

function! GruvpopsHlsShowCursor()
  call s:HL('Cursor', s:bg0, s:hls_cursor)
endfunction

function! GruvpopsHlsHideCursor()
  call s:HL('Cursor', s:none, s:none, s:inverse)
endfunction

" }}}

" vim: set sw=2 ts=2 sts=2 et tw=80 ft=vim fdm=marker:


if exists('g:gruvpops_clearbg')
    if g:gruvpops_clearbg == 1
        highlight Normal ctermbg=NONE
        highlight Normal guibg=NONE
    endif
endif
