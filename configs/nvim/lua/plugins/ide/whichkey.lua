-- which-key: shows what <Space> offers.

require('packinstall').add {
  'https://github.com/folke/which-key.nvim',
}

local util = require 'plugins.util'
local try = util.try

-- ---------------------------------------------------------------- which-key (shows what <Space> offers)
try('which-key', function()
  local wk = require 'which-key'
  wk.setup { delay = 300, preset = 'helix' }
  wk.add {
    { '<leader>b', group = 'buffers' },
    { '<leader>c', group = 'code' },
    { '<leader>d', group = 'debug' },
    { '<leader>f', group = 'find' },
    { '<leader>g', group = 'git' },
    { '<leader>h', group = 'hunks' },
    { '<leader>q', group = 'quit' },
    { '<leader>r', group = 'replace' },
    { '<leader>t', group = 'test' },
    { '<leader>x', group = 'diagnostics' },
  }
end)
