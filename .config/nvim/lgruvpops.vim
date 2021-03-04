" This is my lightline (status bar) theme, made to match my custom theme, 'gruvpops'.
" After installing lightline, place this file in .config/nvim/plugged/lightline.vim/autoload/lightline/colorscheme/
let s:bw1 = [ '#262424', 235 ]
let s:bw2 = [ '#323030', 238 ]
let s:bw3 = [ '#494747', 240 ]
let s:bw4 = [ '#575555', 247 ]
let s:bw5 = [ '#787676', 248 ]
let s:bw6 = [ '#a9a7a7', 252 ]
let s:yel = [ '#ffb64d', 180 ]
let s:red = [ '#ee5634', 203 ]
let s:blu = [ '#6b97c6', 117 ]
let s:grn = [ '#7cd87c', 119 ]
let s:p =   {'normal': {}, 'inactive': {}, 'insert': {}, 'replace': {}, 'visual': {}}
let s:p.normal.left =     [ [ s:bw1, s:blu ], [ s:bw6, s:bw2 ] ]
let s:p.insert.left =     [ [ s:bw1, s:grn ], [ s:bw6, s:bw2 ] ]
let s:p.replace.left =    [ [ s:bw1, s:red ], [ s:bw6, s:bw2 ] ]
let s:p.visual.left =     [ [ s:bw1, s:yel ], [ s:bw6, s:bw2 ] ]
let s:p.inactive.left =   [ [ s:bw5, s:bw1 ], [ s:bw5, s:bw1 ] ]
let s:p.normal.middle =   [ [ s:bw5, s:bw1 ] ]
let s:p.inactive.middle = [ [ s:bw5, s:bw1 ] ]
let s:p.normal.right =    [ [ s:bw1, s:bw4 ], [ s:bw5, s:bw2 ] ]
let s:p.inactive.right =  [ [ s:bw5, s:bw1 ], [ s:bw5, s:bw1 ] ]
let s:p.normal.error =    [ [ s:bw1, s:red ] ]
let s:p.normal.warning =  [ [ s:bw1, s:yel ] ]

let g:lightline#colorscheme#gruvpops#palette =  lightline#colorscheme#flatten(s:p)
