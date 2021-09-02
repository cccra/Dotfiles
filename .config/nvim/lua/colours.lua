vim.api.nvim_command('set background=dark')
vim.g.colors_name='gruvpops'

-- Colours {{{
local colors = {
	bg0 = '#131111',
	bg01 = '#191717',
	bg1 = '#292727',
	bg2 = '#443c39',
	bg3 = '#665c54',
	bg4 = '#7c6f64',

	fg1 = '#ebdbb2',
	fg3 = '#bdae93',

	gray = '#928374',

	red = '#ea6962',
	green = '#7cd87c',
	yellow = '#ffb64d',
	blue = '#7daea3',
	purple = '#d3869b',
	aqua = '#89b482',
	orange = '#f28534',

	h1 = '#ffb64d',
	h2 = '#f38b35',
	h3 = '#ee5634',
	h4 = '#e24b81',
	h5 = '#e25ad1',
	h6 = '#bd7ed8',
} --}}}

-- Terminal Colours {{{
vim.g.terminal_color_0 = colors.bg0
vim.g.terminal_color_8 = colors.gray
vim.g.terminal_color_9 = colors.red
vim.g.terminal_color_10 = colors.green
vim.g.terminal_color_11 = colors.yellow
vim.g.terminal_color_12 = colors.blue
vim.g.terminal_color_13 = colors.purple
vim.g.terminal_color_14 = colors.aqua
vim.g.terminal_color_15 = colors.fg1
--}}}

local highlight = function(group, fg, bg, attr, sp)
    fg = fg and 'guifg=' .. fg or 'guifg=NONE'
    bg = bg and 'guibg=' .. bg or 'guibg=NONE'
    attr = attr and 'gui=' .. attr or 'gui=NONE'
	sp = sp and 'guisp=' .. sp or ''
    vim.api.nvim_command('highlight ' .. group .. ' ' .. fg .. ' ' .. bg .. ' ' .. attr .. ' ' .. sp)
end

-- highlight(Group, Foreground, Backgroud, Attribute, Special)
-- General UI {{{
highlight('Cursor', nil, nil, 'inverse', nil)
highlight('vCursor', nil, nil, 'inverse', nil)
highlight('iCursor', nil, nil, 'inverse', nil)
highlight('lCursor', nil, nil, 'inverse', nil)
highlight('CursorLine', nil, colors.bg01, nil, nil)
highlight('CursorColumn', nil, colors.bg01, nil, nil)
highlight('Normal', colors.fg1, colors.bg0, nil, nil)
highlight('TabLine', colors.bg4, colors.bg1, nil, nil)
highlight('TabLineFill', nil, colors.bg1, nil, nil)
highlight('TabLineSel', colors.green, colors.bg1, nil, nil)
highlight('MatchParen', colors.red, colors.bg2, 'bold', nil)
highlight('Conceal', colors.blue, nil, nil, nil)
highlight('NonText', colors.nontext, nil, nil, nil)
highlight('SpecialKey', colors.nontext, nil, nil, nil)
highlight('Visual', nil, colors.bg3, 'inverse', nil)
highlight('VisualNOS', nil, colors.bg3, 'inverse', nil)
highlight('Search', colors.yellow, colors.bg0, 'inverse', nil)
highlight('IncSearch', colors.orange, colors.bg0, 'inverse', nil)
highlight('Underlined', colors.blue, nil, 'underline', nil)
highlight('StatusLine', colors.bg1, colors.fg3, 'inverse', nil)
highlight('StatusLineNC', colors.bg1, colors.bg3, 'inverse', nil)
highlight('VertSplit', colors.bg2, nil, nil, nil)
highlight('WildMenu', colors.blue, colors.bg2, nil, nil)
highlight('Directory', colors.green, nil, 'bold', nil)
highlight('Title', colors.green, nil, 'bold', nil)
highlight('ErrorMsg', colors.red, nil, 'bold,inverse', nil)
highlight('MoreMsg', colors.yellow, nil, 'bold', nil)
highlight('ModeMsg', colors.yellow, nil, 'bold', nil)
highlight('Question', colors.orange, nil, 'bold', nil)
highlight('WarningMsg', colors.red, nil, 'bold', nil)
--}}}
-- Gutter {{{
highlight('LineNr', colors.bg4, nil, nil, nil)
highlight('CursorLineNr', colors.yellow, colors.bg1, 'bold', nil)
highlight('SignColumn', nil, colors.bg1, nil, nil)
highlight('Folded', colors.fg3, nil, 'italic', nil)
highlight('FoldColumn', colors.fg3, nil, 'italic', nil)
highlight('EndOfBuffer', colors.bg2, nil, nil, nil)
--}}}
-- Syntax {{{
highlight('Special', colors.orange, nil, nil, nil)
highlight('Comment', colors.gray, nil, 'italic', nil)
highlight('Todo', colors.fg1, nil, 'bold,italic', nil)
highlight('Error', colors.red, nil, 'bold,inverse', nil)
highlight('Statement', colors.red, nil, nil, nil)
highlight('Conditional', colors.red, nil, nil, nil)
highlight('Repeat', colors.red, nil, nil, nil)
highlight('Label', colors.red, nil, nil, nil)
highlight('Exception', colors.red, nil, nil, nil)
highlight('Operator', colors.fg1, colors.bg0, nil, nil)
highlight('Keywords', colors.red, nil, nil, nil)
highlight('Identifier', colors.blue, nil, nil, nil)
highlight('Function', colors.green, nil, 'bold', nil)
highlight('PreProc', colors.aqua, nil, nil, nil)
highlight('Include', colors.aqua, nil, nil, nil)
highlight('Define', colors.aqua, nil, nil, nil)
highlight('Macro', colors.aqua, nil, nil, nil)
highlight('PreCondit', colors.aqua, nil, nil, nil)
highlight('Constant', colors.purple, nil, nil, nil)
highlight('Character', colors.purple, nil, nil, nil)
highlight('String', colors.green, nil, nil, nil)
highlight('Boolean', colors.purple, nil, nil, nil)
highlight('Number', colors.purple, nil, nil, nil)
highlight('Float', colors.purple, nil, nil, nil)
highlight('Type', colors.yellow, nil, nil, nil)
highlight('StorageClass', colors.orange, nil, nil, nil)
highlight('Structure', colors.aqua, nil, nil, nil)
highlight('TypeDef', colors.yellow, nil, nil, nil)
--}}}
-- Completion {{{
highlight('Pmenu', colors.fg1, colors.bg1, nil, nil)
highlight('PmenuSel', colors.bg2, colors.blue, nil, nil)
highlight('PmenuSbar', colors.gray, colors.bg1, nil, nil)
highlight('PmenuThumb', nil, colors.bg2, nil, nil)
--}}}
-- Diffs {{{
highlight('DiffDelete', colors.red, nil, 'inverse', nil)
highlight('DiffAdd', colors.green, nil, 'inverse', nil)
highlight('DiffChange', colors.aqua, nil, 'inverse', nil)
highlight('DiffText', colors.yellow, nil, 'inverse', nil)
--}}}
-- Spelling {{{
highlight('SpellCap', colors.blue, colors.bg0, 'bold,inverse', nil)
highlight('SpellBad', colors.red, colors.bg0, 'bold,inverse', nil)
highlight('SpellLocal', colors.green, colors.bg0, 'bold,inverse', nil)
highlight('SpellRare', nil, nil, 'undercurl', nil)
--}}}
-- -- TreeSitter {{{
-- highlight('TSError', colors.red, nil, nil, nil)
-- highlight('TSPunctDelimiter', colors.fg, nil, nil, nil)
-- highlight('TSPunctBracket', colors.fg, nil, nil, nil)
-- highlight('TSPunctSpecial', colors.fg, nil, nil, nil)
-- highlight('TSConstant', colors.purple, nil, nil, nil)
-- highlight('TSConstantBuiltin', colors.purple, nil, nil, nil)
-- highlight('TSConstMacro', colors.cyan, nil, nil, nil)
-- highlight('TSStringRegex', colors.red, nil, nil, nil)
-- highlight('TSString', colors.yellow, nil, nil, nil)
-- highlight('TSStringEscape', colors.cyan, nil, nil, nil)
-- highlight('TSCharacter', colors.green, nil, nil, nil)
-- highlight('TSNumber', colors.purple, nil, nil, nil)
-- highlight('TSBoolean', colors.purple, nil, nil, nil)
-- highlight('TSFloat', colors.green, nil, nil, nil)
-- highlight('TSAnnotation', colors.yellow, nil, nil, nil)
-- highlight('TSAttribute', colors.cyan, nil, nil, nil)
-- highlight('TSNamespace', colors.red, nil, nil, nil)
-- highlight('TSFuncBuiltin', colors.cyan, nil, nil, nil)
-- highlight('TSFunction', colors.green, nil, nil, nil)
-- highlight('TSFuncMacro', colors.green, nil, nil, nil)
-- highlight('TSParameter', colors.orange, nil, nil, nil)
-- highlight('TSParameterReference', colors.orange, nil, nil, nil)
-- highlight('TSMethod', colors.green, nil, nil, nil)
-- highlight('TSField', colors.orange, nil, nil, nil)
-- highlight('TSProperty', colors.fg, nil, nil, nil)
-- highlight('TSConstructor', colors.cyan, nil, nil, nil)
-- highlight('TSConditional', colors.red, nil, nil, nil)
-- highlight('TSRepeat', colors.red, nil, nil, nil)
-- highlight('TSLabel', colors.cyan, nil, nil, nil)
-- highlight('TSKeyword', colors.red, nil, nil, nil)
-- highlight('TSKeywordFunction', colors.cyan, nil, nil, nil)
-- highlight('TSKeywordOperator', colors.red, nil, nil, nil)
-- highlight('TSOperator', colors.red, nil, nil, nil)
-- highlight('TSException', colors.purple, nil, nil, nil)
-- highlight('TSType', colors.red, nil, nil, nil)
-- highlight('TSTypeBuiltin', colors.cyan, nil, 'italic', nil)
-- highlight('TSStructure', colors.purple, nil, nil, nil)
-- highlight('TSInclude', colors.red, nil, nil, nil)
-- highlight('TSVariable', colors.fg, nil, nil, nil)
-- highlight('TSVariableBuiltin', colors.purple, nil, nil, nil)
-- highlight('TSText', 'colors.orange', nil, nil, nil)
-- highlight('TSStrong', 'colors.orange', nil, nil, nil)
-- highlight('TSEmphasis', 'colors.orange', nil, nil, nil)
-- highlight('TSUnderline', 'colors.orange', nil, nil, nil)
-- highlight('TSTitle', 'colors.orange', nil, nil, nil)
-- highlight('TSLiteral', 'colors.orange', nil, nil, nil)
-- highlight('TSURI', 'colors.orange', nil, nil, nil)
-- highlight('TSTag', colors.cyan, nil, nil, nil)
-- highlight('TSTagDelimiter', colors.white, nil, nil, nil)
--}}}
-- -- LSP {{{
-- highlight('LspDiagnosticsDefaultError', colors.red, nil, nil, nil)
-- highlight('LspDiagnosticsDefaultWarning', colors.yellow, nil, nil, nil)
-- highlight('LspDiagnosticsDefaultInformation', colors.cyan, nil, nil, nil)
-- highlight('LspDiagnosticsDefaultHint', colors.cyan, nil, nil, nil)
-- highlight('LspDiagnosticsUnderlineError', colors.red, nil, 'undercurl', nil)
-- highlight('LspDiagnosticsUnderlineWarning', colors.yellow, nil, 'undercurl', nil)
-- highlight('LspDiagnosticsUnderlineInformation', colors.cyan, nil, 'undercurl', nil)
-- highlight('LspDiagnosticsUnderlineHint', colors.cyan, nil, 'undercurl', nil)
-- highlight('LspReferenceText', colors.orange, nil, nil, nil)
-- highlight('LspReferenceRead', colors.orange, nil, nil, nil)
-- highlight('LspReferenceWrite', colors.orange, nil, nil, nil)
--}}}

-- LANGUAGES
-- HTML {{{
highlight('htmlBold', nil, nil, 'bold', nil)
highlight('htmlItalic', nil, nil, 'italic', nil)
highlight('htmlLink', colors.blue, nil, 'underline', nil)
highlight('htmlTitle', colors.yellow, nil, nil, nil)
highlight('htmlH1', colors.h1, nil, nil, nil)
highlight('htmlH2', colors.h2 , nil, nil, nil)
highlight('htmlH3', colors.h3, nil, nil, nil)
highlight('htmlH4', colors.h4, nil, nil, nil)
highlight('htmlH5', colors.h5, nil, nil, nil)
highlight('htmlH6', colors.h6, nil, nil, nil)
---}}}

-- PLUGINS
-- IndentBlankine {{{
highlight('IndentBlanklineChar', '#484646', nil, nil, nil)
--}}}
-- Netrw {{{
highlight('netrwDir', colors.aqua, nil, nil, nil)
highlight('netrwClassify', colors.aqua, nil, nil, nil)
highlight('netrwLink', colors.gray, nil, nil, nil)
highlight('netrwSymLink', colors.fg1, nil, nil, nil)
highlight('netrwExe', colors.yellow, nil, nil, nil)
highlight('netrwComment', colors.gray, nil, nil, nil)
highlight('netrwList', colors.blue, nil, nil, nil)
highlight('netrwHelpCmd', colors.aqua, nil, nil, nil)
highlight('netrwCmdSep', colors.fg3, nil, nil, nil)
highlight('netrwVersion', colors.green, nil, nil, nil)
--}}}
-- Vimwiki {{{
highlight('VimwikiHeader1', colors.h1, nil, 'bold', nil)
highlight('VimwikiHeader2', colors.h2, nil, 'bold', nil)
highlight('VimwikiHeader3', colors.h3, nil, 'bold', nil)
highlight('VimwikiHeader4', colors.h4, nil, 'bold', nil)
highlight('VimwikiHeader5', colors.h5, nil, 'bold', nil)
highlight('VimwikiHeader6', colors.h6, nil, 'bold', nil)
highlight('VimwikiHeaderChar', colors.bg2, nil, 'bold', nil)
highlight('VimwikiLink', colors.aqua, nil, 'underline', nil)
highlight('VimwikiCode', colors.green, nil, nil, nil)
--}}}
-- Illuminate {{{
highlight('illuminatedWord', colors.yellow, colors.bg1, 'bold', nil)
highlight('illuminatedCurWord', nil, nil, nil, nil)
--}}}
-- NvimTree {{{
highlight('NvimTreeSymlink', colors.fg1, nil, nil, nil)
highlight('NvimTreeFolderName', colors.green, nil, nil, nil)
highlight('NvimTreeRootFolder', colors.gray, nil, nil, nil)
highlight('NvimTreeFolderIcon', colors.orange, nil, nil, nil)
highlight('NvimTreeEmptyFolderName', colors.green, nil, nil, nil)
highlight('NvimTreeOpenedFolderName', colors.green, nil, nil, nil)
highlight('NvimTreeExecFile', colors.fg1, nil, nil, nil)
highlight('NvimTreeOpenedFile', colors.fg1, nil, nil, nil)
highlight('NvimTreeSpecialFile', colors.fg1, nil, nil, nil)
highlight('NvimTreeImageFile', colors.fg1, nil, nil, nil)
highlight('NvimTreeMarkdownFile', colors.fg1, nil, nil, nil)
highlight('NvimTreeIndentMarker', colors.grey, nil, nil, nil)
highlight('NvimTreeGitDirty', colors.yellow, nil, nil, nil)
highlight('NvimTreeGitStaged', colors.blue, nil, nil, nil)
highlight('NvimTreeGitMerge', colors.orange, nil, nil, nil)
highlight('NvimTreeGitRenamed', colors.purple, nil, nil, nil)
highlight('NvimTreeGitNew', colors.aqua, nil, nil, nil)
highlight('NvimTreeGitDeleted', colors.red, nil, nil, nil)
--}}}
-- Neogit {{{
highlight('NeogitDiffAddHighlight', nil, colors.bg01, 'bold', nil)
highlight('NeogitDiffDeleteHighlight', nil, colors.bg01, 'bold', nil)
highlight('NeogitDiffContextHighlight', nil, colors.bg01, nil, nil)
highlight('NeogitHunkHeader', colors.yellow, colors.bg1, nil, nil)
highlight('NeogitHunkHeaderHighlight', colors.yellow, colors.bg1, 'bold', nil)
--}}}

if vim.fn.exists('g:gruvpops_clearbg') then
	if (vim.g.gruvpops_clearbg == 1) then
		highlight('Normal', colors.fg1, none, nil, nil)
	end
end
