-- Follows the desktop's light or dark theme. ~/.local/bin/theme calls reload()
-- in every running Neovim when it switches.
local M = {}

function M.pick()
  local file = io.open(os.getenv "HOME" .. "/.local/state/theme/name")
  local name = file and file:read "l"
  if file then file:close() end
  return name == "light" and "gruvbox_light" or "gruvbox_material"
end

function M.reload()
  require("nvconfig").base46.theme = M.pick()
  require("base46").load_all_highlights()
  return M.pick()
end

return M
