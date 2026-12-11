-- Language servers live in ../lsp/<name>.lua. A server starts only when its program is installed
-- (the installer adds clangd, lua-language-server, typescript-language-server and basedpyright).
local servers = { 'clangd', 'lua_ls', 'ts_ls', 'basedpyright' }
for _, name in ipairs(servers) do
  local cmd = (vim.lsp.config[name] or {}).cmd
  if type(cmd) == 'table' and vim.fn.executable(cmd[1]) == 1 then
    vim.lsp.enable(name)
  end
end

local map = vim.keymap.set
-- Neovim already maps K (hover), grn (rename), gra (code action), grr (references), gri (implementation),
-- gO (symbols) and [d / ]d (diagnostics). Ctrl+S saves here, so signature help moves to Ctrl+K. The VS Code keys:
map('n', 'gd', vim.lsp.buf.definition, { desc = 'Go to definition' })
map('i', '<C-k>', vim.lsp.buf.signature_help, { desc = 'Signature help' })
map('n', '<F12>', vim.lsp.buf.definition, { desc = 'Go to definition' })
map('n', '<S-F12>', vim.lsp.buf.references, { desc = 'References' })
map('n', '<F2>', vim.lsp.buf.rename, { desc = 'Rename symbol' })
map({ 'n', 'x' }, '<leader>ca', vim.lsp.buf.code_action, { desc = 'Code action' })
map('n', '<leader>cf', function()
  vim.lsp.buf.format { async = true }
end, { desc = 'Format file' })
map('n', '<leader>cF', function()
  vim.g.format_on_save = not vim.g.format_on_save
  vim.notify('format on save ' .. (vim.g.format_on_save and 'on' or 'off'))
end, { desc = 'Toggle format on save' })
map('n', '<leader>e', vim.diagnostic.open_float, { desc = 'Show diagnostic' })

vim.g.format_on_save = true
local group = vim.api.nvim_create_augroup('dots.lsp', {})

vim.api.nvim_create_autocmd('LspAttach', {
  group = group,
  callback = function(ev)
    local client = assert(vim.lsp.get_client_by_id(ev.data.client_id))

    -- completion as you type: every letter is a trigger character, not only '.' and '->'
    if client:supports_method 'textDocument/completion' then
      local provider = client.server_capabilities.completionProvider or {}
      local chars = provider.triggerCharacters or {}
      for c in ('abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ_'):gmatch '.' do
        if not vim.list_contains(chars, c) then
          table.insert(chars, c)
        end
      end
      provider.triggerCharacters = chars
      vim.lsp.completion.enable(true, client.id, ev.buf, { autotrigger = true })
    end

    -- types and parameter names inline, like VS Code's inlay hints
    if client:supports_method 'textDocument/inlayHint' then
      vim.lsp.inlay_hint.enable(true, { bufnr = ev.buf })
    end
  end,
})

-- format on save with the language server (clangd uses your .clang-format)
vim.api.nvim_create_autocmd('BufWritePre', {
  group = group,
  callback = function(ev)
    if vim.g.format_on_save and #vim.lsp.get_clients { bufnr = ev.buf, method = 'textDocument/formatting' } > 0 then
      vim.lsp.buf.format { bufnr = ev.buf, timeout_ms = 1000 }
    end
  end,
})

-- Tab and Enter accept a suggestion like in VS Code; Tab also jumps through snippet fields
map('i', '<Tab>', function()
  if vim.fn.pumvisible() == 1 then
    return '<C-y>'
  elseif vim.snippet.active { direction = 1 } then
    return '<cmd>lua vim.snippet.jump(1)<CR>'
  end
  return '<Tab>'
end, { expr = true, desc = 'Accept suggestion or next snippet field' })
map('i', '<S-Tab>', function()
  if vim.snippet.active { direction = -1 } then
    return '<cmd>lua vim.snippet.jump(-1)<CR>'
  end
  return '<S-Tab>'
end, { expr = true, desc = 'Previous snippet field' })
map('i', '<CR>', function()
  return vim.fn.pumvisible() == 1 and '<C-y>' or '<CR>'
end, { expr = true, desc = 'Accept suggestion or new line' })
map('i', '<C-Space>', vim.lsp.completion.get, { desc = 'Show suggestions' })

vim.diagnostic.config {
  severity_sort = true,
  virtual_text = { spacing = 2, source = 'if_many' },
  float = { source = 'if_many' },
  signs = { text = { '●', '●', '●', '●' } },
}
