-- Completion (blink.cmp) with friendly-snippets.

require('packinstall').add {
  { src = 'https://github.com/saghen/blink.cmp', version = vim.version.range '^1' },
  'https://github.com/rafamadriz/friendly-snippets',
}

-- Completion. `enter` accepts, <C-n>/<C-p> move, <C-Space> opens. See `:help blink-cmp`
require('blink.cmp').setup {
  keymap = {
    preset = 'enter',
    ['<Tab>'] = { 'snippet_forward', 'select_and_accept', 'fallback' },
    ['<S-Tab>'] = { 'snippet_backward', 'fallback' },
  },
  appearance = { nerd_font_variant = 'mono' },
  completion = {
    ghost_text = { enabled = true }, -- preview of the selected item inline
    documentation = { auto_show = true, auto_show_delay_ms = 200 },
    menu = {
      border = 'rounded',
      draw = {
        columns = { { 'kind_icon' }, { 'label', 'label_description', gap = 1 }, { 'kind' } },
        components = {
          -- icons from mini.icons (Nerd Font), coloured per kind
          kind_icon = {
            text = function(ctx)
              return (MiniIcons.get('lsp', ctx.kind)) .. ' '
            end,
            highlight = function(ctx)
              local _, hl = MiniIcons.get('lsp', ctx.kind)
              return hl
            end,
          },
        },
      },
    },
  },
  signature = { enabled = true },
  -- the command line (:, /, ?) completes too
  -- nothing is preselected on the command line, so `:w<CR>` runs `w` instead of accepting `wall`.
  -- <Tab> / <C-n> pick an item, then <CR> accepts it.
  cmdline = {
    keymap = { preset = 'inherit' },
    completion = {
      menu = { auto_show = true },
      list = { selection = { preselect = false, auto_insert = false } },
      ghost_text = { enabled = false },
    },
  },
}
vim.lsp.config('*', { capabilities = require('blink.cmp').get_lsp_capabilities() })
