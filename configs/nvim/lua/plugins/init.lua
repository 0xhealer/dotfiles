-- Plugins, one file per plugin or feature. Each file lists the plugins it needs at the top (`packinstall.add`, built on
-- the built-in plugin manager, see `:help vim.pack`) and configures them below. To change a plugin, open its file;
-- to add one, copy a small file such as core/oil.lua. Update everything with `:lua vim.pack.update()`.
--
--   core/   always-on basics: theme loader, icons, explorer, completion, UI, git signs, finder, treesitter, Mason
--   ide/    the IDE layer (loaded later from init.lua): debugger, tests, diagnostics, navigation, formatting ...
--   util.lua  helpers shared by the files above (map, try, is_win)
--
-- Plugins that belong to a single config file are listed in that file instead: lualine in statusline.lua,
-- harpoon, undotree and fugitive in prime.lua. Order matters: the modules run top to bottom.
for _, name in ipairs {
  'colorscheme',
  'mini',
  'oil',
  'blink',
  'noice',
  'snacks',
  'gitsigns',
  'telescope',
  'treesitter',
  'mason',
} do
  require('plugins.core.' .. name)
end
