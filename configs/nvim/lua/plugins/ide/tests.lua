-- Tests: neotest with python, go and rust adapters (<leader>t...).

require('packinstall').add {
  'https://github.com/nvim-neotest/nvim-nio',
  'https://github.com/nvim-neotest/neotest',
  'https://github.com/nvim-neotest/neotest-python',
  'https://github.com/fredrikaverpil/neotest-golang',
  'https://github.com/rouge8/neotest-rust',
}

local util = require 'plugins.util'
local map = util.map
local try = util.try

-- ---------------------------------------------------------------- tests (neotest)
try('neotest', function()
  local adapters = {}
  for _, mod in ipairs { 'neotest-python', 'neotest-golang', 'neotest-rust' } do
    local ok, a = pcall(require, mod)
    if ok then
      if mod == 'neotest-python' then
        a = a { dap = { justMyCode = false } }
      elseif mod == 'neotest-golang' then
        -- debug with the delve adapter defined above (no nvim-dap-go needed); gotestsum once Mason has installed it
        local ok_cfg, configured = pcall(a, {
          runner = vim.fn.executable 'gotestsum' == 1 and 'gotestsum' or 'go',
          dap_mode = 'manual',
          dap_manual_config = { type = 'delve', name = 'Debug test', request = 'launch', mode = 'test' },
        })
        if ok_cfg then
          a = configured
        end
      end
      table.insert(adapters, a)
    end
  end
  local nt = require 'neotest'
  nt.setup { adapters = adapters }
  map('n', '<leader>tt', function() nt.run.run() end, 'Run nearest test')
  map('n', '<leader>tf', function() nt.run.run(vim.fn.expand '%') end, 'Run file tests')
  map('n', '<leader>ta', function() nt.run.run(vim.fn.getcwd()) end, 'Run all tests')
  map('n', '<leader>tl', function() nt.run.run_last() end, 'Run last test')
  map('n', '<leader>td', function() nt.run.run { strategy = 'dap' } end, 'Debug nearest test')
  map('n', '<leader>tx', function() nt.run.stop() end, 'Stop test')
  map('n', '<leader>ts', function() nt.summary.toggle() end, 'Test summary')
  map('n', '<leader>to', function() nt.output.open { enter = true } end, 'Test output')
  map('n', '<leader>tO', function() nt.output_panel.toggle() end, 'Test output panel')
  map('n', '<leader>tw', function() nt.watch.toggle(vim.fn.expand '%') end, 'Watch file tests')
end)
