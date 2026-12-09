# Emacs

**Doom Emacs** ([doomemacs/doomemacs](https://github.com/doomemacs/doomemacs)) is the only Emacs setup, on Linux and Windows. It is set up to feel like `configs/nvim`: Vim keys, `SPC` leader, same options and moves, LSP (eglot), magit, treemacs, format on save, Ayu Mirage (or Kanagawa Wave after `theme kanagawa`), Maple Mono NF, transparent background.

## Install and run

- Linux: `dots emacs` (or `dots --packages=emacs`). Windows: `./install.ps1 -Modules emacs`.
- It clones Doom (Linux `~/.config/emacs`, Windows `%APPDATA%\.emacs.d`), copies the config (Linux `~/.config/doom`, Windows `%USERPROFILE%\.config\doom`, `DOOMDIR` is set) and runs `doom install`. The first run downloads about 100 packages and takes many minutes; it needs internet and Emacs 29 or newer.
- Start it with `emacs` (or `doom emacs`). On Windows the PowerShell profile sends `doom emacs` to `emacs`, because Doom's own launcher breaks on an Emacs path with a space (`C:\Program Files\Emacs`). `doom run` is not a start command: it is for project build tasks and fails with "a subcommand is required".
- Edit `configs/doom/*.el` in the repo and run the step again: it copies and runs `doom sync` only when something changed. `doom doctor` shows what is missing.
- An older Emacs config in the Doom folder (such as the plain `init.el` this repo used to install) is moved to `~/.dotfiles-backup`.
- Doom keeps its modules in a git submodule (`sources/doom+`); the step fetches it when it is missing, otherwise Emacs starts with `void-variable doom-modules`.
- Windows has no vterm and no tmux module (they need a POSIX terminal; `SPC T` opens eshell there); everything else is the same file.

## Same as Neovim

| Neovim | Doom |
| --- | --- |
| `Space` leader, which-key | `SPC`, which-key (wait after `SPC`) |
| `<C-s>` save, `<C-a>` select all | same, in normal, visual and insert |
| `<S-h>` / `<S-l>` previous / next buffer | `H` / `L` |
| `ss` `sv` `sh` `sj` `sk` `sl` | split below / right, move left / down / up / right (evil-snipe is off) |
| `te` new tab | `te` new workspace |
| visual `J` / `K` move lines | same (move-text) |
| `J` joins and keeps the cursor, `x` does not yank | same |
| centred `<C-d>` `<C-u>` `n` `N` | same |
| `<C-e>` / `<leader>a` harpoon | `C-e` bookmark list / `SPC a` bookmark this file |
| `<leader>e` explorer, `<leader>T` terminal | `SPC e` treemacs, `SPC T` vterm |
| `<leader>u` undo tree | `SPC u` vundo |
| `<leader>W` save all, `<leader>X` chmod +x | same |
| `<leader>xx` `xn` `xp` diagnostics | `SPC x x`, `SPC x n`, `SPC x p` |
| `<leader>rs` substitute word | same |
| `<leader>zz` zen, `<leader>zt` transparency | same (`SPC t T` also toggles transparency) |
| `F5` / `F6` / `F7` competitive programming | same (`cp.el`) |
| 2-space indent, scrolloff 10, no swap, trailing whitespace stripped on save | same |

Doom keeps its own groups where Neovim differs: `SPC f` file, `SPC b` buffer, `SPC g` git (`SPC g g` magit), `SPC c` code, `SPC w` window, `SPC p` project, `SPC s` search, `SPC o` open, `SPC h` help (`SPC h t` tutorial, `SPC h k KEY`). Not copied: the harpoon slot keys (`<leader>1..9`), `<leader>p` paste (clashes with the project group), the Neovim debugger and test runner.

## Files

- `configs/doom/init.el`: which Doom modules are on (`doom sync` after changes).
- `configs/doom/config.el`: theme, font, options, keys, transparency.
- `configs/doom/packages.el`: extra packages (move-text) and disabled ones (evil-snipe).
- `configs/doom/themes/ayu-mirage-theme.el` and `kanagawa-theme.el`: the two themes. `config.el` picks the one `theme` chose (`~/.config/theme/mode`) at startup; restart Emacs after `theme ...`. The colours are fixed; unlike Neovim they do not follow the wallpaper.
- `configs/doom/cp.el` and `cp/`: competitive programming commands and templates.
