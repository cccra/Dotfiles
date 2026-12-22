require "nvchad.options"

-- add yours here!

-- local o = vim.o
-- o.cursorlineopt ='both' -- to enable cursorline!
local o = vim.o
o.relativenumber = true
o.linebreak = true
o.wildmode = 'longest:full'
o.completeopt = 'menuone,preview,noselect,noinsert'
o.hlsearch = false
o.laststatus = 1
o.ruler = true
o.rulerformat = "%#Comment#%t %r %m"
o.cursorlineopt = 'screenline,number'
