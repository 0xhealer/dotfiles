-- IDE layer: debugger, tests, problems panel, symbols outline, folds, diff view, project search/replace, which-key.
-- Everything hangs off <Space>; which-key shows the groups.
--   d debug   t test   x diagnostics   g git   h hunks   r replace   c code   f find   b buffers   q quit
-- Some picks come from dmmulroy/.dotfiles (outline, ufo, diffview, tiny-inline-diagnostic, fidget, treesitter context and
-- textobjects, render-markdown, lazydev). Replaced for being unmaintained: spectre -> grug-far (ripgrep based, no sed needed
-- on Windows), cloak -> the small autocmd in editing.lua.
-- One file per feature; the order below is the load order.
for _, name in ipairs {
  'whichkey',
  'debug',
  'tests',
  'diagnostics',
  'navigation',
  'git-search',
  'find-extras',
  'editing',
  'format',
} do
  require('plugins.ide.' .. name)
end
