# Dotfiles: rules for AI edits

Read this, then read the source. The source wins. Keep replies short; the owner is saving tokens for learning.

## Layout
- `dots` (Linux; `install.sh` is a thin wrapper) and `dots.cmd` -> `dots.ps1` -> `install.ps1` (Windows) are the entry points. `presets.conf` holds the presets for both. Steps are `functions/NN-name.sh` (Linux) and `modules/NN-name.ps1` (Windows); the number is the run order.
- `helper/helper.sh` and `helper/helper.ps1` hold the shared functions (`run`, `link_config`, `copy_config`, `backup_path`, `pkg_install`, `fetch`). Use them; do not re-implement.
- `helper/packages.sh` is the registry behind `dots --packages` and `--list-packages`: a new installable app gets a row there (and a path entry in `items.sh`).
- `configs/scripts/keybindings` reads each app's real config, so a new keybinding needs no doc edit; regenerate `KEYBINDINGS.md` with `configs/scripts/keybindings -m -r configs > KEYBINDINGS.md`.
- `helper/items.sh` is the per-tool contract: every tool listed there has a state check and an uninstall. A new tool gets an entry (name:step), its owned paths and, if generated, its generated paths.
- `configs/` is the source of what lands in `$HOME`; `assets/` has fonts and wallpapers; `packages/*.txt` are per-distro lists.
- Only one place per fact. `README.md` is the overview, `KEYBINDINGS.md` is keys; do not copy inventories into this file.

## Hard rules
1. **Icons:** always Nerd Font glyphs in configs, bars, prompts and UI. Never emoji. This is the owner's first rule.
2. **Unattended:** no prompts anywhere (`-y`, `--noconfirm`, `DEBIAN_FRONTEND=noninteractive`, `GIT_TERMINAL_PROMPT=0`). One `sudo -v` plus the keepalive; one UAC on Windows.
3. **Copy, never symlink** configs, and back up before replacing (`backup_path` -> `~/.dotfiles-backup/<timestamp>`). Every install must be idempotent: a second run changes nothing.
4. **Uninstall removes only what the tool owns**, and moves it to the backup first. Never `rm -rf` a user directory.
5. **Every distro:** CachyOS, Fedora, Ubuntu, Debian and Kali. A package missing on one distro is skipped with a warning, not a failure. Check `packages/<distro>.txt` names (they differ).
6. **Windows scripts:** ASCII only (Windows PowerShell 5.1 reads UTF-8 without BOM as ANSI); never call `exit` from `bootstrap.ps1` (it runs under `iex` and would close the terminal); long steps need a time limit and a progress line.
7. **Theme:** Ayu Mirage `#1F2430` is the default, Kanagawa Wave (`theme kanagawa`, background `#181820`) the second fixed palette; new coloured tools must follow `theme` (see `configs/scripts/theme-extras`, and the palettes in `configs/scripts/theme-render`) instead of hard-coding colours.
8. **Fonts:** Maple Mono NF is the default; `font <name>` switches all apps (`configs/scripts/font`).
9. **No secrets:** tokens, keys, `.env`, Brave profiles and browser data never go in the repo.

## Workflow
1. Read the step or module and the files it deploys before editing.
2. Edit in the repo, never in the deployed copy under `$HOME`.
3. Validate the narrowest thing: `shellcheck -x <file>`, `bash -n`, `python3 -c "import tomllib"` for TOML, `dots status`; `tools/test-dots.sh` is the smoke test; for Windows run `python3 windows/tests/static.py` if present. Test installers against a throwaway `HOME`, never the owner's live config.
4. Say plainly what was not tested (real distro installs, Windows, GPU effects). Do not claim a fix works until the owner confirms it.

## Git
- Commit only when asked. Author must be `0xhealer <76742567+0xhealer@users.noreply.github.com>`; check `git config user.name` first.
- Stage specific paths, never `git add -A` blindly. Never force-push or rewrite pushed history without explicit permission.
- Subjects: `feat(<tool>): ...`, `fix(<tool>): ...`, `config(<tool>): ...`, `docs: ...`, `chore: ...`.
