<h1 align="center">dotfiles</h1>

<p align="center">
  <a href="LICENSE"><img alt="License: MIT" src="https://img.shields.io/github/license/0xhealer/dotfiles?style=flat-square&color=FFCC66&labelColor=1F2430"></a>
  <img alt="Linux and Windows" src="https://img.shields.io/badge/platform-Linux%20%7C%20Windows-73D0FF?style=flat-square&labelColor=1F2430">
  <img alt="Theme: Ayu Mirage" src="https://img.shields.io/badge/theme-Ayu%20Mirage-DFBFFF?style=flat-square&labelColor=1F2430">
  <img alt="Font: Maple Mono" src="https://img.shields.io/badge/font-Maple%20Mono-FFCC66?style=flat-square&labelColor=1F2430">
  <a href="https://github.com/0xhealer/dotfiles/commits/main"><img alt="Last commit" src="https://img.shields.io/github/last-commit/0xhealer/dotfiles?style=flat-square&color=73D0FF&labelColor=1F2430"></a>
  <a href="https://github.com/0xhealer/dotfiles/stargazers"><img alt="Stars" src="https://img.shields.io/github/stars/0xhealer/dotfiles?style=flat-square&color=FFCC66&labelColor=1F2430"></a>
</p>

> **Disclaimer.** This repo is built around my own machines and habits (CachyOS, Fedora, Ubuntu, Kali and Windows; Ayu Mirage and Maple Mono; niri, Umbriel and i3). It is published so you can read it and borrow ideas, **not to be copied blindly**. Read what a step does before you run it, start with `dots --dry-run`, and expect to change things. It installs packages, writes into `$HOME` (replaced files are backed up to `~/.dotfiles-backup`) and, for some steps, changes system settings with sudo. No warranty, see [LICENSE](LICENSE).

Dotfiles and a modular installer for Linux and Windows.

## Install

Linux (CachyOS/Arch, Fedora, Ubuntu/Debian, Kali). Needs only `curl`; installs `git` if missing, fetches the repo to `~/.dotfiles` and runs the full install for your distro:

```bash
curl -fsSL https://raw.githubusercontent.com/0xhealer/dotfiles/main/bootstrap.sh | bash
# a dry run, a preset, or single packages:
curl -fsSL https://raw.githubusercontent.com/0xhealer/dotfiles/main/bootstrap.sh | bash -s -- --dry-run --preset=general
curl -fsSL https://raw.githubusercontent.com/0xhealer/dotfiles/main/bootstrap.sh | bash -s -- --packages=zsh,nvim
```

Windows (PowerShell, as your normal user):

```powershell
irm https://raw.githubusercontent.com/0xhealer/dotfiles/main/bootstrap.ps1 | iex
$env:DOTS_ARGS = '--preset=general'; irm https://raw.githubusercontent.com/0xhealer/dotfiles/main/bootstrap.ps1 | iex
```

Prefer to read first? `bootstrap.sh` and `bootstrap.ps1` are short. Or clone or unzip the repo and run `./dots` (Linux) or `dots.cmd` (Windows).

| Target | Desktop | Terminal | Shell | Browser | Editors |
| --- | --- | --- | --- | --- | --- |
| Ubuntu, Kali | i3, polybar, rofi, picom, dunst | kitty | zsh, fish, starship | Brave | VS Code, Neovim |
| CachyOS, Fedora | i3, plus niri and Umbriel with Noctalia | kitty | zsh, fish, starship | Brave | VS Code Insiders, Neovim |
| Windows | none | Windows Terminal | PowerShell 7, starship | Brave | VS Code, Neovim |

Kali also gets the pentest toolkit. Spotify is installed on every Linux distro.

## Usage

```bash
dots                               # full install for this machine (distro detected)
dots --list-presets                # general | pentest | minimal | wayland | all
dots --preset=general
dots --list-packages               # every package that can be installed on its own
dots --packages=zsh,nvim
dots --wm=umbriel,niri             # desktops: i3, niri, umbriel
dots --list                        # install steps
dots shell starship                # run whole steps
dots --skip grub
dots --dry-run
dots status                        # every tool: ok / differs / missing
dots uninstall yazi                # remove one tool's files (a backup is kept)
keybindings [app]                  # keybindings read from the live configs
```

`./dots init` copies the repo to `~/.dotfiles` and puts `dots` in `~/.local/bin`. Presets and packages are defined in `presets.conf` and `helper/packages.sh`. A package installs only itself; some share a step (zsh, fish and tmux belong to `shell`).

Configs are copied into `$HOME`, so re-run the step after editing the repo. Logs go to `~/.local/state/dotfiles`. Environment: `DOTS_LOGIN_SHELL` (login shell, zsh unless set), `DOTS_UPGRADE=1` (full upgrade first), `GIT_NAME`, `GIT_EMAIL`. Git identity lives in `~/.gitconfig.local`.

### Windows

`dots.cmd` takes the same options (`--list-packages`, `--packages=shell,neovim`, `--preset=general`); a package is a module there. It unblocks the downloaded files and runs `install.ps1` with the execution policy bypassed for that run only, so it also works on a zip download. Directly: `.\install.ps1 -List`, `-Modules git,nvim`, `-Skip packages`, `-DryRun`, `-NoElevate`.

Packages come from `packages/windows.txt` (winget ids). Each is tried with winget, then Chocolatey (`packages/windows-choco.txt`, elevated shell only); `-PackageManager choco` or `DOTS_PKG_MANAGER=choco` flips the order. Installed packages are skipped, every install has a time limit, and a report is written to the Desktop. `modules/05-buildtools.ps1` and `modules/66-devtools.ps1` set up the MSVC build tools, Rust, Go, Python, C/C++ and Node.

## What is in it

- **Theme:** Ayu Mirage on i3; on niri and Umbriel the colors follow the wallpaper by default (Noctalia and matugen). `theme ayu-mirage | kanagawa | wallpaper | toggle | status` recolours every app at once; `kanagawa` is Kanagawa Wave (slightly darker background than stock), the second fixed palette, on Linux and Windows; `wallpaper` takes the colours from the current wallpaper (Linux). Windows Terminal is translucent (85%) with acrylic blur.
- **Font:** Maple Mono NF (SIL OFL) in `assets/fonts`. `font maple | ubuntu | list | status` switches it everywhere. Japanese and Korean glyphs come from Noto CJK (the `cjk-fonts` step).
- **Desktop:** i3 on every distro; niri and Umbriel with Noctalia on CachyOS and Fedora (`noctalia-palette ayu-mirage | kanagawa | just-black | wallpaper`; by default Noctalia makes the colours from the wallpaper). `--wm=i3` skips the Wayland ones; all three are installed by default.
- **File manager:** Luciole (Noctalia) on niri and Umbriel (`Mod+E`), Thunar on i3 and as the fallback.
- **Keybindings:** identical across distros, see [KEYBINDINGS.md](KEYBINDINGS.md).
- **Shell:** zsh, fish, bash and PowerShell share aliases, functions and a one-line session banner. `ghclone` and `ghcreate` wrap `gh` (run `gh auth login` first); repos go to `~/workspace/github`.
- **Editors:** Neovim is the daily one (`configs/nvim`, one file per plugin under `lua/plugins/`). Doom Emacs is the second editor, set up to feel like the Neovim config (Vim keys, `SPC` leader, same theme), see [docs/EMACS.md](docs/EMACS.md).
- **tmux, yazi, ghostty:** tmux-which-key (prefix, then `Space`), a theme-aware status bar; yazi with an Ayu flavor; ghostty with a cursor trail shader (1.2+).
- **Wallpaper picker:** the Wallpaper Carousel plugin; `Mod+W` on niri, `Mod+Shift+W` on Umbriel.
- **Brave and Spotify:** the `brave-debloat` step writes managed policies to `/etc/brave/policies/managed/`; undo by deleting that file. Spotify comes with Spicetify (Sleek): open Spotify once, log in, then run `spicetify backup apply`.
- **Japanese input:** `dots japanese` installs fcitx5 with Mozc; log in again, then `Ctrl+Space` toggles it.
- **Login screen:** on CachyOS, Arch and Fedora 44+ it is Noctalia Greeter (greetd), so login looks like the Noctalia lock screen; `DOTS_GREETER=sddm` keeps SDDM. Ubuntu and Kali use SDDM; `dots qylock` there installs the qylock themes (`qylock-theme list | <name> | preview <name>`).
- **Virtual machines:** the `services` step installs QEMU/KVM, libvirt and virt-manager; `mkvm <name> <iso>` builds a UEFI VM, `cachyos-vm` fetches the latest CachyOS ISO. The `vm-tools` step installs guest tools inside a VM.
- **Archives:** `extract file...` and `compress out.tar.zst files...`.

## Tools

```bash
tools/gdrive-obsidian.sh           # rclone Google Drive mount (systemd user service) and an Obsidian vault
tools/gdrive-obsidian.sh status    # set GDRIVE_CLIENT_ID and GDRIVE_CLIENT_SECRET to use your own API client
tools/vmware-workstation.sh        # VMware Workstation Pro
tools/test-dots.sh                 # self-test: lists, dry runs of every preset, KEYBINDINGS.md freshness
```

VMware: download `VMware-Workstation-Full-*.bundle` from support.broadcom.com into `~/Downloads` (or set `VMWARE_BUNDLE`); it is not in git. After a kernel update run `tools/vmware-workstation.sh modules`. Secure Boot must be off.

## Layout

```
bootstrap.sh / .ps1        one-line installers
dots / dots.cmd            entry points (install.sh and install.ps1 sit behind them)
presets.conf               presets
helper/                    shared helpers, the package registry, status and uninstall
functions/                 numbered Linux steps (bash)
modules/                   numbered Windows steps (PowerShell)
packages/                  package lists per distro
configs/                   one folder per application
assets/fonts               fonts
```

## Credits

Most of this is other people's work that I configured or learned from. Thank you to:

- **[dmmulroy](https://github.com/dmmulroy)**, for the idea behind the `dots` command (one CLI with verbs over modular steps).
- **JellyDotFiles** and its author, for the Umbriel, Noctalia, herdr, fuzzel, foot and keyd setups I adapted.
- **Noctalia** and **Umbriel** (the Noctalia project), the shell and the Wayland compositor.
- **Ayu** (dempfi/ayu) for the Ayu Mirage palette, ported here to every app.
- **Kanagawa** by rebelot ([kanagawa.nvim](https://github.com/rebelot/kanagawa.nvim), MIT) for the Kanagawa Wave palette and the Neovim colorscheme.
- **Doom Emacs** by hlissner and contributors ([doomemacs](https://github.com/doomemacs/doomemacs), MIT), the Emacs framework the Emacs config is built on.
- **Maple Mono** by subframe7536 ([maple-font](https://github.com/subframe7536/maple-font), SIL OFL), plus Ubuntu Nerd and Symbols Nerd from the [Nerd Fonts](https://www.nerdfonts.com/) project and Google's Noto CJK.
- **qylock** by Darkkal44 ([qylock](https://github.com/Darkkal44/qylock)) for the SDDM login themes.
- **tmux-which-key** by alexwforsythe, **yazi** by sxyazi and its plugin authors (compress, lin-decompress, mount), **Neovim**, **Starship**, **fastfetch**, **kitty**, **ghostty**, **foot**, **fuzzel**, **lazygit**, **mpv**, **keyd**.
- **spicetify-themes** (Sleek) for Spotify, and **claude-desktop-debian** by aaddrick.
- **type3demo** for the Wallpaper Carousel Noctalia plugin (MIT), bundled in `configs/noctalia/plugins` until it is in the community plugin repo.
- **Chris Titus Tech's winutil** for the Windows and Brave debloat lists, and **philipl/vmware-host-modules** for the VMware module build.
- **PEASS-ng**, **PayloadsAllTheThings**, **jwt_tool** and **firmwalker** in the pentest tooling.

If I took an idea from you and forgot to list it, open an issue and I will add it.
