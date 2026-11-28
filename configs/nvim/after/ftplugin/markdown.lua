-- Obsidian-style formatting keys in markdown buffers:
--   <C-b>  bold    visual: wrap/unwrap the selection | normal: the word under the cursor | insert: types ****
--   <C-i>  italic  visual and normal only (in a terminal <C-i> is the same key as <Tab>, so insert mode keeps Tab)
--   <C-A-i> italic in every mode (insert types **). Most terminals send it as <M-Tab>, so both spellings are mapped
-- Pressing the key again on already formatted text removes the marks. These only exist in markdown buffers, so
-- <C-b> (page up) and <C-i> (jump forward) behave normally everywhere else.
local buf = vim.api.nvim_get_current_buf()

local function text(r1, c1, r2, c2)
  return vim.api.nvim_buf_get_text(0, r1, math.max(c1, 0), r2, c2, {})[1] or ''
end

-- range is 0-based, end column exclusive
local function toggle(srow, scol, erow, ecol, mark)
  local n = #mark
  local line_e = vim.api.nvim_buf_get_lines(0, erow, erow + 1, false)[1] or ''
  local before = scol >= n and text(srow, scol - n, srow, scol) or ''
  local after = ecol + n <= #line_e and text(erow, ecol, erow, ecol + n) or ''
  local wrapped = before == mark and after == mark
  if wrapped and mark == '*' then
    -- a lone * is italic only when it is not half of a ** pair
    local b2 = scol >= 2 and text(srow, scol - 2, srow, scol) or ''
    wrapped = b2 ~= '**'
  end
  if wrapped then
    vim.api.nvim_buf_set_text(0, erow, ecol, erow, ecol + n, {})
    vim.api.nvim_buf_set_text(0, srow, scol - n, srow, scol, {})
  else
    vim.api.nvim_buf_set_text(0, erow, ecol, erow, ecol, { mark })
    vim.api.nvim_buf_set_text(0, srow, scol, srow, scol, { mark })
  end
end

local function visual(mark)
  local mode = vim.fn.mode()
  vim.cmd 'normal! \27'
  local s, e = vim.fn.getpos "'<", vim.fn.getpos "'>"
  local srow, scol, erow = s[2] - 1, s[3] - 1, e[2] - 1
  local ecol
  if mode == 'V' then
    scol = 0
    ecol = #(vim.api.nvim_buf_get_lines(0, erow, erow + 1, false)[1] or '')
  else
    -- end column is the last selected character; step over a multibyte character
    local line = vim.api.nvim_buf_get_lines(0, erow, erow + 1, false)[1] or ''
    local last = e[3] - 1
    ecol = last + #(vim.fn.strcharpart(line:sub(last + 1), 0, 1))
    ecol = math.min(ecol, #line)
  end
  toggle(srow, scol, erow, ecol, mark)
end

local function word(mark)
  local row = vim.fn.line '.' - 1
  local line = vim.api.nvim_get_current_line()
  local c = vim.fn.col '.'
  local pat = '\\k*\\%' .. c .. 'c\\k*'
  local w = vim.fn.matchstr(line, pat)
  if w == '' then
    return
  end
  local s = vim.fn.match(line, pat)
  toggle(row, s, row, s + #w, mark)
end

local o = { buffer = buf, silent = true }
vim.keymap.set('x', '<C-b>', function() visual '**' end, vim.tbl_extend('force', o, { desc = 'Bold selection' }))
vim.keymap.set('x', '<C-i>', function() visual '*' end, vim.tbl_extend('force', o, { desc = 'Italic selection' }))
vim.keymap.set('n', '<C-b>', function() word '**' end, vim.tbl_extend('force', o, { desc = 'Bold word' }))
vim.keymap.set('n', '<C-i>', function() word '*' end, vim.tbl_extend('force', o, { desc = 'Italic word' }))
vim.keymap.set('i', '<C-b>', '****<Left><Left>', vim.tbl_extend('force', o, { desc = 'Bold (type inside)' }))

-- Ctrl+Alt+I: italic everywhere, including insert mode
for _, lhs in ipairs { '<C-M-i>', '<M-Tab>' } do
  vim.keymap.set('x', lhs, function() visual '*' end, vim.tbl_extend('force', o, { desc = 'Italic selection' }))
  vim.keymap.set('n', lhs, function() word '*' end, vim.tbl_extend('force', o, { desc = 'Italic word' }))
  vim.keymap.set('i', lhs, '**<Left>', vim.tbl_extend('force', o, { desc = 'Italic (type inside)' }))
end
