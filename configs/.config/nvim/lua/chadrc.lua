-- This file needs to have same structure as nvconfig.lua
-- https://github.com/NvChad/ui/blob/v3.0/lua/nvconfig.lua
-- Please read that file to know all available options :(

---@type ChadrcConfig
local M = {}

M.base46 = {
	theme = require("desktop_theme").pick(),
  transparency = true,
  changed_themes = {
    gruvbox_light = { base_30 = { grey = "#a3937a", grey_fg = "#7f7059" } },   -- line numbers, comments
  },

	hl_override = {
		Comment = { italic = true },
    -- CursorLineNr = {bold = true, fg = "#ffb64d", bg = "#353333"},
    -- Folded = { bg = "#242222"},
	},
}

M.ui = {
  statusline = {
    theme = "minimal",
  }
}

M.nvdash = {
  load_on_startup = true,
  header = {

     "   ▄▄▄▄▄ ",
     "   █    █",
     "   █▄▄▄▄▀",
     "▄  █  ▄  ",
     " ▀▄█▄▀   ",
     "  ▄█▄    ",
     "▄▀ █ ▀▄  ",
     "   ▀     ",
  },
}
-- M.ui = {
--       tabufline = {
--          lazyload = false
--      }
-- }

return M
