-- vim.pack.add with visible progress. On a first launch every plugin is cloned; this installs the missing ones one
-- by one and shows "[3/22] installing name ..." in the command line, then reports any that failed (a failed clone
-- used to leave Neovim in a bare default look with no message).
local M = {}

local function name_of(spec)
  local src = spec
  if type(spec) == 'table' then
    if spec.name then
      return spec.name
    end
    src = spec.src
  end
  local base = src:gsub('/+$', ''):match '([^/]+)$' or src
  return (base:gsub('%.git$', ''))
end

local function say(text, hl, history)
  vim.api.nvim_echo({ { text, hl or 'Normal' } }, history or false, {})
  vim.cmd.redraw()
end

function M.add(specs)
  local root = vim.fn.stdpath 'data' .. '/site/pack/core/opt/'
  local missing = {}
  for _, spec in ipairs(specs) do
    if vim.fn.isdirectory(root .. name_of(spec)) == 0 then
      table.insert(missing, spec)
    end
  end
  local failed = {}
  for i, spec in ipairs(missing) do
    say(('plugins [%d/%d] installing %s ...'):format(i, #missing, name_of(spec)))
    local ok, err = pcall(vim.pack.add, { spec }, { confirm = false })
    if not ok then
      table.insert(failed, name_of(spec) .. ': ' .. tostring(err))
    end
  end
  if #missing > 0 then
    say(('plugins: %d installed, %d failed'):format(#missing - #failed, #failed), #failed > 0 and 'WarningMsg' or 'Normal', true)
  end
  -- load everything (installed plugins are only added to the runtimepath here)
  local ok, err = pcall(vim.pack.add, specs, { confirm = false })
  if not ok then
    table.insert(failed, tostring(err))
  end
  if #failed > 0 then
    vim.schedule(function()
      vim.notify('plugin install problems (check git and the network, then :lua vim.pack.update()):\n' .. table.concat(failed, '\n'), vim.log.levels.ERROR)
    end)
  end
end

return M
