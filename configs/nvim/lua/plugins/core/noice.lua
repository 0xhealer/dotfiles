-- Noice: floating command line and messages.

require('packinstall').add {
  'https://github.com/MunifTanjim/nui.nvim',
  'https://github.com/folke/noice.nvim',
}

-- Floating command line (:, /, ?) and messages. cmdheight is 0, so without this the cmdline is easy to miss
require('noice').setup {
  cmdline = { enabled = true, view = 'cmdline_popup' },
  messages = { enabled = true },
  popupmenu = { enabled = false }, -- blink.cmp and the built-in menu handle completion
  lsp = {
    progress = { enabled = false }, -- fidget shows LSP progress
    hover = { enabled = true },
    signature = { enabled = true },
    override = {
      ['vim.lsp.util.convert_input_to_markdown_lines'] = true,
      ['vim.lsp.util.stylize_markdown'] = true,
    },
  },
  presets = { command_palette = true, long_message_to_split = true, lsp_doc_border = true },
}
