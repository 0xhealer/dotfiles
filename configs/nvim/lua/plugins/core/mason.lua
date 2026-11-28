-- Mason: language server and tool installer (servers are configured in lsp/*.lua).

require('packinstall').add {
  'https://github.com/mason-org/mason.nvim',
  'https://github.com/WhoIsSethDaniel/mason-tool-installer.nvim',
}

-- Mason only downloads the language server binaries; the servers themselves are configured in lsp/*.lua
require('mason').setup()
local tools = {
  'rust-analyzer',
  'clangd',
  'gopls',
  'ruff',
  'basedpyright',
  'vtsls',
  'html-lsp',
  'css-lsp',
  'lua-language-server',
  'bash-language-server',
  'shellcheck',
  'shfmt',
  'json-lsp',
  'yaml-language-server',
  'taplo',
  'marksman',
  'dockerfile-language-server',
  'docker-compose-language-service',
  'emmet-language-server',
  'neocmakelsp',
  -- debug adapters (used by lua/plugins/ide/debug.lua)
  'codelldb',
  'debugpy',
  'delve',
  'js-debug-adapter',
}
for _, t in ipairs(vim.g.dots_mason_tools or {}) do
  table.insert(tools, t)
end
if vim.fn.executable 'pwsh' == 1 then
  table.insert(tools, 'powershell-editor-services')
end
require('mason-tool-installer').setup {
  ensure_installed = tools,
  auto_update = false,
  run_on_start = true,
}
