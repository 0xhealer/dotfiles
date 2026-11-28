-- conform: stylua and prettier on save (installed by Mason).

require('packinstall').add {
  'https://github.com/stevearc/conform.nvim',
}

local util = require 'plugins.util'
local map = util.map
local try = util.try

-- ---------------------------------------------------------------- conform (stylua + prettier, installed by Mason)
try('conform', function()
  local prettier = { 'prettier' }
  require('conform').setup {
    formatters_by_ft = {
      lua = { 'stylua' },
      javascript = prettier,
      javascriptreact = prettier,
      typescript = prettier,
      typescriptreact = prettier,
      json = prettier,
      jsonc = prettier,
      yaml = prettier,
      html = prettier,
      css = prettier,
      scss = prettier,
      markdown = prettier,
    },
    -- Falls back to the language server for every other filetype (rustfmt, gofmt, clang-format, ...)
    format_on_save = { timeout_ms = 2000, lsp_format = 'fallback' },
  }
  map({ 'n', 'v' }, '<leader>cf', function()
    require('conform').format { async = true, lsp_format = 'fallback' }
  end, 'Format buffer')
end)
