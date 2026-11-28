# Emacs

Plain Emacs, modelled on tsoding's setup ([rexim/dotfiles](https://github.com/rexim/dotfiles)): stock keybindings, `ido` + `smex`, no Vim emulation, no language servers. Theme: Ayu Mirage (`ayu-mirage-theme.el`).

## Run it

PowerShell or bash: `emacs file.c` (or `e file.c` in PowerShell). First start installs the packages from MELPA, so it needs internet once and takes a minute.
Install on Windows: `./install.ps1 -Modules emacs,shell`.

## Keys you need first

| Do | Keys |
|---|---|
| Open file | `C-x C-f` |
| Save | `C-x C-s` |
| Quit Emacs | `C-x C-c` |
| Cancel anything | `C-g` |
| Run a command | `M-x` (smex) |
| Switch buffer | `C-x b` |
| Close window / other window | `C-x 0` / `C-x o` |
| Undo | `C-/` |
| Search | `C-s` (again for next, `C-r` backwards) |
| Compile / recompile | `C-c c` / `C-c r` |
| Git status / log (magit) | `C-c m s` / `C-c m l` |
| Duplicate line | `C-,` |
| Move line or region | `M-p` / `M-n` |
| Multiple cursors | `C->` next, `C-<` previous, `C-c C-<` all |
| Grep selection in directory | `C-x p s` |
| Move between windows | `S-<arrow>` |

`C` is Ctrl, `M` is Alt.

## First C program

1. `emacs hello.c`
2. Type a `main`, save with `C-x C-s`.
3. `C-c c`: the command is pre-filled (compile then run), Enter.
4. The output appears in the compilation window.

Needs a C compiler on PATH (`gcc` or `clang`).

## Files

- `configs/emacs/init.el` is the whole config, about 140 lines.
- `configs/emacs/ayu-mirage-theme.el` is the theme, loaded from the same folder.
- Customize-generated settings go to `custom.el` next to `init.el`.
- Linux: `~/.config/emacs/`. Windows: `%APPDATA%\.emacs.d\`.

## Files, directories, splits

| Do | Keys |
|---|---|
| Create or open a file | `C-x C-f`, type a new name, Enter (saved on `C-x C-s`) |
| Open a directory (dired) | `C-x C-f`, type the folder path, Enter |
| In dired: open / up | `Enter` / `^` |
| In dired: new folder | `+` |
| In dired: rename / copy / delete | `R` / `C` / `D` (`D` asks first) |
| Split left/right | `C-x 3` |
| Split top/bottom | `C-x 2` |
| Jump to the other window | `C-x o` or `S-<arrow>` |
| Close this window / all others | `C-x 0` / `C-x 1` |

Key cheat sheet: `C-c ?` or `F12` opens a list of every key above with what it does; `C-h b` lists all keys active in the current buffer.
