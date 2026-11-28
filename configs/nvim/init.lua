-- no remote-plugin providers are used, so skip their health warnings and startup probes
for _, p in ipairs { 'node', 'perl', 'python3', 'ruby' } do
  vim.g['loaded_' .. p .. '_provider'] = 0
end

if vim.loader then
  vim.loader.enable()
end

-- Windows: a terminal opened before the toolchains were installed has a stale PATH, so make sure the
-- language tools (go, cargo, python, node, the Build Tools clang) are reachable for Mason, LSP and treesitter.
if vim.fn.has 'win32' == 1 then
  local home = vim.env.USERPROFILE or ''
  local dirs = {
    home .. '\\.cargo\\bin',
    home .. '\\go\\bin',
    (vim.env.APPDATA or '') .. '\\npm',
    (vim.env.ProgramFiles or '') .. '\\Go\\bin',
    (vim.env.ProgramFiles or '') .. '\\nodejs',
    (vim.env.ProgramFiles or '') .. '\\PowerShell\\7',
  }
  for _, py in ipairs(vim.fn.glob((vim.env.LOCALAPPDATA or '') .. '\\Programs\\Python\\Python3*', false, true)) do
    table.insert(dirs, py)
    table.insert(dirs, py .. '\\Scripts')
  end
  for _, d in ipairs(vim.fn.glob((vim.env['ProgramFiles(x86)'] or '') .. '\\Microsoft Visual Studio\\*\\BuildTools\\VC\\Tools\\Llvm\\x64\\bin', false, true)) do
    table.insert(dirs, d)
  end
  local path = ';' .. (vim.env.PATH or ''):lower() .. ';'
  for _, d in ipairs(dirs) do
    if vim.fn.isdirectory(d) == 1 and not path:find(';' .. d:lower() .. ';', 1, true) then
      vim.env.PATH = vim.env.PATH .. ';' .. d
    end
  end
end

-- Windows: terminals, :! and :make run through PowerShell 7 (pwsh), the shell used in Windows Terminal.
-- Falls back to Windows PowerShell 5.1 when pwsh is not installed. See :help shell-powershell
if vim.fn.has 'win32' == 1 then
  local sh = vim.fn.executable 'pwsh' == 1 and 'pwsh' or (vim.fn.executable 'powershell' == 1 and 'powershell' or nil)
  if sh then
    vim.o.shell = sh
    vim.o.shellcmdflag = '-NoLogo -NoProfile -ExecutionPolicy RemoteSigned -Command [Console]::InputEncoding=[Console]::OutputEncoding=[System.Text.Encoding]::UTF8;'
    vim.o.shellredir = '2>&1 | %%{ "$_" } | Out-File %s; exit $LastExitCode'
    vim.o.shellpipe = '2>&1 | %%{ "$_" } | Tee-Object %s; exit $LastExitCode'
    vim.o.shellquote = ''
    vim.o.shellxquote = ''
  end
end

-- colorschemes written by `theme` (wallpaper mode) live here
vim.opt.runtimepath:append(vim.fn.expand '~/.config/theme')

vim.g.dots_mason_tools = { 'gotestsum', 'stylua', 'prettier' } -- Go test runner for neotest (stable on Windows)

require 'keymaps'
require 'settings'
require 'plugins'
require 'prime'
require 'agentic'
require 'c_tools'
require 'statusline'
require 'snippets'
require 'plugins.ide'
require 'rust_tools'
require 'cp'
require 'keyhelp'
