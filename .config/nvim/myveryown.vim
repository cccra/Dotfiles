" -----------------------------------------------------------------------------
" File: myveryown.vim
" Description: Retro groove color scheme for Vim
" Author: morhetz <morhetz@gmail.com>
" Source: https://github.com/morhetz/myveryown
" Last Modified: 12 Aug 2017
" -----------------------------------------------------------------------------

" Supporting code -------------------------------------------------------------
" Initialisation: {{{

if version > 580
  hi clear
  if exists("syntax_on")
    syntax reset
  endif
endif

let g:colors_name='myveryown'

if !(has('termguicolors') && &termguicolors) && !has('gui_running') && &t_Co != 256
  finish
endif

" }}}
" Global Settings: {{{

if !exists('g:myveryown_bold')
  let g:myveryown_bold=1
endif
if !exists('g:myveryown_italic')
  if has('gui_running') || $TERM_ITALICS == 'true'
    let g:myveryown_italic=1
  else
    let g:myveryown_italic=0
  endif
endif
if !exists('g:myveryown_undercurl')
  let g:myveryown_undercurl=1
endif
if !exists('g:myveryown_underline')
  let g:myveryown_underline=1
endif
if !exists('g:myveryown_inverse')
  let g:myveryown_inverse=1
endif

if !exists('g:myveryown_guisp_fallback') || index(['fg', 'bg'], g:myveryown_guisp_fallback) == -1
  let g:myveryown_guisp_fallback='NONE'
endif

if !exists('g:myveryown_improved_strings')
  let g:myveryown_improved_strings=0
endif

if !exists('g:myveryown_improved_warnings')
  let g:myveryown_improved_warnings=0
endif

if !exists('g:myveryown_termcolors')
  let g:myveryown_termcolors=256
endif

if !exists('g:myveryown_invert_indent_guides')
  let g:myveryown_invert_indent_guides=0
endif

if exists('g:myveryown_contrast')
  echo 'g:myveryown_contrast is deprecated; use g:myveryown_contrast_light and g:myveryown_contrast_dark instead'
endif

if !exists('g:myveryown_contrast_dark')
  let g:myveryown_contrast_dark='medium'
endif

if !exists('g:myveryown_contrast_light')
  let g:myveryown_contrast_light='medium'
endif

let s:is_dark=(&background == 'dark')

" }}}
" Palette: {{{

" setup palette dictionary
let s:gb = {}

" fill it with absolute colors
let s:gb.dark0_hard  = ['#1d2021', 234]     " 29-32-33
" let s:gb.dark0       = ['#282828', 235]     " 40-40-40
let s:gb.dark0       = ['#191717', 235]     " 40-40-40
let s:gb.dark0_soft  = ['#222020', 236]     " 50-48-47
let s:gb.dark1       = ['#292727', 237]     " 60-56-54
let s:gb.dark2       = ['#484646', 239]     " 80-73-69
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

let s:gb.bright_red     = ['#ee5634', 167]     " 251-73-52
let s:gb.bright_green   = ['#7cd87c', 142]     " 184-187-38
let s:gb.bright_yellow  = ['#ffb64d', 214]     " 250-189-47
let s:gb.bright_blue    = ['#6b97b6', 109]     " 131-165-152
let s:gb.bright_purple  = ['#bd7ed8', 175]     " 211-134-155
let s:gb.bright_aqua    = ['#67c9bc', 108]     " 142-192-124
let s:gb.bright_orange  = ['#fe8019', 208]     " 254-128-25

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

" }}}
" Setup Emphasis: {{{

let s:bold = 'bold,'
if g:myveryown_bold == 0
  let s:bold = ''
endif

let s:italic = 'italic,'
if g:myveryown_italic == 0
  let s:italic = ''
endif

let s:underline = 'underline,'
if g:myveryown_underline == 0
  let s:underline = ''
endif

let s:undercurl = 'undercurl,'
if g:myveryown_undercurl == 0
  let s:undercurl = ''
endif

let s:inverse = 'inverse,'
if g:myveryown_inverse == 0
  let s:inverse = ''
endif

" }}}
" Setup Colors: {{{

let s:vim_bg = ['bg', 'bg']
let s:vim_fg = ['fg', 'fg']
let s:none = ['NONE', 'NONE']

" determine relative colors
if s:is_dark
  let s:bg0  = s:gb.dark0
  if g:myveryown_contrast_dark == 'soft'
    let s:bg0  = s:gb.dark0_soft
  elseif g:myveryown_contrast_dark == 'hard'
    let s:bg0  = s:gb.dark0_hard
  endif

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
else
  let s:bg0  = s:gb.light0
  if g:myveryown_contrast_light == 'soft'
    let s:bg0  = s:gb.light0_soft
  elseif g:myveryown_contrast_light == 'hard'
    let s:bg0  = s:gb.light0_hard
  endif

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
if g:myveryown_termcolors == 16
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
if exists('g:myveryown_hls_cursor')
  let s:hls_cursor = get(s:gb, g:myveryown_hls_cursor)
endif

let s:number_column = s:none
if exists('g:myveryown_number_column')
  let s:number_column = get(s:gb, g:myveryown_number_column)
endif

let s:sign_column = s:bg1

if exists('g:gitgutter_override_sign_column_highlight') &&
      \ g:gitgutter_override_sign_column_highlight == 1
  let s:sign_column = s:number_column
else
  let g:gitgutter_override_sign_column_highlight = 0

  if exists('g:myveryown_sign_column')
    let s:sign_column = get(s:gb, g:myveryown_sign_column)
  endif
endif

let s:color_column = s:bg1
if exists('g:myveryown_color_column')
  let s:color_column = get(s:gb, g:myveryown_color_column)
endif

let s:vert_split = s:bg1
if exists('g:myveryown_vert_split')
  let s:vert_split = get(s:gb, g:myveryown_vert_split)
endif

let s:invert_signs = ''
if exists('g:myveryown_invert_signs')
  if g:myveryown_invert_signs == 1
    let s:invert_signs = s:inverse
  endif
endif

let s:invert_selection = s:inverse
if exists('g:myveryown_invert_selection')
  if g:myveryown_invert_selection == 0
    let s:invert_selection = ''
  endif
endif

let s:invert_tabline = ''
if exists('g:myveryown_invert_tabline')
  if g:myveryown_invert_tabline == 1
    let s:invert_tabline = s:inverse
  endif
endif

let s:italicize_comments = s:italic
if exists('g:myveryown_italicize_comments')
  if g:myveryown_italicize_comments == 0
    let s:italicize_comments = ''
  endif
endif

let s:italicize_strings = ''
if exists('g:myveryown_italicize_strings')
  if g:myveryown_italicize_strings == 1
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
    if g:myveryown_guisp_fallback != 'NONE'
      let fg = a:3
    endif

    " bg fallback mode should invert higlighting
    if g:myveryown_guisp_fallback == 'bg'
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
" Myveryown Hi Groups: {{{

" memoize common hi groups
call s:HL('MyveryownFg0', s:fg0)
call s:HL('MyveryownFg1', s:fg1)
call s:HL('MyveryownFg2', s:fg2)
call s:HL('MyveryownFg3', s:fg3)
call s:HL('MyveryownFg4', s:fg4)
call s:HL('MyveryownGray', s:gray)
call s:HL('MyveryownBg0', s:bg0)
call s:HL('MyveryownBg1', s:bg1)
call s:HL('MyveryownBg2', s:bg2)
call s:HL('MyveryownBg3', s:bg3)
call s:HL('MyveryownBg4', s:bg4)

call s:HL('MyveryownRed', s:red)
call s:HL('MyveryownRedBold', s:red, s:none, s:bold)
call s:HL('MyveryownGreen', s:green)
call s:HL('MyveryownGreenBold', s:green, s:none, s:bold)
call s:HL('MyveryownYellow', s:yellow)
call s:HL('MyveryownYellowBold', s:yellow, s:none, s:bold)
call s:HL('MyveryownBlue', s:blue)
call s:HL('MyveryownBlueBold', s:blue, s:none, s:bold)
call s:HL('MyveryownPurple', s:purple)
call s:HL('MyveryownPurpleBold', s:purple, s:none, s:bold)
call s:HL('MyveryownAqua', s:aqua)
call s:HL('MyveryownAquaBold', s:aqua, s:none, s:bold)
call s:HL('MyveryownOrange', s:orange)
call s:HL('MyveryownOrangeBold', s:orange, s:none, s:bold)

call s:HL('MyveryownRedSign', s:red, s:sign_column, s:invert_signs)
call s:HL('MyveryownGreenSign', s:green, s:sign_column, s:invert_signs)
call s:HL('MyveryownYellowSign', s:yellow, s:sign_column, s:invert_signs)
call s:HL('MyveryownBlueSign', s:blue, s:sign_column, s:invert_signs)
call s:HL('MyveryownPurpleSign', s:purple, s:sign_column, s:invert_signs)
call s:HL('MyveryownAquaSign', s:aqua, s:sign_column, s:invert_signs)

" }}}

" Vanilla colorscheme ---------------------------------------------------------
" General UI: {{{

" Normal text
call s:HL('Normal', s:fg1, s:bg0)

" Correct background (see issue #7):
" --- Problem with changing between dark and light on 256 color terminal
" --- https://github.com/morhetz/myveryown/issues/7
if s:is_dark
  set background=dark
else
  set background=light
endif

if version >= 700
  " Screen line that the cursor is
  call s:HL('CursorLine',   s:none, s:bg0)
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

hi! link NonText MyveryownBg2
hi! link SpecialKey MyveryownBg2

call s:HL('Visual',    s:none,  s:bg3, s:invert_selection)
hi! link VisualNOS Visual

call s:HL('Search',    s:yellow, s:bg0, s:inverse)
call s:HL('IncSearch', s:hls_cursor, s:bg0, s:inverse)

call s:HL('Underlined', s:blue, s:none, s:underline)

call s:HL('StatusLine',   s:bg2, s:fg1, s:inverse)
call s:HL('StatusLineNC', s:bg1, s:fg4, s:inverse)

" The column separating vertically split windows
call s:HL('VertSplit', s:bg2, s:none)

" Current match in wildmenu completion
call s:HL('WildMenu', s:blue, s:bg2, s:bold)

" Directory names, special names in listing
hi! link Directory MyveryownGreenBold

" Titles for output from :set all, :autocmd, etc.
hi! link Title MyveryownGreenBold

" Error messages on the command line
call s:HL('ErrorMsg',   s:bg0, s:red, s:bold)
" More prompt: -- More --
hi! link MoreMsg MyveryownYellowBold
" Current mode message: -- INSERT --
hi! link ModeMsg MyveryownYellowBold
" 'Press enter' prompt and yes/no questions
hi! link Question MyveryownOrangeBold
" Warning messages
hi! link WarningMsg MyveryownRedBold

" }}}
" Gutter: {{{

" Line number for :number and :# commands
call s:HL('LineNr', s:bg4, s:number_column)

" Column where signs are displayed
call s:HL('SignColumn', s:none, s:sign_column)

" Line used for closed folds
call s:HL('Folded', s:gray, s:none, s:italic)
" Column where folds are displayed
call s:HL('FoldColumn', s:gray, s:bg1)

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

if g:myveryown_improved_strings == 0
  hi! link Special MyveryownOrange
else
  call s:HL('Special', s:orange, s:bg1, s:italicize_strings)
endif

call s:HL('Comment', s:gray, s:none, s:italicize_comments)
call s:HL('Todo', s:vim_fg, s:vim_bg, s:bold . s:italic)
call s:HL('Error', s:red, s:vim_bg, s:bold . s:inverse)

" Generic statement
hi! link Statement MyveryownRed
" if, then, else, endif, swicth, etc.
hi! link Conditional MyveryownRed
" for, do, while, etc.
hi! link Repeat MyveryownRed
" case, default, etc.
hi! link Label MyveryownRed
" try, catch, throw
hi! link Exception MyveryownRed
" sizeof, "+", "*", etc.
hi! link Operator Normal
" Any other keyword
hi! link Keyword MyveryownRed

" Variable name
hi! link Identifier MyveryownBlue
" Function name
hi! link Function MyveryownGreenBold

" Generic preprocessor
hi! link PreProc MyveryownAqua
" Preprocessor #include
hi! link Include MyveryownAqua
" Preprocessor #define
hi! link Define MyveryownAqua
" Same as Define
hi! link Macro MyveryownAqua
" Preprocessor #if, #else, #endif, etc.
hi! link PreCondit MyveryownAqua

" Generic constant
hi! link Constant MyveryownPurple
" Character constant: 'c', '/n'
hi! link Character MyveryownPurple
" String constant: "this is a string"
if g:myveryown_improved_strings == 0
  call s:HL('String',  s:green, s:none, s:italicize_strings)
else
  call s:HL('String',  s:fg1, s:bg1, s:italicize_strings)
endif
" Boolean constant: TRUE, false
hi! link Boolean MyveryownPurple
" Number constant: 234, 0xff
hi! link Number MyveryownPurple
" Floating point constant: 2.3e10
hi! link Float MyveryownPurple

" Generic type
hi! link Type MyveryownYellow
" static, register, volatile, etc
hi! link StorageClass MyveryownOrange
" struct, union, enum, etc.
hi! link Structure MyveryownAqua
" typedef
hi! link Typedef MyveryownYellow

" }}}
" Completion Menu: {{{

if version >= 700
  " Popup menu: normal item
  call s:HL('Pmenu', s:fg1, s:bg2)
  " Popup menu: selected item
  call s:HL('PmenuSel', s:bg2, s:blue, s:bold)
  " Popup menu: scrollbar
  call s:HL('PmenuSbar', s:none, s:bg2)
  " Popup menu: scrollbar thumb
  call s:HL('PmenuThumb', s:none, s:bg4)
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
  if g:myveryown_improved_warnings == 0
    call s:HL('SpellCap',   s:none, s:none, s:undercurl, s:red)
  else
    call s:HL('SpellCap',   s:green, s:none, s:bold . s:italic)
  endif
  " Not recognized word
  call s:HL('SpellBad',   s:bg0, s:red, s:bold, s:blue)
  " Wrong spelling for selected region
  call s:HL('SpellLocal', s:bg0, s:red, s:bold, s:aqua)
  " Rare word
  call s:HL('SpellRare',  s:none, s:none, s:undercurl, s:purple)
endif

" }}}

" Plugin specific -------------------------------------------------------------
" EasyMotion: {{{

hi! link EasyMotionTarget Search
hi! link EasyMotionShade Comment

" }}}
" Sneak: {{{

autocmd ColorScheme myveryown hi! link Sneak Search
autocmd ColorScheme myveryown hi! link SneakLabel Search

" }}}
" IndentLine: {{{

if !exists('g:indentLine_color_term')
  let g:indentLine_color_term = s:bg2[1]
endif
if !exists('g:indentLine_color_gui')
  let g:indentLine_color_gui = s:bg2[0]
endif

" }}}
" Indentguides: {{{
hi IndentGuidesOdd  guibg=#272525 ctermbg=1
hi IndentGuidesEven guibg=#1d1b1b ctermbg=2
" }}}
" GitGutter: {{{

hi! link GitGutterAdd MyveryownGreenSign
hi! link GitGutterChange MyveryownAquaSign
hi! link GitGutterDelete MyveryownRedSign
hi! link GitGutterChangeDelete MyveryownAquaSign

" }}}
" Asynchronous Lint Engine: {{{

call s:HL('ALEError', s:none, s:none, s:undercurl, s:red)
call s:HL('ALEWarning', s:none, s:none, s:undercurl, s:yellow)
call s:HL('ALEInfo', s:none, s:none, s:undercurl, s:blue)

hi! link ALEErrorSign MyveryownRedSign
hi! link ALEWarningSign MyveryownYellowSign
hi! link ALEInfoSign MyveryownBlueSign

" }}}
" Netrw: {{{

hi! link netrwDir MyveryownAqua
hi! link netrwClassify MyveryownAqua
hi! link netrwLink MyveryownGray
hi! link netrwSymLink MyveryownFg1
hi! link netrwExe MyveryownYellow
hi! link netrwComment MyveryownGray
hi! link netrwList MyveryownBlue
hi! link netrwHelpCmd MyveryownAqua
hi! link netrwCmdSep MyveryownFg3
hi! link netrwVersion MyveryownGreen

" }}}
" Vim Multiple Cursors: {{{

call s:HL('multiple_cursors_cursor', s:none, s:none, s:inverse)
call s:HL('multiple_cursors_visual', s:none, s:bg2)

" }}}

" Filetype specific -----------------------------------------------------------
" Diff: {{{

hi! link diffAdded MyveryownGreen
hi! link diffRemoved MyveryownRed
hi! link diffChanged MyveryownAqua

hi! link diffFile MyveryownOrange
hi! link diffNewFile MyveryownYellow

hi! link diffLine MyveryownBlue

" }}}
" Html: {{{

hi! link htmlTag MyveryownBlue
hi! link htmlEndTag MyveryownBlue

hi! link htmlTagName MyveryownAquaBold
hi! link htmlArg MyveryownAqua

hi! link htmlScriptTag MyveryownPurple
hi! link htmlTagN MyveryownFg1
hi! link htmlSpecialTagName MyveryownAquaBold

call s:HL('htmlLink', s:fg4, s:none, s:underline)

hi! link htmlSpecialChar MyveryownOrange

call s:HL('htmlBold', s:vim_fg, s:vim_bg, s:bold)
call s:HL('htmlBoldUnderline', s:vim_fg, s:vim_bg, s:bold . s:underline)
call s:HL('htmlBoldItalic', s:vim_fg, s:vim_bg, s:bold . s:italic)
call s:HL('htmlBoldUnderlineItalic', s:vim_fg, s:vim_bg, s:bold . s:underline . s:italic)

call s:HL('htmlUnderline', s:vim_fg, s:vim_bg, s:underline)
call s:HL('htmlUnderlineItalic', s:vim_fg, s:vim_bg, s:underline . s:italic)
call s:HL('htmlItalic', s:vim_fg, s:vim_bg, s:italic)

" }}}
" Xml: {{{

hi! link xmlTag MyveryownBlue
hi! link xmlEndTag MyveryownBlue
hi! link xmlTagName MyveryownBlue
hi! link xmlEqual MyveryownBlue
hi! link docbkKeyword MyveryownAquaBold

hi! link xmlDocTypeDecl MyveryownGray
hi! link xmlDocTypeKeyword MyveryownPurple
hi! link xmlCdataStart MyveryownGray
hi! link xmlCdataCdata MyveryownPurple
hi! link dtdFunction MyveryownGray
hi! link dtdTagName MyveryownPurple

hi! link xmlAttrib MyveryownAqua
hi! link xmlProcessingDelim MyveryownGray
hi! link dtdParamEntityPunct MyveryownGray
hi! link dtdParamEntityDPunct MyveryownGray
hi! link xmlAttribPunct MyveryownGray

hi! link xmlEntity MyveryownOrange
hi! link xmlEntityPunct MyveryownOrange
" }}}
" Vim: {{{

call s:HL('vimCommentTitle', s:fg4_256, s:none, s:bold . s:italicize_comments)

hi! link vimNotation MyveryownOrange
hi! link vimBracket MyveryownOrange
hi! link vimMapModKey MyveryownOrange
hi! link vimFuncSID MyveryownFg3
hi! link vimSetSep MyveryownFg3
hi! link vimSep MyveryownFg3
hi! link vimContinue MyveryownFg3

" }}}
" Clojure: {{{

hi! link clojureKeyword MyveryownBlue
hi! link clojureCond MyveryownOrange
hi! link clojureSpecial MyveryownOrange
hi! link clojureDefine MyveryownOrange

hi! link clojureFunc MyveryownYellow
hi! link clojureRepeat MyveryownYellow
hi! link clojureCharacter MyveryownAqua
hi! link clojureStringEscape MyveryownAqua
hi! link clojureException MyveryownRed

hi! link clojureRegexp MyveryownAqua
hi! link clojureRegexpEscape MyveryownAqua
call s:HL('clojureRegexpCharClass', s:fg3, s:none, s:bold)
hi! link clojureRegexpMod clojureRegexpCharClass
hi! link clojureRegexpQuantifier clojureRegexpCharClass

hi! link clojureParen MyveryownFg3
hi! link clojureAnonArg MyveryownYellow
hi! link clojureVariable MyveryownBlue
hi! link clojureMacro MyveryownOrange

hi! link clojureMeta MyveryownYellow
hi! link clojureDeref MyveryownYellow
hi! link clojureQuote MyveryownYellow
hi! link clojureUnquote MyveryownYellow

" }}}
" C: {{{

hi! link cOperator MyveryownPurple
hi! link cStructure MyveryownOrange

" }}}
" Python: {{{

hi! link pythonBuiltin MyveryownOrange
hi! link pythonBuiltinObj MyveryownOrange
hi! link pythonBuiltinFunc MyveryownOrange
hi! link pythonFunction MyveryownAqua
hi! link pythonDecorator MyveryownRed
hi! link pythonInclude MyveryownBlue
hi! link pythonImport MyveryownBlue
hi! link pythonRun MyveryownBlue
hi! link pythonCoding MyveryownBlue
hi! link pythonOperator MyveryownRed
hi! link pythonException MyveryownRed
hi! link pythonExceptions MyveryownPurple
hi! link pythonBoolean MyveryownPurple
hi! link pythonDot MyveryownFg3
hi! link pythonConditional MyveryownRed
hi! link pythonRepeat MyveryownRed
hi! link pythonDottedName MyveryownGreenBold

" }}}
" CSS: {{{

hi! link cssBraces MyveryownBlue
hi! link cssFunctionName MyveryownYellow
hi! link cssIdentifier MyveryownOrange
hi! link cssClassName MyveryownGreen
hi! link cssColor MyveryownBlue
hi! link cssSelectorOp MyveryownBlue
hi! link cssSelectorOp2 MyveryownBlue
hi! link cssImportant MyveryownGreen
hi! link cssVendor MyveryownFg1

hi! link cssTextProp MyveryownAqua
hi! link cssAnimationProp MyveryownAqua
hi! link cssUIProp MyveryownYellow
hi! link cssTransformProp MyveryownAqua
hi! link cssTransitionProp MyveryownAqua
hi! link cssPrintProp MyveryownAqua
hi! link cssPositioningProp MyveryownYellow
hi! link cssBoxProp MyveryownAqua
hi! link cssFontDescriptorProp MyveryownAqua
hi! link cssFlexibleBoxProp MyveryownAqua
hi! link cssBorderOutlineProp MyveryownAqua
hi! link cssBackgroundProp MyveryownAqua
hi! link cssMarginProp MyveryownAqua
hi! link cssListProp MyveryownAqua
hi! link cssTableProp MyveryownAqua
hi! link cssFontProp MyveryownAqua
hi! link cssPaddingProp MyveryownAqua
hi! link cssDimensionProp MyveryownAqua
hi! link cssRenderProp MyveryownAqua
hi! link cssColorProp MyveryownAqua
hi! link cssGeneratedContentProp MyveryownAqua

" }}}
" JavaScript: {{{

hi! link javaScriptBraces MyveryownFg1
hi! link javaScriptFunction MyveryownAqua
hi! link javaScriptIdentifier MyveryownRed
hi! link javaScriptMember MyveryownBlue
hi! link javaScriptNumber MyveryownPurple
hi! link javaScriptNull MyveryownPurple
hi! link javaScriptParens MyveryownFg3

" }}}
" YAJS: {{{

hi! link javascriptImport MyveryownAqua
hi! link javascriptExport MyveryownAqua
hi! link javascriptClassKeyword MyveryownAqua
hi! link javascriptClassExtends MyveryownAqua
hi! link javascriptDefault MyveryownAqua

hi! link javascriptClassName MyveryownYellow
hi! link javascriptClassSuperName MyveryownYellow
hi! link javascriptGlobal MyveryownYellow

hi! link javascriptEndColons MyveryownFg1
hi! link javascriptFuncArg MyveryownFg1
hi! link javascriptGlobalMethod MyveryownFg1
hi! link javascriptNodeGlobal MyveryownFg1
hi! link javascriptBOMWindowProp MyveryownFg1
hi! link javascriptArrayMethod MyveryownFg1
hi! link javascriptArrayStaticMethod MyveryownFg1
hi! link javascriptCacheMethod MyveryownFg1
hi! link javascriptDateMethod MyveryownFg1
hi! link javascriptMathStaticMethod MyveryownFg1

" hi! link javascriptProp MyveryownFg1
hi! link javascriptURLUtilsProp MyveryownFg1
hi! link javascriptBOMNavigatorProp MyveryownFg1
hi! link javascriptDOMDocMethod MyveryownFg1
hi! link javascriptDOMDocProp MyveryownFg1
hi! link javascriptBOMLocationMethod MyveryownFg1
hi! link javascriptBOMWindowMethod MyveryownFg1
hi! link javascriptStringMethod MyveryownFg1

hi! link javascriptVariable MyveryownOrange
" hi! link javascriptVariable MyveryownRed
" hi! link javascriptIdentifier MyveryownOrange
" hi! link javascriptClassSuper MyveryownOrange
hi! link javascriptIdentifier MyveryownOrange
hi! link javascriptClassSuper MyveryownOrange

" hi! link javascriptFuncKeyword MyveryownOrange
" hi! link javascriptAsyncFunc MyveryownOrange
hi! link javascriptFuncKeyword MyveryownAqua
hi! link javascriptAsyncFunc MyveryownAqua
hi! link javascriptClassStatic MyveryownOrange

hi! link javascriptOperator MyveryownRed
hi! link javascriptForOperator MyveryownRed
hi! link javascriptYield MyveryownRed
hi! link javascriptExceptions MyveryownRed
hi! link javascriptMessage MyveryownRed

hi! link javascriptTemplateSB MyveryownAqua
hi! link javascriptTemplateSubstitution MyveryownFg1

" hi! link javascriptLabel MyveryownBlue
" hi! link javascriptObjectLabel MyveryownBlue
" hi! link javascriptPropertyName MyveryownBlue
hi! link javascriptLabel MyveryownFg1
hi! link javascriptObjectLabel MyveryownFg1
hi! link javascriptPropertyName MyveryownFg1

hi! link javascriptLogicSymbols MyveryownFg1
hi! link javascriptArrowFunc MyveryownYellow

hi! link javascriptDocParamName MyveryownFg4
hi! link javascriptDocTags MyveryownFg4
hi! link javascriptDocNotation MyveryownFg4
hi! link javascriptDocParamType MyveryownFg4
hi! link javascriptDocNamedParamType MyveryownFg4

hi! link javascriptBrackets MyveryownFg1
hi! link javascriptDOMElemAttrs MyveryownFg1
hi! link javascriptDOMEventMethod MyveryownFg1
hi! link javascriptDOMNodeMethod MyveryownFg1
hi! link javascriptDOMStorageMethod MyveryownFg1
hi! link javascriptHeadersMethod MyveryownFg1

hi! link javascriptAsyncFuncKeyword MyveryownRed
hi! link javascriptAwaitFuncKeyword MyveryownRed

" }}}
" PanglossJS: {{{

hi! link jsClassKeyword MyveryownAqua
hi! link jsExtendsKeyword MyveryownAqua
hi! link jsExportDefault MyveryownAqua
hi! link jsTemplateBraces MyveryownAqua
hi! link jsGlobalNodeObjects MyveryownFg1
hi! link jsGlobalObjects MyveryownFg1
hi! link jsFunction MyveryownAqua
hi! link jsFuncParens MyveryownFg3
hi! link jsParens MyveryownFg3
hi! link jsNull MyveryownPurple
hi! link jsUndefined MyveryownPurple
hi! link jsClassDefinition MyveryownYellow

" }}}
" TypeScript: {{{

hi! link typeScriptReserved MyveryownAqua
hi! link typeScriptLabel MyveryownAqua
hi! link typeScriptFuncKeyword MyveryownAqua
hi! link typeScriptIdentifier MyveryownOrange
hi! link typeScriptBraces MyveryownFg1
hi! link typeScriptEndColons MyveryownFg1
hi! link typeScriptDOMObjects MyveryownFg1
hi! link typeScriptAjaxMethods MyveryownFg1
hi! link typeScriptLogicSymbols MyveryownFg1
hi! link typeScriptDocSeeTag Comment
hi! link typeScriptDocParam Comment
hi! link typeScriptDocTags vimCommentTitle
hi! link typeScriptGlobalObjects MyveryownFg1
hi! link typeScriptParens MyveryownFg3
hi! link typeScriptOpSymbols MyveryownFg3
hi! link typeScriptHtmlElemProperties MyveryownFg1
hi! link typeScriptNull MyveryownPurple
hi! link typeScriptInterpolationDelimiter MyveryownAqua

" }}}
" PureScript: {{{

hi! link purescriptModuleKeyword MyveryownAqua
hi! link purescriptModuleName MyveryownFg1
hi! link purescriptWhere MyveryownAqua
hi! link purescriptDelimiter MyveryownFg4
hi! link purescriptType MyveryownFg1
hi! link purescriptImportKeyword MyveryownAqua
hi! link purescriptHidingKeyword MyveryownAqua
hi! link purescriptAsKeyword MyveryownAqua
hi! link purescriptStructure MyveryownAqua
hi! link purescriptOperator MyveryownBlue

hi! link purescriptTypeVar MyveryownFg1
hi! link purescriptConstructor MyveryownFg1
hi! link purescriptFunction MyveryownFg1
hi! link purescriptConditional MyveryownOrange
hi! link purescriptBacktick MyveryownOrange

" }}}
" CoffeeScript: {{{

hi! link coffeeExtendedOp MyveryownFg3
hi! link coffeeSpecialOp MyveryownFg3
hi! link coffeeCurly MyveryownOrange
hi! link coffeeParen MyveryownFg3
hi! link coffeeBracket MyveryownOrange

" }}}
" Ruby: {{{

hi! link rubyStringDelimiter MyveryownGreen
hi! link rubyInterpolationDelimiter MyveryownAqua

" }}}
" ObjectiveC: {{{

hi! link objcTypeModifier MyveryownRed
hi! link objcDirective MyveryownBlue

" }}}
" Go: {{{

hi! link goDirective MyveryownAqua
hi! link goConstants MyveryownPurple
hi! link goDeclaration MyveryownRed
hi! link goDeclType MyveryownBlue
hi! link goBuiltins MyveryownOrange

" }}}
" Lua: {{{

hi! link luaIn MyveryownRed
hi! link luaFunction MyveryownAqua
hi! link luaTable MyveryownOrange

" }}}
" MoonScript: {{{

hi! link moonSpecialOp MyveryownFg3
hi! link moonExtendedOp MyveryownFg3
hi! link moonFunction MyveryownFg3
hi! link moonObject MyveryownYellow

" }}}
" Java: {{{

hi! link javaAnnotation MyveryownBlue
hi! link javaDocTags MyveryownAqua
hi! link javaCommentTitle vimCommentTitle
hi! link javaParen MyveryownFg3
hi! link javaParen1 MyveryownFg3
hi! link javaParen2 MyveryownFg3
hi! link javaParen3 MyveryownFg3
hi! link javaParen4 MyveryownFg3
hi! link javaParen5 MyveryownFg3
hi! link javaOperator MyveryownOrange

hi! link javaVarArg MyveryownGreen

" }}}
" Elixir: {{{

hi! link elixirDocString Comment

hi! link elixirStringDelimiter MyveryownGreen
hi! link elixirInterpolationDelimiter MyveryownAqua

hi! link elixirModuleDeclaration MyveryownYellow

" }}}
" Scala: {{{

" NB: scala vim syntax file is kinda horrible
hi! link scalaNameDefinition MyveryownFg1
hi! link scalaCaseFollowing MyveryownFg1
hi! link scalaCapitalWord MyveryownFg1
hi! link scalaTypeExtension MyveryownFg1

hi! link scalaKeyword MyveryownRed
hi! link scalaKeywordModifier MyveryownRed

hi! link scalaSpecial MyveryownAqua
hi! link scalaOperator MyveryownFg1

hi! link scalaTypeDeclaration MyveryownYellow
hi! link scalaTypeTypePostDeclaration MyveryownYellow

hi! link scalaInstanceDeclaration MyveryownFg1
hi! link scalaInterpolation MyveryownAqua

" }}}
" Markdown: {{{

call s:HL('markdownItalic', s:fg3, s:none, s:italic)

hi! link markdownH1 MyveryownGreenBold
hi! link markdownH2 MyveryownGreenBold
hi! link markdownH3 MyveryownYellowBold
hi! link markdownH4 MyveryownYellowBold
hi! link markdownH5 MyveryownYellow
hi! link markdownH6 MyveryownYellow

hi! link markdownCode MyveryownAqua
hi! link markdownCodeBlock MyveryownAqua
hi! link markdownCodeDelimiter MyveryownAqua

hi! link markdownBlockquote MyveryownGray
hi! link markdownListMarker MyveryownGray
hi! link markdownOrderedListMarker MyveryownGray
hi! link markdownRule MyveryownGray
hi! link markdownHeadingRule MyveryownGray

hi! link markdownUrlDelimiter MyveryownFg3
hi! link markdownLinkDelimiter MyveryownFg3
hi! link markdownLinkTextDelimiter MyveryownFg3

hi! link markdownHeadingDelimiter MyveryownOrange
hi! link markdownUrl MyveryownPurple
hi! link markdownUrlTitleDelimiter MyveryownGreen

call s:HL('markdownLinkText', s:gray, s:none, s:underline)
hi! link markdownIdDeclaration markdownLinkText

" }}}
" Haskell: {{{

" hi! link haskellType MyveryownYellow
" hi! link haskellOperators MyveryownOrange
" hi! link haskellConditional MyveryownAqua
" hi! link haskellLet MyveryownOrange
"
hi! link haskellType MyveryownFg1
hi! link haskellIdentifier MyveryownFg1
hi! link haskellSeparator MyveryownFg1
hi! link haskellDelimiter MyveryownFg4
hi! link haskellOperators MyveryownBlue
"
hi! link haskellBacktick MyveryownOrange
hi! link haskellStatement MyveryownOrange
hi! link haskellConditional MyveryownOrange

hi! link haskellLet MyveryownAqua
hi! link haskellDefault MyveryownAqua
hi! link haskellWhere MyveryownAqua
hi! link haskellBottom MyveryownAqua
hi! link haskellBlockKeywords MyveryownAqua
hi! link haskellImportKeywords MyveryownAqua
hi! link haskellDeclKeyword MyveryownAqua
hi! link haskellDeriving MyveryownAqua
hi! link haskellAssocType MyveryownAqua

hi! link haskellNumber MyveryownPurple
hi! link haskellPragma MyveryownPurple

hi! link haskellString MyveryownGreen
hi! link haskellChar MyveryownGreen

" }}}
" Json: {{{

hi! link jsonKeyword MyveryownGreen
hi! link jsonQuote MyveryownGreen
hi! link jsonBraces MyveryownFg1
hi! link jsonString MyveryownFg1

" }}}


" Functions -------------------------------------------------------------------
" Search Highlighting Cursor {{{

function! MyveryownHlsShowCursor()
  call s:HL('Cursor', s:bg0, s:hls_cursor)
endfunction

function! MyveryownHlsHideCursor()
  call s:HL('Cursor', s:none, s:none, s:inverse)
endfunction

" }}}

" vim: set sw=2 ts=2 sts=2 et tw=80 ft=vim fdm=marker:
highlight Normal ctermbg=NONE
highlight Normal guibg=NONE
