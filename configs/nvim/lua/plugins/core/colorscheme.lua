-- Colorscheme loader.
--   ayu-mirage (default)  colors/ayu-mirage.lua, no plugin
--   kanagawa              Kanagawa Wave (rebelot/kanagawa.nvim) with a slightly darker background than stock
--   theme                 the wallpaper's colours, written by `theme wallpaper` to ~/.config/theme/colors/theme.lua
-- `theme <name>` writes the colorscheme to use into ~/.config/theme/nvim-colorscheme; it is re-read on FocusGained
-- (agentic.lua).

require('packinstall').add {
  'https://github.com/rebelot/kanagawa.nvim',
}

local kanagawa_ready = false
local function setup_kanagawa()
  if kanagawa_ready then
    return
  end
  kanagawa_ready = true
  require('kanagawa').setup {
    theme = 'wave',
    background = { dark = 'wave' },
    -- only the backgrounds (sumiInk0-3) are one step darker than stock Kanagawa Wave
    colors = { palette = { sumiInk0 = '#101016', sumiInk1 = '#14141A', sumiInk2 = '#16161D', sumiInk3 = '#181820' } },
  }
end

function _G.load_theme()
  local f = io.open(vim.fn.expand '~/.config/theme/nvim-colorscheme', 'r')
  -- default: Ayu Mirage
  local name = f and f:read '*l' or 'ayu-mirage'
  if f then
    f:close()
  end
  if name == 'kanagawa' then
    local ok = pcall(setup_kanagawa)
    name = ok and 'kanagawa-wave' or 'ayu-mirage'
  end
  if not pcall(vim.cmd.colorscheme, name) then
    pcall(vim.cmd.colorscheme, 'ayu-mirage')
  end
end
load_theme()
