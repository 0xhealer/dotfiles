---@type vim.lsp.Config
return {
  cmd = {
    'clangd',
    '--background-index',
    '--clang-tidy',
    '--completion-style=detailed',
    '--header-insertion=iwyu',
    '--all-scopes-completion',
    '--cross-file-rename',
    '--offset-encoding=utf-16',
    '--enable-config',
    -- let clangd ask gcc/clang for their system include paths (needed for single files on Windows)
    '--query-driver=**/gcc.exe,**/g++.exe,**/gcc,**/g++,**/clang.exe,**/clang++.exe,**/clang,**/clang++',
  },
  filetypes = { 'c', 'cpp', 'objc', 'objcpp' },
  root_markers = { '.clangd', 'compile_commands.json', 'CMakeLists.txt', 'Makefile', '.git' },
}
