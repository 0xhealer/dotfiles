-- Git diff view and project-wide search/replace.

require('packinstall').add {
  'https://github.com/sindrets/diffview.nvim',
  'https://github.com/MagicDuck/grug-far.nvim',
}

local util = require 'plugins.util'
local map = util.map
local try = util.try

-- ---------------------------------------------------------------- git and search/replace
try('diffview', function()
  require('diffview').setup {}
  map('n', '<leader>gd', '<cmd>DiffviewOpen<CR>', 'Diff view (working tree)')
  map('n', '<leader>gD', '<cmd>DiffviewClose<CR>', 'Close diff view')
  map('n', '<leader>gh', '<cmd>DiffviewFileHistory %<CR>', 'File history')
  map('n', '<leader>gH', '<cmd>DiffviewFileHistory<CR>', 'Repo history')
end)
try('grug-far', function()
  local gf = require 'grug-far'
  gf.setup {}
  map('n', '<leader>rr', function() gf.open {} end, 'Replace in project')
  map('n', '<leader>rw', function() gf.open { prefills = { search = vim.fn.expand '<cword>' } } end, 'Replace word in project')
  map('v', '<leader>rw', function() gf.with_visual_selection() end, 'Replace selection in project')
  map('n', '<leader>rf', function() gf.open { prefills = { search = vim.fn.expand '<cword>', paths = vim.fn.expand '%' } } end, 'Replace word in file')
end)
