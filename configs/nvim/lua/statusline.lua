-- Statusline (lualine): colours follow whatever colorscheme is active (ayu-mirage, or the wallpaper `theme`).
--   left:   mode | git branch + diff | project (folder icon, or git icon when the folder is a repo)
--   centre: file-type icon + file name
--   right:  LSP client(s) | diagnostics | recording | progress | line:col

require('packinstall').add {
  'https://github.com/nvim-lualine/lualine.nvim',
}

local ok, lualine = pcall(require, 'lualine')
if not ok then
  return
end

local function icon(cp)
  return vim.fn.nr2char(cp)
end
local I = {
  folder = icon(0xF07B), -- nf-fa-folder
  git = icon(0xE702), -- nf-dev-git
  branch = icon(0xE725), -- nf-dev-git_branch
  lsp = icon(0xF085), -- nf-fa-cogs
  error = icon(0xF057), -- nf-fa-times_circle
  warn = icon(0xF071), -- nf-fa-warning
  info = icon(0xF05A), -- nf-fa-info_circle
  hint = icon(0xF0EB), -- nf-fa-lightbulb_o
  added = icon(0xF067), -- nf-fa-plus
  modified = icon(0xF040), -- nf-fa-pencil
  removed = icon(0xF068), -- nf-fa-minus
  record = icon(0xF111), -- nf-fa-circle
  lock = icon(0xF023), -- nf-fa-lock
  edit = icon(0xF044), -- nf-fa-pencil_square_o
  left_round = icon(0xE0B6),
  right_round = icon(0xE0B4),
}

local function hl_color(name, attr)
  local h = vim.api.nvim_get_hl(0, { name = name, link = false })
  return h[attr] and ('#%06x'):format(h[attr]) or nil
end

-- Build the lualine theme from highlight groups so it matches every colorscheme
local function make_theme()
  local text = hl_color('Normal', 'fg') or '#D2D0CB'
  local dark = hl_color('EndOfBuffer', 'fg') or '#17191B' -- the colorschemes set this to the background colour
  local sel = hl_color('Visual', 'bg') or '#2E3236'
  local dim = hl_color('Comment', 'fg') or '#9EA4AC'
  local function mode(color)
    return {
      a = { fg = dark, bg = color, gui = 'bold' },
      b = { fg = text, bg = sel },
      c = { fg = text, bg = 'NONE' },
    }
  end
  return {
    normal = mode(hl_color('Statement', 'fg') or '#EE9440'),
    insert = mode(hl_color('String', 'fg') or '#F2C861'),
    visual = mode(hl_color('Constant', 'fg') or '#B3A6BC'),
    replace = mode(hl_color('DiagnosticError', 'fg') or '#FF7D6C'),
    command = mode(hl_color('Function', 'fg') or '#D0DBC4'),
    terminal = mode(hl_color('Type', 'fg') or '#8FA9B4'),
    inactive = {
      a = { fg = dim, bg = 'NONE' },
      b = { fg = dim, bg = 'NONE' },
      c = { fg = dim, bg = 'NONE' },
    },
  }
end

-- Project: folder icon, or git icon when the directory is inside a repository
local function project()
  local name = vim.api.nvim_buf_get_name(0)
  local start = (name ~= '' and vim.fn.filereadable(name) == 1) and vim.fs.dirname(name) or vim.uv.cwd()
  local git_root = vim.fs.root(start, '.git')
  local root = git_root or vim.uv.cwd() or start
  return (git_root and I.git or I.folder) .. ' ' .. vim.fs.basename(root)
end

local function project_color()
  local in_git = vim.fs.root(vim.uv.cwd() or 0, '.git') ~= nil
  return { fg = hl_color(in_git and 'Statement' or 'Directory', 'fg'), gui = 'bold' }
end

-- File-type icon from mini.icons, coloured with the icon's own highlight
local function file_icon()
  local name = vim.fn.expand '%:t'
  if name == '' then
    return ''
  end
  local ok_i, icons = pcall(function()
    return MiniIcons
  end)
  if not ok_i or not icons then
    return ''
  end
  return (icons.get('file', name))
end

local function file_icon_color()
  local name = vim.fn.expand '%:t'
  local ok_i, icons = pcall(function()
    return MiniIcons
  end)
  if name == '' or not ok_i or not icons then
    return nil
  end
  local _, hl = icons.get('file', name)
  return { fg = hl_color(hl, 'fg') }
end

local function lsp_clients()
  local names = {}
  for _, c in ipairs(vim.lsp.get_clients { bufnr = 0 }) do
    names[#names + 1] = c.name
  end
  if #names == 0 then
    return ''
  end
  return I.lsp .. ' ' .. table.concat(names, ' ')
end

local function setup()
  lualine.setup {
    options = {
      theme = make_theme(),
      globalstatus = true,
      component_separators = { left = '', right = '' },
      section_separators = { left = I.right_round, right = I.left_round },
      disabled_filetypes = { statusline = { 'snacks_dashboard' } },
    },
    sections = {
      lualine_a = { { 'mode', separator = { left = I.left_round, right = I.right_round } } },
      lualine_b = {
        { 'branch', icon = I.branch },
        {
          'diff',
          symbols = { added = I.added .. ' ', modified = I.modified .. ' ', removed = I.removed .. ' ' },
          cond = function()
            return vim.o.columns > 90
          end,
        },
      },
      lualine_c = {
        { project, color = project_color },
        { function() return '%=' end, padding = 0 },
        { file_icon, color = file_icon_color, padding = { left = 0, right = 1 } },
        {
          'filename',
          path = 0,
          padding = { left = 0, right = 1 },
          symbols = { modified = ' ' .. I.edit, readonly = ' ' .. I.lock, unnamed = '[No Name]', newfile = '[New]' },
        },
      },
      lualine_x = {
        { lsp_clients, color = function() return { fg = hl_color('Type', 'fg') } end },
        {
          'diagnostics',
          sources = { 'nvim_diagnostic' },
          symbols = { error = I.error .. ' ', warn = I.warn .. ' ', info = I.info .. ' ', hint = I.hint .. ' ' },
        },
        {
          function()
            return I.record .. ' recording @' .. vim.fn.reg_recording()
          end,
          cond = function()
            return vim.fn.reg_recording() ~= ''
          end,
          color = function() return { fg = hl_color('DiagnosticError', 'fg') } end,
        },
      },
      lualine_y = { 'progress' },
      lualine_z = { { 'location', separator = { left = I.left_round, right = I.right_round } } },
    },
    inactive_sections = {
      lualine_c = { { 'filename', path = 1 } },
      lualine_x = { 'location' },
    },
    extensions = { 'quickfix', 'oil' },
  }
end

setup()
vim.api.nvim_create_autocmd('ColorScheme', {
  group = vim.api.nvim_create_augroup('user-statusline', { clear = true }),
  callback = setup,
})
