vim.g.mapleader = ' '
vim.g.maplocalleader = ' '

vim.o.number = true
vim.o.relativenumber = true
vim.o.cursorline = true
vim.o.signcolumn = 'yes'
vim.o.mouse = 'a'
vim.o.winborder = 'rounded'
vim.o.scrolloff = 8
vim.o.wrap = false

vim.o.shiftwidth = 2
vim.o.tabstop = 2
vim.o.expandtab = true
vim.o.smartindent = true

vim.o.ignorecase = true
vim.o.smartcase = true
vim.o.splitright = true
vim.o.splitbelow = true
vim.o.undofile = true
vim.o.updatetime = 250

vim.o.list = true
vim.opt.listchars = { tab = '» ', trail = '·', nbsp = '␣' }

-- fuzzy matching, popup even for one match, select the first item without inserting it
vim.o.completeopt = 'fuzzy,menuone,noinsert,popup'

-- the system clipboard, set after startup so it does not slow it down
vim.schedule(function()
  vim.o.clipboard = 'unnamedplus'
end)

-- Windows: :terminal, :! and :make use PowerShell 7 when it is installed (:help shell-powershell)
if vim.fn.has 'win32' == 1 and vim.fn.executable 'pwsh' == 1 then
  vim.o.shell = 'pwsh'
  vim.o.shellcmdflag = '-NoLogo -NoProfile -ExecutionPolicy RemoteSigned -Command [Console]::InputEncoding=[Console]::OutputEncoding=[System.Text.Encoding]::UTF8;'
  vim.o.shellredir = '2>&1 | %%{ "$_" } | Out-File %s; exit $LastExitCode'
  vim.o.shellpipe = '2>&1 | %%{ "$_" } | Tee-Object %s; exit $LastExitCode'
  vim.o.shellquote = ''
  vim.o.shellxquote = ''
end

local group = vim.api.nvim_create_augroup('dots.options', {})

vim.api.nvim_create_autocmd('TextYankPost', {
  group = group,
  callback = function()
    vim.hl.on_yank()
  end,
})

-- Treesitter highlighting for every language with a parser. Neovim ships parsers for C, Lua, Markdown,
-- Vimscript and help; other languages keep regex syntax highlighting.
vim.api.nvim_create_autocmd('FileType', {
  group = group,
  callback = function(ev)
    pcall(vim.treesitter.start, ev.buf)
  end,
})

-- o/O on a comment line do not continue the comment
vim.api.nvim_create_autocmd('FileType', {
  group = group,
  callback = function()
    vim.opt_local.formatoptions:remove 'o'
  end,
})
