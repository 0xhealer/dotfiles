-- Your C helpers (lua/tools/*.lua, restored from the old config):
--   include_formatter  sorts and groups #include blocks of .c/.h files on save (opt out with the noincludeformat marker)
--   include_rename     rewrites #include paths when a .c/.h file is renamed or moved in oil (or by the LSP)
--   skeleton_c         :SkelC fills an empty file with a header guard / main / matching #include
local group = vim.api.nvim_create_augroup('user-c-tools', { clear = true })

vim.api.nvim_create_autocmd('BufWritePre', {
  group = group,
  pattern = { '*.c', '*.h' },
  callback = function(args)
    local ok, err = pcall(require('tools.include_formatter').format, args.buf)
    if not ok then
      vim.notify('include_formatter: ' .. tostring(err), vim.log.levels.WARN)
    end
  end,
})

vim.api.nvim_create_user_command('SkelC', function()
  require('tools.skeleton_c').insert()
end, { desc = 'Insert a C header/source skeleton for the current file' })

-- oil renames/moves -> include_rename (it was written for nvim-tree's NodeRenamed event)
vim.api.nvim_create_autocmd('User', {
  group = group,
  pattern = 'OilActionsPost',
  callback = function(ev)
    local ok, oil_util = pcall(require, 'oil.util')
    if not ok then
      return
    end
    local function to_path(url)
      local _, path = oil_util.parse_url(url)
      local fs_ok, fs = pcall(require, 'oil.fs')
      return fs_ok and fs.posix_to_os_path(path) or path
    end
    for _, action in ipairs(ev.data and ev.data.actions or {}) do
      if action.type == 'move' then
        pcall(require('tools.include_rename').on_node_renamed, {
          old_name = to_path(action.src_url),
          new_name = to_path(action.dest_url),
        })
      end
    end
  end,
})
