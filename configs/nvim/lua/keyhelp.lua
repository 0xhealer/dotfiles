-- Telescope-style keybinding search: <leader>fk, <leader>? or :Keys.
-- Type part of a key ("ff", "<C-s>") or of what it does ("rename", "harpoon") and the list narrows. Each row shows the modes,
-- the key pair and what it does; the preview pane spells it out. Everything comes from the live keymaps (global and the
-- current buffer), so new mappings with a `desc` show up on their own; a few built-in keys are listed below.
local M = {}

-- Built-in Neovim keys worth knowing that are not mappings of this config. { modes, key, description }
local builtin = {
  { 'n', 'K', 'Hover documentation for the symbol under the cursor (LSP)' },
  { 'n', 'grn', 'Rename the symbol under the cursor (LSP)' },
  { 'n x', 'gra', 'Code actions: quick fixes, imports, refactors (LSP)' },
  { 'n', 'grr', 'List every reference to the symbol (LSP)' },
  { 'n', 'gri', 'Go to the implementation (LSP)' },
  { 'n', 'gO', 'Outline: symbols of this file (LSP)' },
  { 'n', ']d', 'Jump to the next diagnostic' },
  { 'n', '[d', 'Jump to the previous diagnostic' },
  { 'n', 'gcc', 'Comment / uncomment the current line' },
  { 'x', 'gc', 'Comment / uncomment the selection' },
  { 'n', 'gd', 'Go to definition (LSP)' },
  { 'n', 'zz', 'Centre the cursor line on screen' },
  { 'n', '<C-o>', 'Jump back in the jump list' },
  { 'n', '<C-w>h/j/k/l', 'Move to the window left / down / up / right' },
  { 'n', '<C-w>v', 'Split the window vertically' },
  { 'n', '<C-w>s', 'Split the window horizontally' },
  { 'n', '<C-w>q', 'Close the current window' },
  { 'n', '%', 'Jump to the matching bracket' },
  { 'n', '*', 'Search for the word under the cursor' },
  { 'n', 'ciw', 'Change the word under the cursor' },
  { 'n', 'gg / G', 'Go to the first / last line of the file' },
  { 'n', 'u / <C-r>', 'Undo / redo' },
  { 'n', '.', 'Repeat the last change' },
  { 'n', 'q{a-z} / @{a-z}', 'Record / replay a macro' },
}

local function pretty(lhs)
  local leader = vim.g.mapleader or '\\'
  if leader == ' ' then
    leader = ' '
  end
  if lhs:sub(1, #leader) == leader and #lhs > #leader then
    return '<leader>' .. lhs:sub(#leader + 1)
  end
  return (lhs:gsub(' ', '<Space>'))
end

local function short(rhs, cb)
  if cb then
    return '(lua function)'
  end
  rhs = rhs or ''
  return #rhs > 60 and rhs:sub(1, 57) .. '...' or rhs
end

function M.collect()
  local rows, seen = {}, {}
  local function add(m, scope)
    if m.lhs:match '^<Plug>' or m.lhs:match '^<SNR>' or (m.rhs or ''):match '^<Plug>' then
      return
    end
    local desc = m.desc
    if not desc or desc == '' or desc == 'Nvim builtin' then
      return -- nothing useful to show (Neovim's own default maps are covered by the built-in list)
    end
    local key = pretty(m.lhs)
    local id = key .. '\0' .. desc
    if seen[id] then
      seen[id].modes[m.mode] = true
      return
    end
    local row = { key = key, desc = desc, modes = { [m.mode] = true }, rhs = short(m.rhs, m.callback), scope = scope }
    seen[id] = row
    rows[#rows + 1] = row
  end
  for _, mode in ipairs { 'n', 'i', 'x', 'v', 's', 'o', 't', 'c' } do
    for _, m in ipairs(vim.api.nvim_get_keymap(mode)) do
      add(m, 'global')
    end
    for _, m in ipairs(vim.api.nvim_buf_get_keymap(0, mode)) do
      add(m, 'this buffer')
    end
  end
  for _, b in ipairs(builtin) do
    local modes = {}
    for md in b[1]:gmatch '%S+' do
      modes[md] = true
    end
    rows[#rows + 1] = { key = b[2], desc = b[3], modes = modes, rhs = '', scope = 'built in' }
  end
  for _, r in ipairs(rows) do
    local ms = {}
    for md in pairs(r.modes) do
      ms[#ms + 1] = md
    end
    table.sort(ms)
    r.mode_str = table.concat(ms, '')
  end
  table.sort(rows, function(a, b)
    if a.scope ~= b.scope and (a.scope == 'built in' or b.scope == 'built in') then
      return a.scope ~= 'built in'
    end
    return a.key:lower() < b.key:lower()
  end)
  return rows
end

function M.open()
  local ok, pickers = pcall(require, 'telescope.pickers')
  if not ok then
    vim.notify('keyhelp: telescope is not available', vim.log.levels.ERROR)
    return
  end
  local finders = require 'telescope.finders'
  local conf = require('telescope.config').values
  local previewers = require 'telescope.previewers'
  local entry_display = require 'telescope.pickers.entry_display'

  local displayer = entry_display.create {
    separator = '  ',
    items = { { width = 5 }, { width = 26 }, { remaining = true } },
  }
  pickers
    .new({}, {
      prompt_title = 'Keybindings (type a key or what it does)',
      finder = finders.new_table {
        results = M.collect(),
        entry_maker = function(r)
          return {
            value = r,
            ordinal = r.key .. ' ' .. r.desc .. ' ' .. r.mode_str .. ' ' .. r.scope,
            display = function()
              return displayer { { r.mode_str, 'TelescopeResultsComment' }, { r.key, 'TelescopeResultsIdentifier' }, r.desc }
            end,
          }
        end,
      },
      sorter = conf.generic_sorter {},
      previewer = previewers.new_buffer_previewer {
        title = 'What it does',
        define_preview = function(self, entry)
          local r = entry.value
          local lines = {
            'Key          ' .. r.key,
            'Mode         ' .. r.mode_str .. '   (n normal, i insert, x/v visual, s select, o operator, t terminal, c command)',
            'From         ' .. r.scope,
            '',
            r.desc,
          }
          if r.rhs ~= '' then
            lines[#lines + 1] = ''
            lines[#lines + 1] = 'Runs         ' .. r.rhs
          end
          vim.api.nvim_buf_set_lines(self.state.bufnr, 0, -1, false, lines)
        end,
      },
    })
    :find()
end

vim.api.nvim_create_user_command('Keys', M.open, { desc = 'Search keybindings' })
vim.keymap.set('n', '<leader>fk', M.open, { desc = 'Find keybindings (key + description)' })
vim.keymap.set('n', '<leader>?', M.open, { desc = 'Find keybindings (key + description)' })

return M
