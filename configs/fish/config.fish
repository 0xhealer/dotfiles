# fish: the login shell on Linux. Machine-only settings go in ~/.config/fish/local.fish (not in git).
fish_add_path -g $HOME/.local/bin $HOME/.cargo/bin $HOME/go/bin
set -gx EDITOR nvim
set -gx VISUAL nvim
set -g fish_greeting

if status is-interactive
    type -q starship; and starship init fish | source
    type -q zoxide; and zoxide init fish | source
    type -q fzf; and fzf --fish 2>/dev/null | source

    abbr -a .. 'cd ..'
    abbr -a ... 'cd ../..'
    abbr -a v nvim
    abbr -a g git
    abbr -a gs 'git status'
    abbr -a ga 'git add'
    abbr -a gc 'git commit'
    abbr -a gp 'git push'
    abbr -a gl 'git log --oneline --graph --decorate'
    abbr -a t 'tmux new -A -s main'

    if type -q eza
        alias ls 'eza -al --group-directories-first --icons'
        alias lt 'eza --tree --level=2 --icons'
    else
        alias ls 'ls -alh --color=auto'
    end
    alias mkdir 'mkdir -pv'
    alias ports 'ss -tulpn'
end

test -r $HOME/.config/fish/local.fish; and source $HOME/.config/fish/local.fish
