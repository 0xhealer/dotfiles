-- Competitive programming: compile, run on <name>.in, judge against <name>.out.
--   :CP / <leader>pr   compile + run (stdin from <name>.in when it exists, otherwise the clipboard-free terminal)
--   :CPTest / <leader>pt   run every <name>[.N].in and compare with the matching .out (AC / WA / RE / TLE)
--   :CPInput / <leader>pi  open <name>.in and <name>.out beside the code (create the cases here, paste from the problem page)
--   :CPTemplate / <leader>pn  fill an empty buffer with the template (also automatic for new files under cp/, contest/, codeforces/, atcoder/, cses/, leetcode/)
-- C++ builds with -std=c++20 -O2 -DLOCAL and sanitizers on Linux. Same keys and behaviour as the Emacs setup (configs/emacs/cp.el).
local M = {}
local uv = vim.uv or vim.loop
local is_win = vim.fn.has 'win32' == 1
local TIMEOUT_MS = 5000

local function tool(...)
  for _, t in ipairs { ... } do
    if vim.fn.executable(t) == 1 then
      return t
    end
  end
end

local function build_dir()
  local d = vim.fn.stdpath 'cache' .. '/cp'
  vim.fn.mkdir(d, 'p')
  return d
end

-- returns { compile = argv|nil, run = argv } for the current file, or nil + reason
local function plan(file)
  local ft = vim.bo.filetype
  local stem = vim.fn.fnamemodify(file, ':t:r')
  local exe = build_dir() .. '/' .. stem .. (is_win and '.exe' or '')
  if ft == 'cpp' then
    local cc = tool('g++', 'clang++')
    if not cc then
      return nil, 'no g++ or clang++ on PATH'
    end
    local c = { cc, '-std=c++20', '-O2', '-Wall', '-Wextra', '-Wshadow', '-DLOCAL', file, '-o', exe }
    if not is_win then
      vim.list_extend(c, { '-fsanitize=address,undefined' })
    end
    return { compile = c, run = { exe } }
  elseif ft == 'c' then
    local cc = tool('gcc', 'clang')
    if not cc then
      return nil, 'no gcc or clang on PATH'
    end
    local c = { cc, '-std=c17', '-O2', '-Wall', '-Wextra', '-DLOCAL', file, '-o', exe }
    if not is_win then
      vim.list_extend(c, { '-fsanitize=address,undefined' })
    end
    return { compile = c, run = { exe } }
  elseif ft == 'rust' then
    return { compile = { 'rustc', '--edition', '2021', '-O', file, '-o', exe }, run = { exe } }
  elseif ft == 'python' then
    return { run = { tool('python3', 'python') or 'python', file } }
  elseif ft == 'go' then
    return { run = { 'go', 'run', file } }
  elseif ft == 'java' then
    return { compile = { 'javac', '-d', build_dir(), file }, run = { 'java', '-cp', build_dir(), stem } }
  end
  return nil, 'filetype "' .. ft .. '" is not set up for CP'
end

-- run argv with stdin text; returns { code, out, err, ms, timeout }
local function exec(argv, stdin)
  local t0 = uv.hrtime()
  local res
  if vim.system then
    local p = vim.system(argv, { stdin = stdin or '', text = true, timeout = TIMEOUT_MS })
    local r = p:wait()
    res = { code = r.code, out = r.stdout or '', err = r.stderr or '', timeout = r.signal ~= 0 and r.code == 124 or r.signal == 15 }
    if r.code == 124 then
      res.timeout = true
    end
  else
    local out = vim.fn.system(argv, stdin or '')
    res = { code = vim.v.shell_error, out = out, err = '' }
  end
  res.ms = math.floor((uv.hrtime() - t0) / 1e6)
  return res
end

local function read(path)
  local f = io.open(path, 'rb')
  if not f then
    return nil
  end
  local s = f:read '*a'
  f:close()
  return s
end

local function tokens(s)
  local t = {}
  for w in (s or ''):gmatch '%S+' do
    t[#t + 1] = w
  end
  return t
end

local function same(a, b)
  local x, y = tokens(a), tokens(b)
  if #x ~= #y then
    return false
  end
  for i = 1, #x do
    if x[i] ~= y[i] then
      return false
    end
  end
  return true
end

local result_buf
local function show(lines)
  if not (result_buf and vim.api.nvim_buf_is_valid(result_buf)) then
    result_buf = vim.api.nvim_create_buf(false, true)
    vim.bo[result_buf].bufhidden = 'hide'
    vim.bo[result_buf].filetype = 'cpresult'
    pcall(vim.api.nvim_buf_set_name, result_buf, 'CP result')
  end
  vim.bo[result_buf].modifiable = true
  vim.api.nvim_buf_set_lines(result_buf, 0, -1, false, lines)
  vim.bo[result_buf].modifiable = false
  local win = vim.fn.bufwinid(result_buf)
  if win == -1 then
    vim.cmd 'botright 14split'
    vim.api.nvim_win_set_buf(0, result_buf)
    vim.cmd 'wincmd p'
  else
    vim.api.nvim_win_set_height(win, math.min(math.max(#lines, 6), 20))
  end
end

local function split_lines(s)
  return vim.split((s or ''):gsub('\r\n', '\n'), '\n', { plain = true })
end

local function prepare()
  local file = vim.fn.expand '%:p'
  if file == '' then
    vim.notify('CP: save the file first', vim.log.levels.WARN)
    return
  end
  vim.cmd 'silent! update'
  local p, why = plan(file)
  if not p then
    vim.notify('CP: ' .. why, vim.log.levels.ERROR)
    return
  end
  if p.compile then
    local c = exec(p.compile)
    if c.code ~= 0 then
      local lines = { '--- compile error ---' }
      vim.list_extend(lines, split_lines((c.err ~= '' and c.err) or c.out))
      show(lines)
      return
    end
    if c.err ~= '' then
      p.warnings = c.err
    end
  end
  return p, file
end

local function cases(file)
  local base = vim.fn.fnamemodify(file, ':r')
  local list = {}
  local seen = {}
  for _, pat in ipairs { base .. '.in', base .. '.*.in' } do
    for _, f in ipairs(vim.fn.glob(pat, false, true)) do
      if not seen[f] then
        seen[f] = true
        list[#list + 1] = f
      end
    end
  end
  table.sort(list)
  return list
end

function M.run()
  local p, file = prepare()
  if not p then
    return
  end
  local inp = read(vim.fn.fnamemodify(file, ':r') .. '.in') or ''
  local r = exec(p.run, inp)
  local lines = { ('--- %s | exit %d | %d ms ---'):format(r.timeout and 'TLE' or (r.code == 0 and 'ran' or 'RE'), r.code, r.ms) }
  vim.list_extend(lines, split_lines(r.out))
  if r.err ~= '' then
    lines[#lines + 1] = '--- stderr ---'
    vim.list_extend(lines, split_lines(r.err))
  end
  show(lines)
end

function M.test()
  local p, file = prepare()
  if not p then
    return
  end
  local list = cases(file)
  if #list == 0 then
    vim.notify('CP: no <name>.in files next to the source (use :CPInput)', vim.log.levels.WARN)
    return
  end
  local lines, pass = {}, 0
  for _, inf in ipairs(list) do
    local expected = read((inf:gsub('%.in$', '.out')))
    local r = exec(p.run, read(inf) or '')
    local verdict
    if r.timeout then
      verdict = 'TLE'
    elseif r.code ~= 0 then
      verdict = 'RE'
    elseif expected == nil then
      verdict = 'RAN (no .out)'
    elseif same(r.out, expected) then
      verdict, pass = 'AC', pass + 1
    else
      verdict = 'WA'
    end
    lines[#lines + 1] = ('%-14s %-5s %d ms'):format(vim.fn.fnamemodify(inf, ':t'), verdict, r.ms)
    if verdict == 'WA' then
      lines[#lines + 1] = '  expected: ' .. table.concat(vim.list_slice(tokens(expected), 1, 12), ' ')
      lines[#lines + 1] = '  got:      ' .. table.concat(vim.list_slice(tokens(r.out), 1, 12), ' ')
    elseif verdict == 'RE' and r.err ~= '' then
      lines[#lines + 1] = '  ' .. split_lines(r.err)[1]
    end
  end
  table.insert(lines, 1, ('--- %d/%d passed ---'):format(pass, #list))
  show(lines)
end

function M.input()
  local base = vim.fn.expand '%:p:r'
  if base == '' then
    return
  end
  vim.cmd('vsplit ' .. vim.fn.fnameescape(base .. '.in'))
  vim.cmd('belowright split ' .. vim.fn.fnameescape(base .. '.out'))
  vim.cmd 'wincmd h'
end

function M.template()
  local ext = vim.fn.expand '%:e'
  local dir = vim.fn.stdpath 'config' .. '/cp'
  local path = dir .. '/template.' .. ext
  local body = read(path)
  if not body then
    vim.notify('CP: no template for .' .. ext .. ' (looked in ' .. dir .. ')', vim.log.levels.WARN)
    return
  end
  vim.api.nvim_buf_set_lines(0, 0, -1, false, split_lines((body:gsub('\n$', ''))))
  local row = vim.fn.search('^void solve() {\\|^def solve\\|^fn solve', 'nw')
  pcall(vim.api.nvim_win_set_cursor, 0, { math.max(row + 1, 1), 0 })
  vim.cmd 'startinsert!'
end

vim.api.nvim_create_user_command('CP', M.run, { desc = 'CP: compile and run on <name>.in' })
vim.api.nvim_create_user_command('CPTest', M.test, { desc = 'CP: judge every <name>[.N].in against its .out' })
vim.api.nvim_create_user_command('CPInput', M.input, { desc = 'CP: open <name>.in / <name>.out' })
vim.api.nvim_create_user_command('CPTemplate', M.template, { desc = 'CP: insert the template' })

for lhs, rhs in pairs { pr = M.run, pt = M.test, pi = M.input, pn = M.template } do
  vim.keymap.set('n', '<leader>p' .. lhs:sub(2), rhs, { desc = 'CP ' .. lhs })
end
vim.keymap.set('n', '<F5>', M.run, { desc = 'CP: compile and run' })
vim.keymap.set('n', '<F6>', M.test, { desc = 'CP: test all cases' })

local auto = { 'cp', 'contest', 'contests', 'codeforces', 'atcoder', 'cses', 'leetcode', 'kattis', 'codechef' }
vim.api.nvim_create_autocmd('BufNewFile', {
  group = vim.api.nvim_create_augroup('user-cp-template', { clear = true }),
  pattern = { '*.cpp', '*.py', '*.rs' },
  callback = function(a)
    local p = vim.fs.normalize(a.file):lower()
    for _, d in ipairs(auto) do
      if p:find('/' .. d .. '/', 1, true) then
        vim.schedule(M.template)
        return
      end
    end
  end,
})

return M
