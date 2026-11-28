-- Code navigation: outline, folds (ufo), treesitter context and textobjects.

require('packinstall').add {
  'https://github.com/hedyhli/outline.nvim',
  'https://github.com/kevinhwang91/promise-async',
  'https://github.com/kevinhwang91/nvim-ufo',
  'https://github.com/nvim-treesitter/nvim-treesitter-context',
  { src = 'https://github.com/nvim-treesitter/nvim-treesitter-textobjects', version = 'main' },
}

local util = require 'plugins.util'
local map = util.map
local try = util.try

-- ---------------------------------------------------------------- code navigation
try('outline', function()
  require('outline').setup {}
  map('n', '<leader>cs', '<cmd>Outline<CR>', 'Symbols outline')
end)
try('ufo', function()
  vim.o.foldcolumn = '0'
  vim.o.foldlevel = 99
  vim.o.foldlevelstart = 99
  vim.o.foldenable = true
  local ufo = require 'ufo'
  ufo.setup { provider_selector = function() return { 'treesitter', 'indent' } end }
  map('n', 'zR', ufo.openAllFolds, 'Open all folds')
  map('n', 'zM', ufo.closeAllFolds, 'Close all folds')
  map('n', 'zp', function()
    if not ufo.peekFoldedLinesUnderCursor() then vim.lsp.buf.hover() end
  end, 'Peek fold')
end)
try('treesitter-context', function()
  require('treesitter-context').setup { max_lines = 3 }
end)
try('textobjects', function()
  require('nvim-treesitter-textobjects').setup { select = { lookahead = true } }
  local sel = require 'nvim-treesitter-textobjects.select'
  local mv = require 'nvim-treesitter-textobjects.move'
  for lhs, q in pairs { af = '@function.outer', ['if'] = '@function.inner', ac = '@class.outer', ic = '@class.inner', aa = '@parameter.outer', ia = '@parameter.inner' } do
    map({ 'x', 'o' }, lhs, function() sel.select_textobject(q, 'textobjects') end, q)
  end
  map({ 'n', 'x', 'o' }, ']f', function() mv.goto_next_start('@function.outer', 'textobjects') end, 'Next function')
  map({ 'n', 'x', 'o' }, '[f', function() mv.goto_previous_start('@function.outer', 'textobjects') end, 'Previous function')
  map({ 'n', 'x', 'o' }, ']k', function() mv.goto_next_start('@class.outer', 'textobjects') end, 'Next class')
  map({ 'n', 'x', 'o' }, '[k', function() mv.goto_previous_start('@class.outer', 'textobjects') end, 'Previous class')
end)
map('n', '<leader>ci', function()
  vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled())
end, 'Toggle inlay hints')
