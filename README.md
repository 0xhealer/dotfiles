<p align="center">
  <a href="LICENSE"><img alt="License: MIT" src="https://img.shields.io/github/license/0xhealer/dotfiles?style=flat-square&color=7E9CD8&labelColor=1F1F28"></a>
  <img alt="Neovim 0.13+" src="https://img.shields.io/badge/neovim-0.13%2B-98BB6C?style=flat-square&labelColor=1F1F28">
  <img alt="Theme: Kanagawa Wave" src="https://img.shields.io/badge/theme-Kanagawa%20Wave-957FB8?style=flat-square&labelColor=1F1F28">
</p>

# dotfiles

Minimal configs for CachyOS/Arch, Fedora, Kali and Windows: fish or PowerShell, starship, tmux, ghostty or Windows Terminal, Neovim, and the niri desktop with Noctalia. Kanagawa Wave and Maple Mono throughout.

> Built around my own machines. Read a step before you run it and start with a dry run. The installer installs packages, writes into `$HOME` (anything it replaces is moved to `~/.dotfiles-backup`) and uses sudo for packages and the login shell. No warranty, see [LICENSE](LICENSE).

## Install

Linux (as your normal user):

```bash
curl -fsSL https://raw.githubusercontent.com/0xhealer/dotfiles/main/bootstrap.sh | bash
# or, from a clone:
./dots --dry-run          # see what it would do
./dots                    # everything
./dots shell neovim       # only these steps
./dots --preset cli       # no desktop
```

Windows (PowerShell, not as administrator):

```powershell
irm https://raw.githubusercontent.com/0xhealer/dotfiles/main/bootstrap.ps1 | iex
# or, from a clone:
.\dots.cmd -DryRun
.\dots.cmd shell neovim
.\dots.cmd -Preset editor
```

## What runs

| Linux step (`functions/`) | Windows module (`modules/`) | Does |
|---|---|---|
| `packages` | `packages` | system packages from `packages/<distro>.txt` or `packages/windows.txt` (winget) |
| `fonts` | `fonts` | Maple Mono NF and Symbols Nerd Font from `assets/fonts` |
| `shell` | `shell` | fish (login shell) or the PowerShell 7 profile, starship, tmux, git |
| `terminal` | `terminal` | ghostty or Windows Terminal |
| `neovim` | `neovim` | Neovim 0.13+ (release build if the distro's is older), language servers, config, plugins |
| `desktop` | | niri, Noctalia and fuzzel on CachyOS and Fedora (skipped on Kali) |

Presets (`presets.conf`): `full` (everything), `cli` (Linux without the desktop) and `editor` (configs only, no packages).

## Neovim

`configs/nvim` is about 400 lines on Neovim 0.13's built-in plugin manager (`vim.pack`), LSP, completion, commenting, multicursor and directory browser, plus six plugins: kanagawa, telescope (with plenary), gitsigns, nvim-dap and nvim-dap-view. Plugins install on the first start and are pinned in `nvim-pack-lock.json` (update with `:lua vim.pack.update()`).

Language servers start when installed: clangd (C), lua-language-server, typescript-language-server and basedpyright. The installer adds them. Formatting runs on save through the language server (clangd uses your `.clang-format`).

| Keys | Action |
|---|---|
| `Ctrl+P`, `Space ff` | find files |
| `Space fg` / `fw` / `fb` / `fd` / `fs` | search in files / word / buffers / problems / symbols |
| `Ctrl+B` | sidebar with the built-in directory listing (Enter opens, `-` goes up; read-only) |
| `Ctrl+S`, `Ctrl+/` | save, toggle comment |
| `F12` or `gd`, `Shift+F12`, `F2` | definition, references, rename |
| `K`, `Space ca`, `Space cf` | hover, code action, format |
| `Tab` / `Enter` | accept a suggestion (`Ctrl+Space` shows them) |
| `Space t` or ``Ctrl+` `` | toggle a terminal at the bottom |
| `F5`, `Shift+F5`, `F9`, `F10`, `F11`, `Shift+F11` | debug: start/continue, stop, breakpoint, step over, into, out |
| `Q`, `zq{motion}` (0.13) | add a cursor, a cursor at every match; `Ctrl+L` clears them |
| `]h` / `[h`, `Space gp` / `gs` / `gr` / `gb` | git hunks: next/previous, preview, stage, reset, blame |
| `Shift+H` / `Shift+L`, `ss` / `sv`, `sh` `sj` `sk` `sl` | buffers, splits, move between windows |

Debugging C: build with `-g -O0`, press `F5` and give the program path. It uses gdb 14+ (`gdb -i dap`) on Linux and `lldb-dap` from LLVM on Windows.

## Layout

```
dots, dots.cmd, dots.ps1     the installers (Linux, Windows)
bootstrap.sh, bootstrap.ps1  one-line installs
presets.conf                 presets for both
functions/                   Linux steps        modules/   Windows modules
helper/                      shared functions   packages/  package lists
configs/                     fish  fuzzel  ghostty  git  niri  noctalia  nvim  powershell  starship  tmux  windows-terminal
assets/fonts/                Maple Mono NF, Symbols Nerd Font
```

Machine-only settings stay out of git: `~/.config/fish/local.fish`, `local.ps1` next to the PowerShell profile, and `~/.gitconfig.local`.

## Credits

- [Kanagawa](https://github.com/rebelot/kanagawa.nvim) by rebelot
- [Maple Mono](https://github.com/subframe7536/maple-font) by subframe7536 (SIL OFL) and Symbols Nerd Font from [Nerd Fonts](https://www.nerdfonts.com/)
- The minimal Neovim layout follows [vanderoost/dotfiles](https://github.com/vanderoost/dotfiles)
