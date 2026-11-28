-- Problems panel, inline diagnostics, code action picker, LSP progress.

require('packinstall').add {
  'https://github.com/folke/trouble.nvim',
  'https://github.com/j-hui/fidget.nvim',
  'https://github.com/rachartier/tiny-inline-diagnostic.nvim',
  'https://github.com/rachartier/tiny-code-action.nvim',
}

local util = require 'plugins.util'
local map = util.map
local try = util.try

-- ---------------------------------------------------------------- problems panel, diagnostics
try('trouble', function()
  require('trouble').setup {}
  map('n', '<leader>xx', '<cmd>Trouble diagnostics toggle<CR>', 'Workspace diagnostics')
  map('n', '<leader>xb', '<cmd>Trouble diagnostics toggle filter.buf=0<CR>', 'Buffer diagnostics')
  map('n', '<leader>xq', '<cmd>Trouble qflist toggle<CR>', 'Quickfix list')
  map('n', '<leader>xL', '<cmd>Trouble loclist toggle<CR>', 'Location list (panel)')
  map('n', '<leader>xr', '<cmd>Trouble lsp_references toggle<CR>', 'References (panel)')
end)
try('tiny-inline-diagnostic', function()
  vim.diagnostic.config { virtual_text = false }
  require('tiny-inline-diagnostic').setup {
    preset = 'modern',
    options = { use_icons_from_diagnostic = true, multilines = { enabled = true } },
  }
  -- <leader>xv: switch between tiny-inline (cursor line only, default) and plain virtual text on every line
  local all_lines = false
  map('n', '<leader>xv', function()
    all_lines = not all_lines
    if all_lines then
      require('tiny-inline-diagnostic').disable()
      vim.diagnostic.config { virtual_text = { spacing = 2, prefix = '●' } }
    else
      vim.diagnostic.config { virtual_text = false }
      require('tiny-inline-diagnostic').enable()
    end
    vim.notify('diagnostics: ' .. (all_lines and 'every line' or 'cursor line (tiny-inline)'))
  end, 'Toggle inline diagnostics style')
end)
-- Code actions in a Telescope picker with a preview of the change (replaces the plain vim.ui.select list)
try('tiny-code-action', function()
  require('tiny-code-action').setup {
    picker = {
      'telescope',
      opts = { layout_strategy = 'horizontal', layout_config = { horizontal = { width = 0.8, height = 0.8, preview_width = 0.5 } } },
    },
  }
  map({ 'n', 'x' }, '<leader>ca', function() require('tiny-code-action').code_action() end, 'Code action (preview)')
end)
try('fidget', function()
  require('fidget').setup {}
end)
