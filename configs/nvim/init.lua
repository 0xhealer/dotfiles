-- Minimal Neovim (0.13+) that works like a small VS Code: built-in LSP, completion, file browser and
-- multicursor, plus six plugins (see lua/plugins.lua). Keys: :help dots or the README.
if vim.fn.has 'nvim-0.13' == 0 then
  vim.notify('this config needs Neovim 0.13 or newer', vim.log.levels.ERROR)
  return
end

vim.loader.enable()

require 'options'
require 'keymaps'
require 'plugins'
require 'lsp'
require 'debugger'
require 'explorer'
