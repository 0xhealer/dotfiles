local bundle_path = vim.fn.stdpath 'data' .. '/mason/packages/powershell-editor-services'
local log_path = vim.fn.stdpath 'cache'

local command = ([[
& '%s/PowerShellEditorServices/Start-EditorServices.ps1'
    -BundledModulesPath '%s'
    -LogPath '%s/powershell_es.log'
    -SessionDetailsPath '%s/powershell_es.session.json'
    -FeatureFlags @()
    -AdditionalModules @()
    -HostName nvim
    -HostProfileId 0
    -HostVersion 1.0.0
    -Stdio
    -LogLevel Normal
]]):gsub('\n', ' '):format(bundle_path, bundle_path, log_path, log_path)

---@type vim.lsp.Config
return {
  cmd = { 'pwsh', '-NoLogo', '-NoProfile', '-Command', command },
  filetypes = { 'ps1' },
  root_markers = { 'PSScriptAnalyzerSettings.psd1', '.git' },
  -- a profile that writes to stdout corrupts the LSP handshake
  init_options = { enableProfileLoading = false },
}
