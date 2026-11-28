-- mini.icons (also stands in for nvim-web-devicons) and mini.pairs (auto-closing pairs).

require('packinstall').add {
  'https://github.com/echasnovski/mini.icons',
  'https://github.com/echasnovski/mini.pairs',
}

-- Icons (also stands in for nvim-web-devicons), auto-closing pairs
require('mini.icons').setup()
MiniIcons.mock_nvim_web_devicons()
require('mini.pairs').setup()
