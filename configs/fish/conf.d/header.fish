# Session banner (distro icon, OS, kernel, WM, shell): configs/scripts/shell-header, shared by bash, zsh and fish
status is-interactive; or return

if not set -q _DOTS_HEADER_SHOWN; and test "$TERM" != dumb; and isatty stdout
    set -gx _DOTS_HEADER_SHOWN 1
    set -l hdr $HOME/.local/bin/shell-header
    test -x $hdr; or set hdr (command -v shell-header)
    test -n "$hdr"; and env SHELL_VER=$version $hdr fish
end
