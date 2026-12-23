-- The desktop palette as a base46 theme. `theme` writes the colours of the
-- current set, from ~/.config/theme/palette.sh. The syntax roles are those of
-- gruvbox-material: red keywords, green functions, aqua strings, blue properties.
local p = dofile(require("desktop_theme").file)
local mix = require("base46.colors").mix

local M = { type = p.type }

local faint = mix(p.dim, p.bg, 35) -- line numbers, whitespace marks

M.base_30 = {
  white = p.fg,
  darker_black = p.surface, -- floating windows
  black = p.bg,
  black2 = p.surface, -- cursor line
  one_bg = p.surface,
  one_bg2 = p.surface_hi,
  one_bg3 = p.surface_top,
  grey = faint,
  grey_fg = p.dim, -- comments
  grey_fg2 = p.dim,
  light_grey = p.chrome,
  red = p.red,
  baby_pink = p.magenta,
  pink = p.magenta,
  line = p.surface_top, -- window separators
  green = p.green,
  vibrant_green = p.green,
  nord_blue = p.second,
  blue = p.second,
  yellow = p.accent,
  sun = p.accent,
  purple = p.magenta,
  dark_purple = p.magenta,
  teal = p.teal,
  orange = p.orange,
  cyan = p.aqua,
  statusline_bg = p.surface,
  lightbg = p.surface_hi,
  pmenu_bg = p.accent,
  folder_bg = p.second,
}

M.base_16 = {
  base00 = p.bg,
  base01 = p.surface,
  base02 = p.surface_top, -- selection
  base03 = faint,
  base04 = p.dim,
  base05 = p.fg,
  base06 = p.fg,
  base07 = p.fg,
  base08 = p.blue,
  base09 = p.orange,
  base0A = p.accent,
  base0B = p.aqua,
  base0C = p.teal,
  base0D = p.green,
  base0E = p.keyword,
  base0F = p.orange,
}

return require("base46").override_theme(M, "desktop")
