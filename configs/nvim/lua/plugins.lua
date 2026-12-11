-- vim.pack installs these on the first start and pins them in nvim-pack-lock.json.
-- Update: :lua vim.pack.update()
vim.pack.add({
  'https://github.com/rebelot/kanagawa.nvim',
  'https://github.com/nvim-lua/plenary.nvim', -- needed by telescope
  'https://github.com/nvim-telescope/telescope.nvim',
  'https://github.com/lewis6991/gitsigns.nvim',
  'https://github.com/mfussenegger/nvim-dap',
  'https://github.com/igorlfs/nvim-dap-view',
}, { confirm = false })

-- Kanagawa Wave; the terminal background shows through
require('kanagawa').setup {
  theme = 'wave',
  transparent = true,
  colors = { theme = { all = { ui = { bg_gutter = 'none' } } } },
}
vim.cmd.colorscheme 'kanagawa-wave'

-- Telescope: Ctrl+P like VS Code, the rest under <leader>f
local telescope = require 'telescope.builtin'
local map = vim.keymap.set
map('n', '<C-p>', telescope.find_files, { desc = 'Find files' })
map('n', '<leader>ff', telescope.find_files, { desc = 'Find files' })
map('n', '<leader>fg', telescope.live_grep, { desc = 'Find in files (ripgrep)' })
map('n', '<leader>fw', telescope.grep_string, { desc = 'Find word under cursor' })
map('n', '<leader>fb', telescope.buffers, { desc = 'Find buffers' })
map('n', '<leader><leader>', telescope.buffers, { desc = 'Find buffers' })
map('n', '<leader>fo', telescope.oldfiles, { desc = 'Recent files' })
map('n', '<leader>fd', telescope.diagnostics, { desc = 'Problems (diagnostics)' })
map('n', '<leader>fs', telescope.lsp_document_symbols, { desc = 'Symbols in file' })
map('n', '<leader>fh', telescope.help_tags, { desc = 'Help' })
map('n', '<leader>fr', telescope.resume, { desc = 'Resume last search' })

-- Gitsigns: changed lines in the gutter, hunk actions under <leader>g
local gitsigns = require 'gitsigns'
gitsigns.setup {
  on_attach = function(buf)
    local function bmap(lhs, rhs, desc)
      map('n', lhs, rhs, { buffer = buf, desc = desc })
    end
    bmap(']h', function()
      gitsigns.nav_hunk 'next'
    end, 'Next git hunk')
    bmap('[h', function()
      gitsigns.nav_hunk 'prev'
    end, 'Previous git hunk')
    bmap('<leader>gp', gitsigns.preview_hunk, 'Preview hunk')
    bmap('<leader>gr', gitsigns.reset_hunk, 'Reset hunk')
    bmap('<leader>gs', gitsigns.stage_hunk, 'Stage hunk')
    bmap('<leader>gb', gitsigns.blame_line, 'Blame line')
  end,
}
