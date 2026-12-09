# Mirrors powershell/functions/emacs.ps1: the GUI opens detached, console flags run in place
function emacs --description 'emacs: GUI detached, console flags in place'
    if not command -q emacs
        echo "emacs not found; install it with your package manager" >&2
        return 1
    end
    for a in $argv
        switch $a
            case -nw --no-window-system -batch --batch -version --version -help --help --script --daemon --fg-daemon --debug-init --eval
                command emacs $argv
                return
        end
    end
    if test -n "$DISPLAY" -o -n "$WAYLAND_DISPLAY"
        command emacs $argv >/dev/null 2>&1 &
        disown
    else
        command emacs -nw $argv
    end
end
