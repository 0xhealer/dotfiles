-- Setup for coding next to an agent (Claude Code, Codex, ...) running in another terminal.
-- Idea from https://www.devas.life/effective-neovim-setup-for-agentic-coding-towards-2027/

local group = vim.api.nvim_create_augroup('user-agentic', { clear = true })

-- Reload buffers the agent changed on disk
vim.api.nvim_create_autocmd({ 'FocusGained', 'BufEnter', 'CursorHold', 'TermLeave' }, {
  group = group,
  callback = function()
    if vim.fn.mode() ~= 'c' and vim.fn.getcmdwintype() == '' then
      vim.cmd 'silent! checktime'
    end
  end,
})
vim.api.nvim_create_autocmd('FileChangedShellPost', {
  group = group,
  callback = function()
    vim.notify('Reloaded: file changed on disk', vim.log.levels.INFO)
  end,
})

-- Cursorline only in the active window
vim.api.nvim_create_autocmd({ 'WinEnter', 'BufEnter' }, {
  group = group,
  callback = function()
    vim.wo.cursorline = true
  end,
})
vim.api.nvim_create_autocmd('WinLeave', {
  group = group,
  callback = function()
    vim.wo.cursorline = false
  end,
})

-- Paths and snippets to paste into the agent
local function rel_path()
  return vim.fn.fnamemodify(vim.api.nvim_buf_get_name(0), ':.')
end
local function copy(text, what)
  vim.fn.setreg('+', text)
  vim.notify('Copied ' .. what .. ': ' .. text)
end
vim.keymap.set('n', '<leader>yf', function()
  copy(rel_path() .. '#L' .. vim.fn.line '.', 'relative path')
end, { desc = 'Copy relative path#line' })
vim.keymap.set('n', '<leader>yp', function()
  copy(vim.fn.fnamemodify(vim.api.nvim_buf_get_name(0), ':p') .. '#L' .. vim.fn.line '.', 'absolute path')
end, { desc = 'Copy absolute path#line' })
vim.keymap.set('v', '<leader>cc', function()
  local s, e = vim.fn.line 'v', vim.fn.line '.'
  if s > e then
    s, e = e, s
  end
  local lines = vim.api.nvim_buf_get_lines(0, s - 1, e, false)
  local text = ('```%s filename="%s" line="%d"\n%s\n```'):format(vim.bo.filetype, rel_path(), s, table.concat(lines, '\n'))
  vim.api.nvim_feedkeys(vim.keycode '<Esc>', 'nx', false)
  copy(text, 'code block')
end, { desc = 'Copy selection as Markdown code block' })

-- Follow `theme` switches made in another terminal
local theme_file = vim.fn.expand '~/.config/theme/nvim-colorscheme'
local last = vim.uv.fs_stat(theme_file)
vim.api.nvim_create_autocmd('FocusGained', {
  group = group,
  callback = function()
    local st = vim.uv.fs_stat(theme_file)
    if st and (not last or st.mtime.sec ~= last.mtime.sec or st.mtime.nsec ~= last.mtime.nsec) then
      last = st
      load_theme()
    end
  end,
})
