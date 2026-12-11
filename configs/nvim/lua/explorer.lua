-- A VS Code style sidebar on top of Neovim 0.13's built-in directory listing (:help dir.lua).
-- Ctrl+B toggles it. In the sidebar: Enter opens a folder in place or a file in the editor window,
-- - goes up, R reloads. The listing is read-only: create files with :edit path, rename and delete in a shell.
local M = {}
local width = 30

local function find_sidebar()
  for _, win in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
    if vim.w[win].dots_explorer then
      return win
    end
  end
end

function M.toggle()
  local win = find_sidebar()
  if win then
    vim.api.nvim_win_close(win, false)
    return
  end
  local dir = vim.fn.getcwd()
  vim.cmd('topleft ' .. width .. 'vsplit ' .. vim.fn.fnameescape(dir))
  win = vim.api.nvim_get_current_win()
  vim.w[win].dots_explorer = true
  vim.wo[win].winfixwidth = true
  vim.wo[win].number = false
  vim.wo[win].relativenumber = false
  vim.wo[win].signcolumn = 'no'
end

-- Enter on a file in the sidebar opens it in the window next to the sidebar, not in the sidebar.
-- dir.lua only adds its own <CR> when nothing maps to <Plug>(nvim-dir-open), so claim it here.
vim.keymap.set('n', '<Plug>(dots-dir-open)', '<Plug>(nvim-dir-open)')
vim.api.nvim_create_autocmd('FileType', {
  group = vim.api.nvim_create_augroup('dots.explorer', {}),
  pattern = 'directory',
  callback = function(ev)
    vim.keymap.set('n', '<CR>', function()
      local name = vim.api.nvim_get_current_line()
      if not vim.w.dots_explorer or name:sub(-1) == '/' then
        return '<Plug>(nvim-dir-open)'
      end
      local path = vim.fs.joinpath(vim.api.nvim_buf_get_name(ev.buf), name)
      vim.schedule(function()
        local sidebar = vim.api.nvim_get_current_win()
        vim.cmd 'wincmd l'
        if vim.w.dots_explorer then -- the sidebar is the only window
          vim.cmd 'rightbelow vsplit'
          vim.api.nvim_win_set_width(sidebar, width)
        end
        vim.cmd.edit(vim.fn.fnameescape(path))
      end)
      return ''
    end, { buffer = ev.buf, expr = true, remap = true, desc = 'Open' })
  end,
})

vim.keymap.set('n', '<C-b>', M.toggle, { desc = 'Toggle file explorer' })
vim.keymap.set('n', '-', '<Plug>(nvim-dir-up)', { desc = 'Open parent directory' })

return M
