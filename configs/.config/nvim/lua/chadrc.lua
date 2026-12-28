-- This file needs to have same structure as nvconfig.lua
-- https://github.com/NvChad/ui/blob/v3.0/lua/nvconfig.lua
-- Please read that file to know all available options :(

---@type ChadrcConfig
local M = {}

-- The dashboard is for a plain `nvim`. When a command opens something instead,
-- as in the cfv, se and ng aliases, it would take over that window.
local function started_with_command()
  return vim.iter(vim.v.argv):skip(1):any(function(arg)
    return arg == "-c" or vim.startswith(arg, "+")
  end)
end

M.base46 = {
	theme = require("desktop_theme").pick(),
  transparency = true,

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
  load_on_startup = not started_with_command(),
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
