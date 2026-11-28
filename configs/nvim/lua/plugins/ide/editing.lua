-- Editing helpers: render-markdown, lazydev, hiding values in .env files.

require('packinstall').add {
  'https://github.com/MeanderingProgrammer/render-markdown.nvim',
  'https://github.com/folke/lazydev.nvim',
}

local util = require 'plugins.util'
local try = util.try

-- ---------------------------------------------------------------- editing helpers
try('render-markdown', function()
  require('render-markdown').setup {
    latex = { enabled = false }, -- no latex2text/utftex installed
    -- Tables: keep the source column layout ('raw') instead of re-padding cells from a concealed-width guess, which pushed the
    -- right border out of line whenever a cell held **bold** or a [link](url); 'normal' drops the extra top/bottom border rows
    -- (a table with an empty header row otherwise shows three blank boxes).
    pipe_table = { cell = 'raw', style = 'normal' },
    win_options = { conceallevel = { default = 0, rendered = 3 }, concealcursor = { default = '', rendered = '' } },
  }
end)
-- hide the values in .env files (cloak.nvim is unmaintained): conceal everything after the "=", :EnvToggle shows it
vim.api.nvim_create_autocmd('BufWinEnter', {
  group = vim.api.nvim_create_augroup('user-env-hide', { clear = true }),
  pattern = { '.env', '.env.*', '*.env' },
  callback = function()
    if vim.w.env_hidden then
      return
    end
    vim.w.env_hidden = true
    vim.wo.conceallevel = 2
    vim.wo.concealcursor = 'nvic'
    vim.fn.matchadd('Conceal', [[\v^[^#=]+\=\zs.+$]], 10, -1, { conceal = '*' })
  end,
})
vim.api.nvim_create_user_command('EnvToggle', function()
  vim.wo.conceallevel = vim.wo.conceallevel == 0 and 2 or 0
end, { desc = 'Show or hide the values in a .env file' })
try('lazydev', function()
  require('lazydev').setup {}
end)
