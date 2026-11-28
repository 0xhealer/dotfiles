---@type vim.lsp.Config
return {
  cmd = { 'neocmakelsp', 'stdio' }, -- Rust binary from Mason; cmake-language-server needs a Python older than 3.14
  filetypes = { 'cmake' },
  root_markers = { 'CMakePresets.json', 'CTestConfig.cmake', 'CMakeLists.txt', '.git' },
}
