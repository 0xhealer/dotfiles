-- Set <space> as the leader key
vim.g.mapleader = ' '
vim.g.maplocalleader = ' '

-- [[ Basic Keymaps ]]

local nmap = function(keys, func, desc)
  vim.keymap.set('n', keys, func, { desc = desc })
end
local vmap = function(keys, func, desc)
  vim.keymap.set('v', keys, func, { desc = desc })
end

nmap('<Esc>', '<cmd>nohlsearch<CR>')
-- Ctrl+S save and Ctrl+A select all, in every mode
vim.keymap.set({ 'n', 'x', 's', 'o' }, '<C-s>', '<cmd>write<CR>', { desc = 'Save' })
vim.keymap.set('i', '<C-s>', '<Esc><cmd>write<CR>', { desc = 'Save' })
vim.keymap.set({ 'n', 'x', 's', 'o' }, '<C-a>', '<Esc>gg<S-v>G', { desc = 'Select all' })
vim.keymap.set('i', '<C-a>', '<Esc>gg<S-v>G', { desc = 'Select all' })
nmap('<leader>W', '<cmd>wall<CR>', 'Save all buffers')

-- Buffers
nmap('<S-h>', '<cmd>bprevious<CR>', 'Previous buffer')
nmap('<S-l>', '<cmd>bnext<CR>', 'Next buffer')
nmap('[b', '<cmd>bprevious<CR>', 'Previous buffer')
nmap(']b', '<cmd>bnext<CR>', 'Next buffer')
nmap('<leader>bb', '<cmd>b#<CR>', 'Alternate buffer')
nmap('<leader>bx', '<cmd>bdelete<CR>', 'Close buffer')
nmap('<leader>bX', '<cmd>bdelete!<CR>', 'Force close buffer')
nmap('<leader>bo', '<cmd>%bdelete|edit#|bdelete#<CR>', 'Close other buffers')
nmap('<leader>bn', '<cmd>enew<CR>', 'New buffer')
nmap('<leader>bl', '<cmd>ls<CR>', 'List buffers')
for i = 1, 9 do
  nmap('<leader>b' .. i, function()
    local bufs = vim.fn.getbufinfo { buflisted = 1 }
    if bufs[i] then vim.api.nvim_set_current_buf(bufs[i].bufnr) end
  end, 'Buffer ' .. i)
end

-- Keep cursor centered while jumping search
nmap('n', 'nzz')
nmap('N', 'Nzz')

-- Keep cursor in place while joining lines with J
nmap('J', 'mzJ`z')

-- Moving selected lines up and down
vmap('J', ":m '>+1<CR>gv=gv")
vmap('K', ":m '<-2<CR>gv=gv")

-- Change the text under the cursor and be able to repeat it on every occurrence
nmap('c*', '*Ncgn')

-- Delete and change without touching the register, paste what was last yanked
nmap('x', '"_x')
nmap('<leader>p', '"0p', 'Paste last yank')
nmap('<leader>P', '"0P', 'Paste last yank (before)')
nmap('<leader>D', '"_d', 'Delete (no yank)')
vmap('<leader>D', '"_d', 'Delete (no yank)')
nmap('<leader>C', '"_c', 'Change (no yank)')
vmap('<leader>C', '"_c', 'Change (no yank)')

-- Windows and tabs
nmap('ss', '<cmd>split<CR>', 'Split horizontally')
nmap('sv', '<cmd>vsplit<CR>', 'Split vertically')
nmap('sh', '<C-w>h', 'Window left')
nmap('sj', '<C-w>j', 'Window below')
nmap('sk', '<C-w>k', 'Window above')
nmap('sl', '<C-w>l', 'Window right')
nmap('te', '<cmd>tabedit<CR>', 'New tab')
nmap('<Tab>', '<cmd>tabnext<CR>', 'Next tab')
nmap('<S-Tab>', '<cmd>tabprev<CR>', 'Previous tab')

nmap('<leader>xf', vim.diagnostic.open_float, 'Diagnostic float')
nmap('<leader>xl', vim.diagnostic.setloclist, 'Diagnostics to location list')
nmap('<leader>w', '<cmd>write<CR>', 'Save')
nmap('<leader>qq', '<cmd>qa<CR>', 'Quit all')
nmap('<leader>qQ', '<cmd>qa!<CR>', 'Quit all (discard)')

nmap('gm', '<cmd>make<CR>', 'Run the :make command')

vim.keymap.set('t', '<Esc><Esc>', '<C-\\><C-n>', { desc = 'Exit terminal mode' })

-- Open a line without continuing the comment
nmap('<leader>o', 'o<Esc>^Da', 'Open line below (no comment)')
nmap('<leader>O', 'O<Esc>^Da', 'Open line above (no comment)')

-- Close every hidden buffer that has no unsaved changes
nmap('<leader>bd', function()
  local visible = {}
  for _, w in ipairs(vim.api.nvim_list_wins()) do
    visible[vim.api.nvim_win_get_buf(w)] = true
  end
  for _, b in ipairs(vim.api.nvim_list_bufs()) do
    if vim.api.nvim_buf_is_loaded(b) and not visible[b] and not vim.bo[b].modified and vim.bo[b].buftype == '' then
      pcall(vim.api.nvim_buf_delete, b, {})
    end
  end
end, 'Close hidden buffers')

-- LSP (the built-in grn/gra/grr/gri/grt/gO still work too)
nmap('gd', vim.lsp.buf.definition, 'Go to definition')
nmap('gD', vim.lsp.buf.declaration, 'Go to declaration')
nmap('gy', vim.lsp.buf.type_definition, 'Go to type definition')
-- references is the built-in grr (a bare `gr` map would make Neovim wait before grr/gra/grn)
nmap('gI', vim.lsp.buf.implementation, 'Go to implementation')
nmap('gK', vim.lsp.buf.signature_help, 'Signature help')
vim.keymap.set('i', '<C-k>', vim.lsp.buf.signature_help, { desc = 'Signature help' })
nmap('<leader>ca', vim.lsp.buf.code_action, 'Code action')
nmap('<leader>cr', vim.lsp.buf.rename, 'Rename symbol')
nmap('<leader>cf', function()
  vim.lsp.buf.format { timeout_ms = 2000 }
end, 'Format buffer')
nmap('<C-j>', function()
  vim.diagnostic.jump { count = 1, float = true }
end, 'Next diagnostic')

-- Restart Neovim in place (save first with :wa). Run agents in a separate terminal, not :terminal here.
nmap('ZR', '<cmd>restart<CR>', 'Restart Neovim')
