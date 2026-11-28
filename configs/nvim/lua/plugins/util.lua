-- Small helpers shared by the plugin modules.
local M = {}

M.is_win = vim.fn.has 'win32' == 1

-- map(mode, lhs, rhs, desc): vim.keymap.set with just a description
function M.map(mode, lhs, rhs, desc)
  vim.keymap.set(mode, lhs, rhs, { desc = desc })
end

-- try(name, fn): run a plugin's setup, and warn instead of aborting the whole config when it fails
function M.try(name, fn)
  local ok, err = pcall(fn)
  if not ok then
    vim.schedule(function()
      vim.notify(('plugins: %s failed: %s'):format(name, err), vim.log.levels.WARN)
    end)
  end
end

return M
