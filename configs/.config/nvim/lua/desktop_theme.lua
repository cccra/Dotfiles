-- Follows the desktop's light or dark theme. ~/.local/bin/theme writes the
-- colours, then calls reload() in every running Neovim.
local M = {}

M.file = os.getenv "HOME" .. "/.local/state/theme/nvim.lua"

-- themes/desktop.lua needs the file that `theme` writes.
function M.pick()
  return vim.uv.fs_stat(M.file) and "desktop" or "gruvbox_material"
end

function M.reload()
  require("nvconfig").base46.theme = M.pick()
  require("base46").load_all_highlights()
  return M.pick()
end

return M
