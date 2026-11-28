-- Snacks: notifications, indent guides, word references, lazygit float.

require('packinstall').add {
  'https://github.com/folke/snacks.nvim',
}

-- Notifications, indent guides, word references and lazygit in a float. See `:help snacks`
require('snacks').setup {
  notifier = { enabled = true },
  indent = { enabled = true, animate = { enabled = false } },
  words = { enabled = true },
  lazygit = { enabled = true },
  bigfile = { enabled = true },
  -- start screen
  dashboard = {
    enabled = true,
    preset = {
      header = table.concat({
        '███████╗██╗   ██╗██╗███╗   ███╗',
        '██╔════╝██║   ██║██║████╗ ████║',
        '█████╗  ██║   ██║██║██╔████╔██║',
        '██╔══╝  ╚██╗ ██╔╝██║██║╚██╔╝██║',
        '██║      ╚████╔╝ ██║██║ ╚═╝ ██║',
        '╚═╝       ╚═══╝  ╚═╝╚═╝     ╚═╝',
      }, '\n'),
      keys = {
        { icon = ' ', key = 'f', desc = 'Find file', action = ':Telescope find_files' },
        { icon = ' ', key = 'g', desc = 'Grep text', action = ':Telescope live_grep' },
        { icon = ' ', key = 'r', desc = 'Recent files', action = ':Telescope oldfiles' },
        { icon = ' ', key = 'e', desc = 'Explorer', action = ':Oil' },
        { icon = ' ', key = 'c', desc = 'Config', action = ':e ' .. vim.fn.stdpath 'config' .. '/init.lua' },
        { icon = ' ', key = 'p', desc = 'Plugins (vim.pack)', action = ':lua vim.pack.update(nil, { offline = true })' },
        { icon = ' ', key = 'm', desc = 'Mason', action = ':Mason' },
        { icon = '󰗼 ', key = 'q', desc = 'Quit', action = ':qa' },
      },
    },
    sections = {
      { section = 'header' },
      { section = 'keys', gap = 1, padding = 1 },
    },
  },
}
vim.keymap.set('n', '<leader>gg', function()
  Snacks.lazygit()
end, { desc = 'Lazygit' })
vim.keymap.set('n', '<leader>n', function()
  Snacks.notifier.show_history()
end, { desc = 'Notification history' })
vim.keymap.set('n', ']]', function()
  Snacks.words.jump(1)
end, { desc = 'Next reference' })
vim.keymap.set('n', '[[', function()
  Snacks.words.jump(-1)
end, { desc = 'Previous reference' })
