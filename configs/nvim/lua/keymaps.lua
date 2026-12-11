local map = vim.keymap.set

-- VS Code style
map({ 'n', 'x' }, '<C-s>', '<cmd>write<CR>', { desc = 'Save' })
map('i', '<C-s>', '<Esc><cmd>write<CR>', { desc = 'Save' })
map({ 'n', 'x' }, '<C-/>', 'gc', { remap = true, desc = 'Toggle comment' })
map({ 'n', 'x' }, '<C-_>', 'gc', { remap = true, desc = 'Toggle comment' }) -- terminals that send Ctrl+/ as Ctrl+_
map('n', '<C-/>', 'gcc', { remap = true, desc = 'Toggle comment' })
map('n', '<C-_>', 'gcc', { remap = true, desc = 'Toggle comment' })
map('n', '<A-j>', '<cmd>move .+1<CR>==', { desc = 'Move line down' })
map('n', '<A-k>', '<cmd>move .-2<CR>==', { desc = 'Move line up' })
map('x', '<A-j>', ":move '>+1<CR>gv=gv", { desc = 'Move lines down' })
map('x', '<A-k>', ":move '<-2<CR>gv=gv", { desc = 'Move lines up' })

-- editing
map('n', '<Esc>', '<cmd>nohlsearch<CR>')
map('n', 'J', 'mzJ`z', { desc = 'Join lines, keep the cursor' })
map('n', 'c*', '*Ncgn', { desc = 'Change word, . repeats on the next match' })
map('x', '<', '<gv')
map('x', '>', '>gv')

-- buffers and windows
map('n', '<S-h>', '<cmd>bprevious<CR>', { desc = 'Previous buffer' })
map('n', '<S-l>', '<cmd>bnext<CR>', { desc = 'Next buffer' })
map('n', '<leader>bx', '<cmd>bdelete<CR>', { desc = 'Close buffer' })
map('n', 'ss', '<cmd>split<CR>', { desc = 'Split horizontally' })
map('n', 'sv', '<cmd>vsplit<CR>', { desc = 'Split vertically' })
-- s + h/j/k/l moves between windows (Ctrl+L stays Neovim's: clear multicursors and search highlight)
map('n', 'sh', '<C-w>h', { desc = 'Window left' })
map('n', 'sj', '<C-w>j', { desc = 'Window below' })
map('n', 'sk', '<C-w>k', { desc = 'Window above' })
map('n', 'sl', '<C-w>l', { desc = 'Window right' })

-- terminal (Ctrl+` like VS Code, where the terminal can send it)
local term = { buf = nil, win = nil, prev = nil }
local function toggle_terminal()
  if term.win and vim.api.nvim_win_is_valid(term.win) then
    vim.api.nvim_win_hide(term.win)
    term.win = nil
    if term.prev and vim.api.nvim_win_is_valid(term.prev) then
      vim.api.nvim_set_current_win(term.prev)
    end
    return
  end
  term.prev = vim.api.nvim_get_current_win()
  vim.cmd 'botright 12split'
  term.win = vim.api.nvim_get_current_win()
  if term.buf and vim.api.nvim_buf_is_valid(term.buf) then
    vim.api.nvim_win_set_buf(term.win, term.buf)
  else
    vim.cmd.terminal()
    term.buf = vim.api.nvim_get_current_buf()
    vim.bo[term.buf].buflisted = false
  end
  vim.cmd.startinsert()
end
map({ 'n', 't' }, '<C-`>', toggle_terminal, { desc = 'Toggle terminal' })
map('n', '<leader>t', toggle_terminal, { desc = 'Toggle terminal' })
map('t', '<Esc><Esc>', '<C-\\><C-n>', { desc = 'Leave terminal mode' })

map('n', '<leader>m', '<cmd>make<CR>', { desc = 'Run :make' })
map('n', '<leader>q', '<cmd>qall<CR>', { desc = 'Quit' })
