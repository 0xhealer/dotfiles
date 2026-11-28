-- Gitsigns: added/changed/deleted lines in the sign column.

require('packinstall').add {
  'https://github.com/lewis6991/gitsigns.nvim',
}

-- Git added/changed/deleted lines in the sign column. See `:help gitsigns`
require('gitsigns').setup {
  on_attach = function(bufnr)
    local gs = require 'gitsigns'
    local function map(lhs, fn, desc)
      vim.keymap.set('n', lhs, fn, { buffer = bufnr, desc = desc })
    end
    map(']c', function()
      if vim.wo.diff then
        vim.cmd.normal { ']c', bang = true }
      else
        gs.nav_hunk 'next'
      end
    end, 'Next hunk')
    map('[c', function()
      if vim.wo.diff then
        vim.cmd.normal { '[c', bang = true }
      else
        gs.nav_hunk 'prev'
      end
    end, 'Previous hunk')
    map('<leader>hp', gs.preview_hunk, 'Preview hunk')
    map('<leader>hb', gs.blame_line, 'Blame line')
    map('<leader>hs', gs.stage_hunk, 'Stage hunk')
    map('<leader>hr', gs.reset_hunk, 'Reset hunk')
    map('<leader>hS', gs.stage_buffer, 'Stage buffer')
    map('<leader>gb', gs.blame_line, 'Blame line')
    map('<leader>gB', function()
      gs.blame()
    end, 'Blame buffer')
  end,
}
