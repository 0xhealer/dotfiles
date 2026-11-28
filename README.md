# dotfiles

> **Disclaimer.** This repo is built around my own machines and habits (CachyOS, Fedora, Ubuntu, Kali and Windows; Ayu Mirage and Maple Mono; niri, Umbriel and i3). It is published so you can read it and borrow ideas, **not to be copied blindly**. Read what a step does before you run it, start with `dots --dry-run`, and expect to change things. It installs packages, writes into `$HOME` (old files are backed up to `~/.dotfiles-backup`) and, for some steps, changes system settings with sudo. No warranty, see [LICENSE](LICENSE).

Dotfiles and a modular installer for Windows and Linux.

## Install

Linux (CachyOS/Arch, Fedora, Ubuntu/Debian, Kali), one line; it needs only `curl`, installs `git` if missing, fetches the repo to `~/.dotfiles` and runs the full install for your distro:

```bash
curl -fsSL https://raw.githubusercontent.com/0xhealer/dotfiles/main/bootstrap.sh | bash
# only a preset or some packages (a dry run first is a good idea):
curl -fsSL https://raw.githubusercontent.com/0xhealer/dotfiles/main/bootstrap.sh | bash -s -- --dry-run --preset=general
curl -fsSL https://raw.githubusercontent.com/0xhealer/dotfiles/main/bootstrap.sh | bash -s -- --packages=zsh,nvim
```

Windows (PowerShell, as your normal user):

```powershell
irm https://raw.githubusercontent.com/0xhealer/dotfiles/main/bootstrap.ps1 | iex
# with options:
$env:DOTS_ARGS = '--preset=general'; irm https://raw.githubusercontent.com/0xhealer/dotfiles/main/bootstrap.ps1 | iex
```

Prefer to read first? Open `bootstrap.sh` / `bootstrap.ps1` (short), or download the repo as a zip, unzip it and run `./dots` (see below). After the first run the `dots` command is in `~/.local/bin`.

| Target | Desktop | Terminals | Shell | Browser | Editors |
| --- | --- | --- | --- | --- | --- |
| Ubuntu | i3, polybar, rofi, dmenu, picom, dunst (GNOME kept as a session) | kitty | zsh, fish, starship | Brave | VS Code, Neovim |
| Kali | i3, polybar, rofi, dmenu, picom, dunst (KDE kept as a session) | kitty | zsh, fish, starship | Brave | VS Code, Neovim |
| CachyOS | i3, polybar, rofi, dmenu, picom, dunst | kitty | zsh, fish, starship | Brave | VS Code Insiders, Neovim |
| Fedora | i3, polybar, rofi, dmenu, picom, dunst | kitty | zsh, fish, starship | Brave | VS Code Insiders, Neovim |
| Windows | - | Windows Terminal | PowerShell 7, starship | Brave | VS Code, Neovim |

GRUB is configured on Linux when `/etc/default/grub` exists. Everything is opaque by default (clean screenshots); on i3 `Super+Shift+T` toggles translucent terminals.

## Layout

```
bootstrap.sh / .ps1        one-line installers (fetch the repo, then run dots)
dots / dots.cmd            main entry points (Linux / Windows)
install.sh / install.ps1   thin wrapper / the Windows installer behind dots.cmd
presets.conf               presets (general, pentest, minimal, wayland, all; Linux and Windows)
helper/                    helper.sh, helper.ps1, packages.sh (the registry), items.sh (status/uninstall)
functions/                 numbered Linux steps (bash)
modules/                   numbered Windows steps (PowerShell)
packages/                  one package list per distro, windows.txt, vscode-extensions.txt
configs/                   one folder per application
assets/fonts (wallpapers live in github.com/0xhealer/wallpapers)
```

## Linux

The repo is a zip you unzip: no git and no fixed path needed. Run `dots` from the unzipped folder.

```bash
./dots init                        # optional: copy to ~/.dotfiles and put `dots` in ~/.local/bin
dots --list-packages               # every config package that can be installed on its own
dots --packages=zsh,nvim           # only those (config + the program if missing)
dots --list-presets
dots --preset=general              # general | pentest | minimal | wayland | all
dots --preset=wayland --wm=umbriel,niri   # desktops: i3, niri, umbriel (Umbriel works with Noctalia)
dots                               # default: the full install for this machine (distro detected; Kali adds the pentest toolkit, other distros skip it)
dots --list                        # install steps
dots shell starship                # whole steps
dots --skip grub
dots --dry-run --preset=pentest
dots status                        # every tool: ok / differs / missing
dots uninstall yazi                # remove only that tool's files (a backup is kept)
keybindings [app]                  # every keybinding, read from the live configs (niri, tmux, nvim, ...)
```

`./install.sh` still works and just calls `dots`. A package installs only itself; some share a step (zsh, fish, tmux and scripts are the `shell` step), which is shown by `--list-packages`. Presets and packages are defined in `presets.conf` and `helper/packages.sh`.

Windows: plain `dots.cmd` runs the full Windows install (every module). `dots.cmd --list-packages`, `dots.cmd --packages=shell,neovim`, `dots.cmd --preset=general` (a package is a module there).

Configs are copied into `$HOME`; edit the repo and re-run the installer (or the step) to apply changes. Replaced files are moved to `~/.dotfiles-backup/<timestamp>`. Logs go to `~/.local/state/dotfiles`.

Environment: `DOTS_LOGIN_SHELL` (default `zsh`), `DOTS_UPGRADE=1` (full upgrade first), `GIT_NAME` / `GIT_EMAIL`.

## Windows

Windows packages (`modules/10-packages.ps1`, master list `packages/windows.txt` as winget ids): every package is tried with winget first and falls back to Chocolatey (`packages/windows-choco.txt`, elevated shell only) when winget fails or cannot start; `-PackageManager choco` flips the order. Already installed packages are detected and skipped, every install has a time limit, and `install.ps1` uses winget by default and never asks; `-PackageManager choco` or `DOTS_PKG_MANAGER=choco` opts into Chocolatey first), and writes `dotfiles-install-report.md` to the Desktop at the end.

Windows toolchains: `modules/05-buildtools.ps1` installs Visual Studio Build Tools (only the needed components: MSVC and `link.exe`, one Windows SDK, CMake with Ninja, clang) before the package list, so Rust's MSVC target links; `modules/66-devtools.ps1` sets up Rust (stable MSVC, rust-analyzer, clippy, rustfmt), Go, Python, C/C++ (clang from the Build Tools LLVM component, clangd via Mason) and web (Node) and puts cargo, go and npm bins on PATH. WinLibs, Kitware.CMake and the VC redistributable were dropped from `packages/windows.txt` because the Build Tools cover them; Neovim compiles treesitter parsers with clang.

Run `install.cmd` (double-click it, or `.\install.cmd` in a terminal). A repo downloaded as a zip is tagged "from the internet", so PowerShell refuses to run `install.ps1` directly ("not digitally signed") and the script can't fix that from inside itself. `install.cmd` isn't subject to the execution policy: it unblocks every file, then starts `install.ps1` with the policy bypassed for that run only. It takes the same arguments, e.g. `.\install.cmd -DryRun`.

Manual equivalent, if you prefer:

```powershell
Get-ChildItem -Recurse -File | Unblock-File
Set-ExecutionPolicy -Scope Process Bypass
.\install.ps1
```

If your organisation manages the policy ("Security error"), use `install.cmd` or the one-liner below.

```powershell
pwsh -ExecutionPolicy Bypass -File .\install.ps1
.\install.ps1 -List
.\install.ps1 -Modules git,nvim
.\install.ps1 -Skip packages
.\install.ps1 -DryRun
.\install.ps1 -NoElevate
```

`install.ps1` asks for UAC once if not elevated.

Everything is copied, so re-run the module after editing a config in the repo.

## GitHub helpers

`ghclone <repo|owner/repo|url> [dir]` clones with `gh` into `~/workspace/github` (override with `GH_CLONE_DIR`) and changes into it. A bare name uses your own account.

`ghcreate [name] [-p] [-d description]` creates a private repo (public with `-p`). With a name it makes `~/workspace/github/<name>` with a first commit and pushes it; without one it publishes the current git repo.

Both exist in zsh, bash (`~/.config/shell/gh.sh`), fish and PowerShell. Run `gh auth login` once first.

## Notes

- Emacs (optional, secondary editor; Neovim stays the daily one): `configs/emacs/init.el`, plain Emacs modelled on tsoding's setup (stock keys, ido + smex, magit, multiple-cursors, no Vim emulation) with the Ayu Mirage theme. Guide: `docs/EMACS.md`. Launch from PowerShell with `emacs` or `e`.
- Keybindings are identical across distros, see [KEYBINDINGS.md](KEYBINDINGS.md).

- Font: Maple Mono NF (`assets/fonts/Maple Mono NF`, SIL OFL) in every app; Ubuntu Nerd is the alternative (`font maple | ubuntu`). Japanese and Korean glyphs come from Noto CJK (the `cjk-fonts` step). Sizes: Windows Terminal 12, everything else 14.
- Linux desktop: i3 (X11) on every distro, plus niri (Wayland, with Noctalia as bar/launcher/lock) on CachyOS and Fedora only (`noctalia-palette ayu-mirage | just-black | wallpaper`; skip it with `dots --wm=i3`). i3 uses polybar, rofi, dmenu, picom, dunst, feh, i3lock, Maple Mono NF and Ayu Mirage by default. Sway and Vicinae are no longer installed; their configs stay in `configs/` for reference. Umbriel (the Noctalia project's Wayland compositor) is selectable beside niri with `--wm=umbriel` on Arch and Fedora; it shares Noctalia and Ayu colours.
- Theme switch: `theme ayu-mirage | wallpaper | toggle | status` changes the colours of every app at once. Ayu Mirage is the fixed palette; `wallpaper` takes the colours from the current wallpaper (Linux).
- `~/workspace/github` is created on every machine (where `ghclone` and `ghcreate` put repos). Kali also gets a flat `~/tools` from the `pentest-tools` step: tools from the Kali repos (`packages/kali-pentest.txt`) and PyPI (frida-tools, objection, apkleaks via pipx) install the normal way, and the GitHub tools (jwt_tool with its own venv and launcher, PEASS-ng, firmwalker, PayloadsAllTheThings) are cloned into `~/tools`. MobSF runs in Docker through the `mobsf` alias (web UI on port 8000, data in `~/.MobSF`). Packages missing from your repos are skipped with a warning.
- The `vm-tools` step installs the guest tools only when it runs inside a VM (open-vm-tools for VMware, spice-vdagent, VirtualBox additions), so the display follows the window size; i3 starts the matching helper at login.
- Session banner: every bash, zsh, fish and PowerShell terminal prints a one-line `─ distro icon OS · kernel · desktop/WM · shell ─` header (`configs/scripts/shell-header`; `header.ps1` on Windows). `ff` still runs the full fastfetch.
- Aliases and functions: `configs/zsh/` (`aliases`, `keybinds`, `header`, `fzf`, `zoxide`, `functions/`) and `configs/fish/conf.d/` (`aliases`, `functions`, `keybinds`, `header`) mirror `configs/powershell/powershell/aliases.ps1` and `functions/`. Package helpers (`update`, `upgrade`, `uplist`, `search`, `pinstall`, `remove`) pick apt, dnf, yay or pacman.
- Git identity lives in `~/.gitconfig.local`.

## Login screen themes (CachyOS and Fedora)

`./install.sh qylock` installs the qylock SDDM themes `sword` (default, animated) and `ninja_gaiden` (static fallback). For more, run `DOTS_QYLOCK_THEMES="sword ninja_gaiden enfield pixel-sakura wuwa" ./install.sh qylock` (the first one is the default). Switch with `qylock-theme list`, `qylock-theme <name>` or `qylock-theme preview <name>`; a choice made that way survives re-running the installer. VMware keeps the plain dots theme.


## Google Drive and Obsidian (Linux)

```bash
tools/gdrive-obsidian.sh          # install rclone, sign in once, mount ~/GoogleDrive, create the Obsidian vault
tools/gdrive-obsidian.sh status
```

Google has no Linux client, so Drive is an rclone mount run as a systemd user service (`rclone-gdrive.service`, full VFS cache so notes stay readable offline). The vault lives in `~/GoogleDrive/Obsidian`; Flatpak Obsidian is given access to the mount. Set `GDRIVE_CLIENT_ID` and `GDRIVE_CLIENT_SECRET` to use your own Google API client instead of rclone's shared one.

## Spotify and Spicetify

Linux only, Windows gets neither. The `spotify` step installs Spotify (Spotify's apt repo on Ubuntu and Kali, the AUR on CachyOS, the Flathub user flatpak on Fedora) and Spicetify. Spicetify uses the Sleek theme. Spicetify can only patch Spotify after it has run once, so open Spotify, log in, then run `spicetify backup apply`. After a Spotify update, run `spicetify restore backup apply`.

## Brave debloat (Linux)

`./install.sh brave-debloat` writes managed policies to `/etc/brave/policies/managed/dotfiles-debloat.json` (Chris Titus' winutil "Debloat Brave" set: Rewards, Wallet, VPN, Leo AI and stats ping off, plus P3A and metrics off) and makes Brave the default browser. Undo with `sudo rm /etc/brave/policies/managed/dotfiles-debloat.json`; check `brave://policy`.

## Japanese input

`dots --packages=cjk-fonts` installs the Noto CJK fonts and per-language glyph rules (Japanese, Korean, Chinese; Linux, part of the general and wayland presets). `./install.sh japanese` installs fcitx5 + Mozc, sets the input env vars, starts fcitx5 with the session and prefers Japanese glyphs (Noto CJK JP). Re-login, then `Ctrl+Space` toggles Japanese input. Folders open in Thunar.

## yazi and ghostty (Linux)

`yazi` step: file manager with git status, rounded borders, mount, compress and extract (`c a`, `c x`), the linemode keys `m s | t | p | n`, and an Ayu Mirage flavor rendered by `theme`, so it follows the theme like tmux does. Config in `configs/yazi`. Ghostty draws a smooth cursor trail through `configs/ghostty/shaders/cursor-trail.glsl` (Ghostty 1.2 or newer); delete the two `custom-shader` lines in `configs/ghostty/config` to turn it off.

## tmux (Linux)

Installed on every distro (`shell` step), config in `configs/tmux/tmux.conf`, keys in KEYBINDINGS.md. No plugin manager on purpose: the one plugin, tmux-which-key (prefix, then `Space` opens a key menu), is cloned by the installer to `~/.tmux/plugins`. Also: popups to create, rename and kill sessions (`N`, `W`, `D`), `Alt+1..9` for windows, `Alt+h/j/k/l` for panes. `theme` rewrites `~/.config/theme/tmux.conf`, so the status bar follows the theme or the wallpaper, and reloads running sessions.

## Virtual machines (Linux)

The `services` step installs QEMU/KVM, libvirt, virt-manager, virt-viewer, UEFI firmware (OVMF), swtpm (Windows 11), virtiofs and libguestfs, starts libvirtd and the NAT network, and adds you to the `libvirt` and `kvm` groups (log out and in once). `virsh`, `virt-install` and virt-manager use the system connection by default, so no sudo. On btrfs the image folder is set no-CoW. Windows guests: `virtio-win` drivers come from the AUR on CachyOS.

- `virt-manager`: the GUI, New VM, pick an ISO, Forward until done.
- `mkvm <name> <iso> [ram_mb] [cpus] [disk_gb]`: UEFI VM with virtio disk and network in one command.
- `cachyos-vm`: downloads the latest CachyOS ISO and builds a VM from it.
- VMware Workstation (step `vmware`) can sit next to KVM but runs slower while the kvm modules are loaded; use one or the other for heavy VMs.

## VMware Workstation Pro (Linux)

Download `VMware-Workstation-Full-*.bundle` from support.broadcom.com (login needed, free for personal use) into `~/Downloads`, then `tools/vmware-workstation.sh` installs the build deps, the bundle, the patched kernel modules (philipl/vmware-host-modules fork, 26h1 branch) and the services. After a kernel update run `tools/vmware-workstation.sh modules`. Secure Boot must be off, the modules are unsigned.


## VMware installer

The Broadcom `VMware-Workstation-Full-*.bundle` is not stored in git (too big, and it is Broadcom's file). Copy it into the repo root next to `install.sh`, then `./install.sh vmware` (or `tools/vmware-workstation.sh`) installs it. `*.bundle` is git-ignored.

- i3 configs (`configs/i3`, `configs/polybar`, matugen i3/polybar templates) are kept in the repo but i3 is not installed by any step; install it yourself if you want it.

## Archives (Linux)

File Roller is the GUI (right-click in Thunar via `thunar-archive-plugin`, default for archive types). CLI: `extract [-d dir] file...` (alias `x`) unpacks anything (tar.*, zip, rar, 7z, iso, deb, rpm, gz/xz/zst...) into a folder without tarbombs; `compress out.tar.zst|tar.gz|tar.xz|zip|7z files...` makes one. Scripts live in `configs/scripts/`, linked to `~/.local/bin`.

## Fonts

All fonts are in `assets/fonts` and are free to redistribute (Maple Mono NF is SIL OFL, github.com/subframe7536/maple-font) and installed by the `fonts` step. `font maple | ubuntu | list | status` switches the monospace font for kitty, ghostty, Noctalia, GTK, VS Code and the kept i3/rofi/dunst/sway configs in one go, like `theme` does for colours. The choice is saved in `~/.config/theme/font` and re-applied by the installer. Default: Maple Mono NF.

## Neovim

`nvim` runs `configs/nvim`: one config with a debugger (codelldb, debugpy, delve, js-debug), neotest, trouble, outline, folds, diff view and project search/replace, with keys grouped under `Space` (see KEYBINDINGS.md). Colorscheme: `ayu-mirage`.

## Competitive programming (Neovim and Emacs)

Same keys in both editors. `F5` / `<leader>pr` compiles and runs on `<name>.in`; `F6` / `<leader>pt` judges every `<name>[.N].in` against its `.out` (AC / WA / RE / TLE, 5 s limit); `<leader>pi` / `F7` opens the `.in` and `.out` beside the code; `<leader>pn` / `M-x cp-template` inserts the template. New `.cpp`, `.py` and `.rs` files under a `cp/`, `contest/`, `codeforces/`, `atcoder/`, `cses/` or `leetcode/` folder get the template automatically. C++ builds with `-std=c++20 -O2 -DLOCAL` (plus sanitizers on Linux), so `dbg(x)` prints only locally. Sources: `configs/nvim/lua/cp.lua`, `configs/emacs/cp.el`, templates in `configs/nvim/cp` and `configs/emacs/cp`. The `.in` / `.out` files and the output pane are not committed anywhere.

Neovim plugin layout: `lua/plugins/init.lua` loads `lua/plugins/core/*.lua` (theme loader, icons, Oil, completion, Noice, Snacks, gitsigns, Telescope, treesitter, Mason) and `lua/plugins/ide/*.lua` (which-key, debugger, tests, diagnostics, navigation, git/search, extras, editing, formatting). One file per plugin or feature: the plugins it needs are listed at the top (`packinstall.add`), the setup and keys below. To add a plugin, copy a small file such as `core/oil.lua` and add its name to the list in the folder's `init.lua`.

## Credits

Most of this is other people's work that I configured or learned from. Thank you to:

- **JellyDotFiles** and its author, for the `bootstrap` verbs idea behind `dots`, and the Umbriel, Noctalia, herdr, fuzzel, foot and keyd setups I adapted.
- **Noctalia** and **Umbriel** (the Noctalia project), the shell and the Wayland compositor.
- **Ayu** (dempfi/ayu) for the Ayu Mirage palette, ported here to every app.
- **Maple Mono** by subframe7536 ([maple-font](https://github.com/subframe7536/maple-font), SIL OFL), plus Ubuntu Nerd and Symbols Nerd from the [Nerd Fonts](https://www.nerdfonts.com/) project and Google's Noto CJK.
- **qylock** by Darkkal44 ([qylock](https://github.com/Darkkal44/qylock)) for the SDDM login themes.
- **tmux-which-key** by alexwforsythe, **yazi** by sxyazi and its plugin authors (compress, lin-decompress, mount), **Neovim**, **Starship**, **fastfetch**, **kitty**, **ghostty**, **foot**, **fuzzel**, **lazygit**, **mpv**, **keyd**.
- **spicetify-themes** (Sleek) for Spotify, and **claude-desktop-debian** by aaddrick.
- **Chris Titus Tech's winutil** for the Windows and Brave debloat lists, and **philipl/vmware-host-modules** for the VMware module build.
- **PEASS-ng**, **PayloadsAllTheThings**, **jwt_tool** and **firmwalker** in the pentest tooling.
- Wallpapers are in [0xhealer/wallpapers](https://github.com/0xhealer/wallpapers), with their own credits file.

If I took an idea from you and forgot to list it, open an issue and I will add it.
