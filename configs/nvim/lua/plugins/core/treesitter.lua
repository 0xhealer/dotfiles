-- Treesitter: highlighting, indent, folds and parser installation (TS_PARSERS is read by bootstrap.lua).

require('packinstall').add {
  'https://github.com/nvim-treesitter/nvim-treesitter',
}

-- Treesitter: highlighting, indent and folds. Parsers are built with the C compiler on PATH
-- (clang or gcc) and need tree-sitter-cli.
if vim.fn.has 'win32' == 1 then
  for _, cc in ipairs { 'clang', 'gcc', 'cc' } do
    if vim.fn.executable(cc) == 1 then
      vim.env.CC = cc
      vim.env.CXX = cc == 'clang' and 'clang++' or (cc == 'gcc' and 'g++' or cc)
      break
    end
  end
end

-- A parser build that was killed or blocked (Windows Security) leaves a lock file, and every later build then fails with
-- "lock file ... appears stale". Remove old locks before installing; `:TSRepair` does the same and reinstalls.
local function clear_ts_locks(min_age)
  min_age = min_age or 60
  local dirs = { (vim.env.LOCALAPPDATA or '') .. '/tree-sitter/lock', vim.fn.expand '~/.cache/tree-sitter/lock', vim.fn.expand '~/.local/share/tree-sitter/lock' }
  local removed = 0
  for _, dir in ipairs(dirs) do
    local ok, iter = pcall(vim.fs.dir, dir)
    for name, kind in (ok and iter or function() end) do
      local path = dir .. '/' .. name
      local st = vim.uv.fs_stat(path)
      -- only locks older than a minute at startup, so a build running in another nvim is left alone
      if kind == 'file' and name:match '%.lock$' and st and (os.time() - st.mtime.sec) >= min_age then
        if vim.uv.fs_unlink(path) then
          removed = removed + 1
        end
      end
    end
  end
  return removed
end
clear_ts_locks()
vim.api.nvim_create_user_command('TSRepair', function()
  local n = clear_ts_locks(0) -- run :TSRepair only when no other nvim is building
  vim.notify(('tree-sitter: removed %d stale lock(s), reinstalling parsers'):format(n))
  require('nvim-treesitter').install(TS_PARSERS, { force = true })
end, { desc = 'Remove stale tree-sitter locks and reinstall parsers' })

TS_PARSERS = {
  'bash',
  'c',
  'cpp',
  'cmake',
  'css',
  'diff',
  'dockerfile',
  'gitcommit',
  'gitignore',
  'go',
  'gomod',
  'html',
  'javascript',
  'json',
  'lua',
  'luadoc',
  'markdown',
  'markdown_inline',
  'make',
  'powershell',
  'python',
  'regex',
  'rust',
  'scss',
  'toml',
  'tsx',
  'typescript',
  'vim',
  'vimdoc',
  'yaml',
}
-- Install missing parsers after startup: the installer prints progress and build errors, and a message printed while
-- the config loads ends in a "Press any key to continue" prompt. After VimEnter they go through noice instead.
vim.api.nvim_create_autocmd('VimEnter', {
  group = vim.api.nvim_create_augroup('user-treesitter-install', { clear = true }),
  once = true,
  callback = vim.schedule_wrap(function()
    require('nvim-treesitter').install(TS_PARSERS)
  end),
})

vim.api.nvim_create_autocmd('FileType', {
  group = vim.api.nvim_create_augroup('user-treesitter-start', { clear = true }),
  callback = function(ev)
    local lang = vim.treesitter.language.get_lang(ev.match)
    if lang and vim.treesitter.language.add(lang) then
      vim.treesitter.start(ev.buf, lang)
      vim.bo[ev.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
    end
  end,
})

vim.api.nvim_create_autocmd('PackChanged', {
  callback = function(ev)
    local name, kind = ev.data.spec.name, ev.data.kind
    if name == 'nvim-treesitter' and (kind == 'install' or kind == 'update') then
      vim.cmd 'TSUpdate'
    end
  end,
})
