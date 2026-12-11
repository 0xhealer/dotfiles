-- Debugging C with nvim-dap and nvim-dap-view, F-keys as in VS Code.
-- Adapter: gdb 14+ (built-in DAP, `gdb -i dap`) on Linux, lldb-dap (ships with LLVM) where gdb is missing.
-- Build with -g (for example `cc -g -O0 main.c -o main`), then F5 and give the program path.
local dap = require 'dap'
local view = require 'dap-view'
view.setup {}

dap.adapters.gdb = { type = 'executable', command = 'gdb', args = { '--interpreter=dap', '--eval-command', 'set print pretty on' } }
dap.adapters.lldb = { type = 'executable', command = 'lldb-dap', name = 'lldb' }

local adapter = vim.fn.executable 'gdb' == 1 and 'gdb' or 'lldb'
local function program()
  return vim.fn.input('Program: ', vim.fn.getcwd() .. '/', 'file')
end
dap.configurations.c = {
  { name = 'Launch', type = adapter, request = 'launch', program = program, cwd = '${workspaceFolder}', stopAtBeginningOfMainSubprogram = false },
  { name = 'Launch with arguments', type = adapter, request = 'launch', program = program, cwd = '${workspaceFolder}',
    args = function()
      return vim.split(vim.fn.input 'Arguments: ', ' ', { trimempty = true })
    end },
}
dap.configurations.cpp = dap.configurations.c

-- the panels open with a session and close when it ends
dap.listeners.before.attach['dots'] = view.open
dap.listeners.before.launch['dots'] = view.open
dap.listeners.before.event_terminated['dots'] = view.close
dap.listeners.before.event_exited['dots'] = view.close

vim.fn.sign_define('DapBreakpoint', { text = '●', texthl = 'DiagnosticError' })
vim.fn.sign_define('DapBreakpointCondition', { text = '◆', texthl = 'DiagnosticWarn' })
vim.fn.sign_define('DapStopped', { text = '▶', texthl = 'DiagnosticOk', linehl = 'Visual' })

local map = vim.keymap.set
map('n', '<F5>', dap.continue, { desc = 'Debug: start / continue' })
map('n', '<S-F5>', dap.terminate, { desc = 'Debug: stop' })
map('n', '<F9>', dap.toggle_breakpoint, { desc = 'Debug: toggle breakpoint' })
map('n', '<F10>', dap.step_over, { desc = 'Debug: step over' })
map('n', '<F11>', dap.step_into, { desc = 'Debug: step into' })
map('n', '<S-F11>', dap.step_out, { desc = 'Debug: step out' })
map('n', '<leader>db', dap.toggle_breakpoint, { desc = 'Debug: toggle breakpoint' })
map('n', '<leader>dB', function()
  dap.set_breakpoint(vim.fn.input 'Condition: ')
end, { desc = 'Debug: conditional breakpoint' })
map('n', '<leader>dc', dap.run_to_cursor, { desc = 'Debug: run to cursor' })
map('n', '<leader>dv', view.toggle, { desc = 'Debug: toggle panels' })
