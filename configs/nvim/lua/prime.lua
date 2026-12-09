-- Picks from ThePrimeagen/init.lua (remaps, harpoon, undotree, fugitive) on top of this config.
-- Keys that clash with this setup are left out: <C-j>/<C-k> stay diagnostics, <leader>h* stays gitsigns (hunks).

require('packinstall').add {
  { src = 'https://github.com/ThePrimeagen/harpoon', version = 'harpoon2' },
  'https://github.com/mbbill/undotree',
  'https://github.com/tpope/vim-fugitive',
}

-- Move selected lines, keep the cursor where it is when joining, centre on half-page jumps and search hits
vim.keymap.set('v', 'J', ":m '>+1<CR>gv=gv", { desc = 'Move lines down' })
vim.keymap.set('v', 'K', ":m '<-2<CR>gv=gv", { desc = 'Move lines up' })
vim.keymap.set('n', 'J', 'mzJ`z', { desc = 'Join lines (cursor stays)' })
vim.keymap.set('n', '<C-d>', '<C-d>zz', { desc = 'Half page down (centred)' })
vim.keymap.set('n', '<C-u>', '<C-u>zz', { desc = 'Half page up (centred)' })
vim.keymap.set('n', 'n', 'nzzzv', { desc = 'Next match (centred)' })
vim.keymap.set('n', 'N', 'Nzzzv', { desc = 'Previous match (centred)' })

vim.keymap.set('x', '<leader>p', [["_dP]], { desc = 'Paste over selection (keep register)' })
vim.keymap.set('i', '<C-c>', '<Esc>', { desc = 'Escape' })
vim.keymap.set('n', 'Q', '<nop>')
vim.keymap.set('n', '<leader>k', '<cmd>lnext<CR>zz', { desc = 'Next location' })
vim.keymap.set('n', '<leader>j', '<cmd>lprev<CR>zz', { desc = 'Previous location' })
vim.keymap.set('n', '<leader>rs', [[:%s/\<<C-r><C-w>\>/<C-r><C-w>/gI<Left><Left><Left>]], { desc = 'Substitute word under cursor' })
if vim.fn.has 'unix' == 1 then -- no chmod on Windows
  vim.keymap.set('n', '<leader>X', '<cmd>silent !chmod +x %<CR>', { desc = 'chmod +x this file' })
end

-- Jump to another project in tmux (needs the tmux-sessionizer script from this repo)
if vim.env.TMUX then
  vim.keymap.set('n', '<C-f>', '<cmd>silent !tmux neww tmux-sessionizer<CR>', { desc = 'tmux-sessionizer' })
end

vim.o.hlsearch = false

-- harpoon 2: pin a few files per project and jump between them
local harpoon = require 'harpoon'
harpoon:setup()
vim.keymap.set('n', '<leader>a', function() harpoon:list():add() end, { desc = 'Harpoon: add file' })
vim.keymap.set('n', '<C-e>', function() harpoon.ui:toggle_quick_menu(harpoon:list()) end, { desc = 'Harpoon: menu' })
for i = 1, 4 do
  vim.keymap.set('n', '<leader>' .. i, function() harpoon:list():select(i) end, { desc = 'Harpoon: file ' .. i })
end

-- undo history tree and git (fugitive)
vim.keymap.set('n', '<leader>u', vim.cmd.UndotreeToggle, { desc = 'Undo tree' })
vim.keymap.set('n', '<leader>gs', vim.cmd.Git, { desc = 'Git status (fugitive)' })
vim.keymap.set('n', '<leader>gP', '<cmd>Git push<CR>', { desc = 'Git push' })
vim.keymap.set('n', '<leader>gp', '<cmd>Git pull --rebase<CR>', { desc = 'Git pull --rebase' })
