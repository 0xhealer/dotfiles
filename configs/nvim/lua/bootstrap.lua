-- Run by the installer (headless): nvim --headless "+runtime lua/bootstrap.lua"
-- vim.pack has already cloned the plugins while the config loaded. This waits for the rest, so nvim is
-- ready on the first normal launch: treesitter parsers (compiled with tree-sitter CLI + a C compiler)
-- and the language servers and tools from Mason.
local ok, err = pcall(function()
  require('nvim-treesitter').install(TS_PARSERS):wait(900000)
end)
if not ok then
  print('treesitter: ' .. tostring(err))
end
pcall(vim.cmd, 'MasonToolsInstallSync')
vim.cmd 'qa!'
