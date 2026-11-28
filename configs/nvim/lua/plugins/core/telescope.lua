-- Telescope: find files, grep, buffers, diagnostics and more.

require('packinstall').add {
  'https://github.com/nvim-lua/plenary.nvim',
  'https://github.com/nvim-telescope/telescope.nvim',
}

-- Telescope, see `:help telescope`
require('telescope').setup {
  defaults = {
    sorting_strategy = 'ascending',
    layout_config = { prompt_position = 'top' },
    file_ignore_patterns = { '^%.git/', 'node_modules/', 'target/' },
  },
  pickers = {
    find_files = { hidden = true },
  },
}
local builtin = require 'telescope.builtin'
vim.keymap.set('n', '<leader>ff', builtin.find_files, { desc = 'Find files' })
vim.keymap.set('n', '<leader>fg', builtin.live_grep, { desc = 'Find by grep' })
vim.keymap.set('n', '<leader>fw', builtin.grep_string, { desc = 'Find word under cursor' })
vim.keymap.set('n', '<leader>fb', builtin.buffers, { desc = 'Find buffers' })
vim.keymap.set('n', '<leader>fr', builtin.resume, { desc = 'Find resume' })
vim.keymap.set('n', '<leader>fd', builtin.diagnostics, { desc = 'Find diagnostics' })
vim.keymap.set('n', '<leader>fh', builtin.help_tags, { desc = 'Find help' })
vim.keymap.set('n', '<leader>fs', builtin.lsp_document_symbols, { desc = 'Find symbols' })
vim.keymap.set('n', '<leader>fo', builtin.oldfiles, { desc = 'Find recent files' })
vim.keymap.set('n', '<leader>fc', builtin.git_commits, { desc = 'Find git commits' })
vim.keymap.set('n', '<leader>f/', builtin.current_buffer_fuzzy_find, { desc = 'Fuzzy find in buffer' })
vim.keymap.set('n', '<leader><leader>', builtin.buffers, { desc = 'Find buffers' })
