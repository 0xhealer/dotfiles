-- Colorscheme loader. No plugin: the themes are in colors/ (ayu-mirage).

-- Colorschemes (no plugin): ayu-mirage (default) in colors/, and `theme` from the wallpaper
-- `theme <name>` writes the colorscheme to use into ~/.config/theme/nvim-colorscheme
-- (ayu-mirage | theme = wallpaper colours); it is re-read on FocusGained (agentic.lua)
function _G.load_theme()
  local f = io.open(vim.fn.expand '~/.config/theme/nvim-colorscheme', 'r')
  -- default: Ayu Mirage
  local name = f and f:read('*l') or 'ayu-mirage'
  if f then
    f:close()
  end
  if not pcall(vim.cmd.colorscheme, name) then
    pcall(vim.cmd.colorscheme, 'ayu-mirage')
  end
end
load_theme()
