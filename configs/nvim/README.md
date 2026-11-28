# nvim: the IDE config

The only Neovim config (the old minimal profile and `fvim` are gone): a lean base plus what makes Neovim feel like VSCode. Run it with plain `nvim`. The installer links it to `~/.config/nvim` (Windows `%LOCALAPPDATA%\nvim`) and bootstraps it.

Added in `lua/ide.lua`:
- debugger: nvim-dap, dap-ui, virtual text; codelldb (C, C++, Rust), debugpy (Python), delve (Go), js-debug (JS/TS); adapters come from Mason
- tests: neotest with python, go and rust adapters (Rust needs `cargo-nextest`)
- trouble (problems panel), tiny-inline-diagnostic, fidget (LSP progress), which-key
- from dmmulroy/.dotfiles: outline, ufo folds, diffview, treesitter context and textobjects, render-markdown, lazydev. Unmaintained ones were swapped: spectre for grug-far, cloak for a small autocmd (`:EnvToggle` shows .env values), el.nvim (dead since 2021) was dropped, the statusline stays lualine

Leader map (`Space`; which-key lists the rest):
`d` debug · `t` test · `x` diagnostics · `g` git · `h` hunks · `r` replace · `c` code · `f` find · `b` buffers · `q` quit · `e` explorer · `T` terminal · `w` save.
To make room, delete/change without yanking moved to `<leader>D` / `<leader>C`, substitute-word to `<leader>rs`, chmod +x to `<leader>X`.
