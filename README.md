<p align="center">
  <a href="LICENSE"><img alt="License: MIT" src="https://img.shields.io/github/license/0xhealer/dotfiles?style=flat-square&color=7E9CD8&labelColor=1F1F28"></a>
  <img alt="Neovim 0.13+" src="https://img.shields.io/badge/neovim-0.13%2B-98BB6C?style=flat-square&labelColor=1F1F28">
  <img alt="Theme: Kanagawa Wave" src="https://img.shields.io/badge/theme-Kanagawa%20Wave-957FB8?style=flat-square&labelColor=1F1F28">
</p>

# dotfiles

NixOS with niri and Noctalia: fish, starship, tmux, ghostty and Neovim, Kanagawa Wave and Maple Mono throughout. Also installs Helium, Claude Desktop, Spotify with Spicetify, Inkdrop (Flathub) and Docker.

> Built around my own machine. Read `nix/configuration.nix` before you rebuild. No warranty, see [LICENSE](LICENSE).

## Install

On an installed NixOS, as your normal user (the one you created in the installer):

```bash
nix-shell -p git --run 'git clone https://github.com/0xhealer/dotfiles ~/.dotfiles'
~/.dotfiles/nix/install.sh
```

It asks for the username and hostname (Enter keeps the current ones), a password if that user does not exist yet, and the sudo password. Then it runs on its own:

1. writes the username and hostname into `nix/host.nix`, which the flake and `nix/configuration.nix` read, and copies `hardware-configuration.nix` and `system.stateVersion` from `/etc/nixos`;
2. `nixos-rebuild switch --flake .#<host>`, then sets the new user's password if there is one;
3. copies `configs/` into that user's home. Anything it replaces is moved to `~/.dotfiles-backup/<time>`.

`USER_NAME=alice HOST_NAME=laptop nix/install.sh` skips the two questions.

Reboot and log in to niri. Inkdrop installs from Flathub on the first boot with a network. Later changes: edit `nix/configuration.nix`, then `sudo nixos-rebuild switch --flake ~/.dotfiles#<host>`.

Not in nixpkgs: Helium, Claude Desktop and Spicetify come from community flakes ([helium-nix](https://github.com/AlvaroParker/helium-nix), [claude-desktop-debian](https://github.com/aaddrick/claude-desktop-debian), [spicetify-nix](https://github.com/Gerg-L/spicetify-nix)); Docker Engine replaces Docker Desktop.

## Neovim

`configs/nvim` is about 400 lines on Neovim 0.13's built-in plugin manager (`vim.pack`), LSP, completion, commenting, multicursor and directory browser, plus six plugins: kanagawa, telescope (with plenary), gitsigns, nvim-dap and nvim-dap-view. Plugins install on the first start and are pinned in `nvim-pack-lock.json` (update with `:lua vim.pack.update()`).

Language servers start when installed: clangd (C), lua-language-server, typescript-language-server and basedpyright. The flake installs them. Formatting runs on save through the language server (clangd uses your `.clang-format`).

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

Debugging C: build with `-g -O0`, press `F5` and give the program path. It uses gdb 14+ (`gdb -i dap`) (`lldb-dap` is installed too).

## Layout

```
flake.nix                 inputs and the system
nix/configuration.nix     packages, services, desktop
nix/host.nix              username and hostname (written by install.sh)
nix/install.sh            unattended install
configs/                  fish  fuzzel  ghostty  git  niri  noctalia  nvim  starship  tmux
```

Machine-only settings stay out of git: `~/.config/fish/local.fish` and `~/.gitconfig.local` (your git name and email go there).

## Credits

- [Kanagawa](https://github.com/rebelot/kanagawa.nvim) by rebelot
- [Maple Mono](https://github.com/subframe7536/maple-font) by subframe7536 (SIL OFL) and Symbols Nerd Font from [Nerd Fonts](https://www.nerdfonts.com/)
- The minimal Neovim layout follows [vanderoost/dotfiles](https://github.com/vanderoost/dotfiles)
