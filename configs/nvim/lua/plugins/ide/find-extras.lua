-- Extra keys for the explorer, terminal and Telescope pickers.

local util = require 'plugins.util'
local map = util.map

-- ---------------------------------------------------------------- explorer, terminal, find extras
map('n', '<leader>e', '<cmd>Oil<CR>', 'Explorer (parent directory)')
map('n', '<leader>E', function() require('oil').open_float(nil, { preview = {} }) end, 'Explorer (float)')
map('n', '<leader>T', function() Snacks.terminal.toggle() end, 'Terminal')
map('n', '<leader>fS', function() require('telescope.builtin').lsp_dynamic_workspace_symbols() end, 'Find workspace symbols')
map('n', '<leader>fG', function() require('telescope.builtin').git_files() end, 'Find git files')
