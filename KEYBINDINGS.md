# Keybindings

Generated from the configs by `keybindings -m -r configs`; the same data is what `keybindings [app]` prints on your machine.

## niri (Mod = Super)

| Keys | Action |
| --- | --- |
| `Mod+Shift+Slash` | show-hotkey-overlay |
| `Mod+Return` | spawn "kitty" |
| `Mod+B` | spawn "sh" "-c" "for b in brave-browser brave brave-bin firefox firefox-esr; do command... |
| `Mod+E` | spawn "sh" "-c" "if command -v luciole >/dev/null; then exec luciole; else exec thunar;... |
| `Mod+Space` | spawn "sh" "-c" "if command -v vicinae >/dev/null; then exec vicinae toggle; else exec ... |
| `Mod+D` | spawn "sh" "-c" "if command -v vicinae >/dev/null; then exec vicinae toggle; else exec ... |
| `Mod+Shift+D` | spawn "noctalia" "msg" "panel-toggle" "launcher" |
| `Mod+S` | spawn "noctalia" "msg" "panel-toggle" "control-center" |
| `Mod+Shift+V` | spawn "noctalia" "msg" "panel-toggle" "clipboard" |
| `Mod+N` | spawn "noctalia" "msg" "notification-dnd-toggle" |
| `Mod+Shift+N` | spawn "noctalia" "msg" "notification-clear-active" |
| `Mod+W` | spawn "sh" "-c" "noctalia msg panel-toggle type3demo/wallpaper-carousel:keys \|\| { notif... |
| `Mod+Shift+W` | spawn "noctalia" "msg" "wallpaper-random" |
| `Mod+Alt+L` | spawn "noctalia" "msg" "session" "lock" |
| `Mod+Shift+E` | spawn "noctalia" "msg" "panel-toggle" "session" |
| `Mod+Shift+R` | spawn "noctalia" "msg" "config-reload" |
| `Mod+Shift+P` | power-off-monitors |
| `XF86AudioRaiseVolume` | spawn "wpctl" "set-volume" "-l" "1.0" "@DEFAULT_AUDIO_SINK@" "5%+" |
| `XF86AudioLowerVolume` | spawn "wpctl" "set-volume" "@DEFAULT_AUDIO_SINK@" "5%-" |
| `XF86AudioMute` | spawn "wpctl" "set-mute" "@DEFAULT_AUDIO_SINK@" "toggle" |
| `XF86AudioMicMute` | spawn "wpctl" "set-mute" "@DEFAULT_AUDIO_SOURCE@" "toggle" |
| `XF86MonBrightnessUp` | spawn "brightnessctl" "--class=backlight" "set" "+5%" |
| `XF86MonBrightnessDown` | spawn "brightnessctl" "--class=backlight" "set" "5%-" |
| `XF86AudioPlay` | spawn "playerctl" "play-pause" |
| `XF86AudioNext` | spawn "playerctl" "next" |
| `XF86AudioPrev` | spawn "playerctl" "previous" |
| `Mod+Q` | close-window |
| `Mod+Tab` | spawn "noctalia" "msg" "window-switcher" |
| `Mod+O` | toggle-overview |
| `Mod+Left` | focus-column-left |
| `Mod+Down` | focus-window-down |
| `Mod+Up` | focus-window-up |
| `Mod+Right` | focus-column-right |
| `Mod+H` | focus-column-left |
| `Mod+J` | focus-window-down |
| `Mod+K` | focus-window-up |
| `Mod+L` | focus-column-right |
| `Mod+Shift+Left` | move-column-left |
| `Mod+Shift+Down` | move-window-down |
| `Mod+Shift+Up` | move-window-up |
| `Mod+Shift+Right` | move-column-right |
| `Mod+Shift+H` | move-column-left |
| `Mod+Shift+J` | move-window-down |
| `Mod+Shift+K` | move-window-up |
| `Mod+Shift+L` | move-column-right |
| `Mod+Ctrl+Left` | focus-monitor-left |
| `Mod+Ctrl+Right` | focus-monitor-right |
| `Mod+Ctrl+Shift+Left` | move-column-to-monitor-left |
| `Mod+Ctrl+Shift+Right` | move-column-to-monitor-right |
| `Mod+Next` | focus-workspace-down |
| `Mod+Prior` | focus-workspace-up |
| `Mod+Shift+Next` | move-column-to-workspace-down |
| `Mod+Shift+Prior` | move-column-to-workspace-up |
| `Mod+1` | focus-workspace 1 |
| `Mod+2` | focus-workspace 2 |
| `Mod+3` | focus-workspace 3 |
| `Mod+4` | focus-workspace 4 |
| `Mod+5` | focus-workspace 5 |
| `Mod+6` | focus-workspace 6 |
| `Mod+7` | focus-workspace 7 |
| `Mod+8` | focus-workspace 8 |
| `Mod+9` | focus-workspace 9 |
| `Mod+Shift+1` | move-column-to-workspace 1 |
| `Mod+Shift+2` | move-column-to-workspace 2 |
| `Mod+Shift+3` | move-column-to-workspace 3 |
| `Mod+Shift+4` | move-column-to-workspace 4 |
| `Mod+Shift+5` | move-column-to-workspace 5 |
| `Mod+Shift+6` | move-column-to-workspace 6 |
| `Mod+Shift+7` | move-column-to-workspace 7 |
| `Mod+Shift+8` | move-column-to-workspace 8 |
| `Mod+Shift+9` | move-column-to-workspace 9 |
| `Mod+Comma` | consume-window-into-column |
| `Mod+Period` | expel-window-from-column |
| `Mod+R` | switch-preset-column-width |
| `Mod+F` | fullscreen-window |
| `Mod+M` | maximize-column |
| `Mod+C` | center-column |
| `Mod+Minus` | set-column-width "-5%" |
| `Mod+Equal` | set-column-width "+5%" |
| `Mod+V` | toggle-window-floating |
| `Mod+T` | toggle-column-tabbed-display |
| `Mod+Ctrl+L` | spawn "sh" "-c" "exec $HOME/.local/bin/qylock-picker" |
| `Mod+Shift+T` | spawn "sh" "-c" "exec $HOME/.local/bin/niri-transparency toggle" |
| `Mod+Ctrl+M` | spawn "sh" "-c" "exec $HOME/.local/bin/teams-mic toggle" |
| `Print` | screenshot |
| `Ctrl+Print` | screenshot-screen |
| `Alt+Print` | screenshot-window |
| `Mod+Shift+S` | screenshot |

## Umbriel (Mod = Super)

| Keys | Action |
| --- | --- |
| `Ctrl+Mod+R` | config-reload |
| `Mod+Shift+C` | cheatsheet-toggle |
| `Mod+Shift+Return` | workspace-set-layout toggle |
| `Mod+Shift+Escape` | shortcuts-inhibit-toggle |
| `Mod+X` | spawn noctalia msg panel-toggle session |
| `Mod+Shift+Space` | window-move-to-scratchpad |
| `Mod+Ctrl+Space` | window-restore-from-scratchpad |
| `Mod+Alt+Space` | scratchpad-window-show-next |
| `Mod+Alt+Shift+Space` | scratchpad-window-show-previous |
| `Mod+Q` | window-close |
| `Mod+Shift+Q` | window-kill |
| `Mod+V` | window-toggle-floating |
| `Mod+Alt+P` | window-toggle-pinned |
| `Mod+Shift+F` | window-toggle-maximize-to-edges |
| `Ctrl+Shift+Mod+F` | window-toggle-fullscreen |
| `Mod+R` | window-cycle-primary-extent |
| `Mod+C` | column-center |
| `Mod+Shift+X` | window-center |
| `Mod+H` | window-focus-left |
| `Mod+J` | window-focus-down |
| `Mod+K` | window-focus-up |
| `Mod+L` | window-focus-right |
| `Alt+Mod+H` | window-swap-left |
| `Alt+Mod+J` | window-swap-down |
| `Alt+Mod+K` | window-swap-up |
| `Mod+BracketLeft` | window-consume-left |
| `Mod+BracketRight` | window-consume-right |
| `Mod+Shift+BracketLeft` | window-consume-from-left |
| `Mod+Shift+BracketRight` | window-consume-from-right |
| `Mod+Ctrl+BracketLeft` | window-consume-or-expel-left |
| `Mod+Ctrl+BracketRight` | window-consume-or-expel-right |
| `Mod+Return` | spawn kitty |
| `Mod+E` | spawn sh -c 'if command -v luciole >/dev/null; then exec luciole; else exec thunar; fi' |
| `Mod+Shift+A` | column-toggle-tabbed |
| `Mod+Shift+B` | column-toggle-tab-bar |
| `Mod+Shift+P` | column-move-tab-previous |
| `Ctrl+Mod+Tab` | column-focus-tab-next |
| `Ctrl+Shift+Mod+Tab` | column-focus-tab-previous |
| `Mod+Shift+Y` | column-set-display normal |
| `Mod+1` | workspace-switch 1 |
| `Mod+2` | workspace-switch 2 |
| `Mod+3` | workspace-switch 3 |
| `Mod+4` | workspace-switch 4 |
| `Mod+5` | workspace-switch 5 |
| `Mod+6` | workspace-switch 6 |
| `Mod+7` | workspace-switch 7 |
| `Mod+8` | workspace-switch 8 |
| `Mod+9` | workspace-switch 9 |
| `Mod+0` | workspace-switch 10 |
| `Mod+I` | workspace-previous |
| `Mod+U` | workspace-next |
| `Mod+O` | overview-toggle |
| `Ctrl+Mod+I` | window-move-to-workspace-previous |
| `Ctrl+Mod+U` | window-move-to-workspace-next |
| `Shift+Ctrl+Mod+1` | window-move-to-workspace 1 |
| `Shift+Ctrl+Mod+2` | window-move-to-workspace 2 |
| `Shift+Ctrl+Mod+3` | window-move-to-workspace 3 |
| `Shift+Ctrl+Mod+4` | window-move-to-workspace 4 |
| `Shift+Ctrl+Mod+5` | window-move-to-workspace 5 |
| `Shift+Ctrl+Mod+6` | window-move-to-workspace 6 |
| `Shift+Ctrl+Mod+7` | window-move-to-workspace 7 |
| `Shift+Ctrl+Mod+8` | window-move-to-workspace 8 |
| `Shift+Ctrl+Mod+9` | window-move-to-workspace 9 |
| `Shift+Ctrl+Mod+0` | window-move-to-workspace 10 |
| `Ctrl+Shift+Mod+I` | column-move-to-workspace-previous |
| `Ctrl+Shift+Mod+U` | column-move-to-workspace-next |
| `Mod+Shift+I` | workspace-move-up |
| `Mod+Shift+U` | workspace-move-down |
| `Ctrl+Shift+Mod+H` | column-move-to-output-left |
| `Ctrl+Shift+Mod+L` | column-move-to-output-right |
| `Ctrl+Shift+Mod+K` | column-move-to-output-up |
| `Ctrl+Shift+Mod+J` | column-move-to-output-down |
| `Mod+P` | submap panels |
| `submap[panels],Escape` | submap reset |
| `submap[panels],Space` | spawn noctalia msg panel-toggle launcher |
| `submap[panels],C` | spawn noctalia msg panel-toggle control-center |
| `submap[panels],N` | spawn noctalia msg panel-toggle control-center notifications |
| `submap[panels],M` | spawn noctalia msg panel-toggle control-center media |
| `submap[panels],V` | spawn noctalia msg panel-toggle clipboard |
| `submap[panels],Z` | spawn noctalia msg panel-toggle launcher /emo |
| `submap[panels],Shift+Z` | spawn noctalia msg panel-toggle launcher /kao |
| `Mod+Alt+R` | submap resize |
| `submap[resize],Escape` | submap reset |
| `submap[resize],H` | window-modify-width-left -0.05 |
| `submap[resize],L` | window-modify-width-right 0.05 |
| `submap[resize],K` | window-modify-height-down -0.05 |
| `submap[resize],J` | window-modify-height-down 0.05 |
| `submap[resize],Y` | window-modify-primary-extent -0.05 |
| `submap[resize],O` | window-modify-primary-extent 0.05 |
| `submap[resize],U` | window-modify-secondary-extent -0.05 |
| `submap[resize],I` | window-modify-secondary-extent 0.05 |
| `Mod+Shift+S` | spawn noctalia msg screenshot-region |
| `Alt+Tab` | spawn noctalia msg window-switcher |
| `Alt+Space` | spawn noctalia msg panel-toggle launcher |
| `XF86AudioRaiseVolume` | spawn noctalia msg volume-up 2% |
| `XF86AudioLowerVolume` | spawn noctalia msg volume-down 2% |
| `XF86AudioMute` | spawn noctalia msg volume-mute |
| `XF86AudioPlay` | spawn noctalia msg media toggle |
| `XF86AudioNext` | spawn noctalia msg media next |
| `XF86AudioPrev` | spawn noctalia msg media previous |
| `XF86MonBrightnessUp` | spawn noctalia msg brightness-up |
| `XF86MonBrightnessDown` | spawn noctalia msg brightness-down |
| `Mod+WheelUp` | window-focus-left |
| `Mod+WheelDown` | window-focus-right |
| `Shift+Mod+WheelUp` | workspace-previous |
| `Shift+Mod+WheelDown` | workspace-next |
| `Ctrl+Mod+WheelUp` | window-move-to-workspace-previous |
| `Ctrl+Mod+WheelDown` | window-move-to-workspace-next |
| `Mod+Backspace` | window-clear-region |
| `Mod+Shift+Slash` | cheatsheet-toggle |
| `Mod+B` | spawn browser-open |
| `Mod+Space` | spawn noctalia msg panel-toggle launcher |
| `Mod+D` | spawn noctalia msg panel-toggle launcher |
| `Mod+Shift+D` | spawn noctalia msg panel-toggle launcher |
| `Mod+S` | spawn noctalia msg panel-toggle control-center |
| `Mod+Shift+V` | spawn noctalia msg panel-toggle clipboard |
| `Mod+N` | spawn noctalia msg notification-dnd-toggle |
| `Mod+Shift+N` | spawn noctalia msg notification-clear-active |
| `Mod+W` | spawn noctalia msg panel-toggle type3demo/wallpaper-carousel:keys |
| `Mod+Shift+W` | spawn noctalia msg wallpaper-random |
| `Mod+Alt+L` | spawn noctalia msg session lock |
| `Mod+Shift+E` | spawn noctalia msg panel-toggle session |
| `Mod+Shift+R` | spawn noctalia msg config-reload |
| `Mod+Tab` | spawn noctalia msg window-switcher |
| `Mod+Shift+T` | spawn terminal-opacity toggle |
| `Mod+Ctrl+L` | spawn qylock-picker |
| `Mod+Ctrl+M` | spawn teams-mic toggle |
| `Print` | spawn noctalia msg screenshot-region |
| `Ctrl+Print` | spawn noctalia msg screenshot-fullscreen |
| `Mod+Left` | window-focus-left |
| `Mod+Right` | window-focus-right |
| `Mod+Up` | window-focus-up |
| `Mod+Down` | window-focus-down |
| `Mod+Shift+H` | window-move-left |
| `Mod+Shift+J` | window-move-down |
| `Mod+Shift+K` | window-move-up |
| `Mod+Shift+L` | window-move-right |
| `Mod+Shift+Left` | window-move-left |
| `Mod+Shift+Down` | window-move-down |
| `Mod+Shift+Up` | window-move-up |
| `Mod+Shift+Right` | window-move-right |
| `Mod+Ctrl+Left` | output-focus-left |
| `Mod+Ctrl+Right` | output-focus-right |
| `Mod+Ctrl+Shift+Left` | column-move-to-output-left |
| `Mod+Ctrl+Shift+Right` | column-move-to-output-right |
| `Mod+Next` | workspace-next |
| `Mod+Prior` | workspace-previous |
| `Mod+Shift+Next` | column-move-to-workspace-next |
| `Mod+Shift+Prior` | column-move-to-workspace-previous |
| `Mod+Shift+1` | window-move-to-workspace 1 |
| `Mod+Shift+2` | window-move-to-workspace 2 |
| `Mod+Shift+3` | window-move-to-workspace 3 |
| `Mod+Shift+4` | window-move-to-workspace 4 |
| `Mod+Shift+5` | window-move-to-workspace 5 |
| `Mod+Shift+6` | window-move-to-workspace 6 |
| `Mod+Shift+7` | window-move-to-workspace 7 |
| `Mod+Shift+8` | window-move-to-workspace 8 |
| `Mod+Shift+9` | window-move-to-workspace 9 |
| `Mod+Shift+0` | window-move-to-workspace 10 |
| `Mod+Comma` | window-consume-right |
| `Mod+Period` | window-consume-or-expel-right |
| `Mod+F` | window-toggle-fullscreen |
| `Mod+M` | window-toggle-maximize |
| `Mod+Minus` | window-modify-primary-extent -0.05 |
| `Mod+Equal` | window-modify-primary-extent 0.05 |
| `Mod+T` | column-toggle-tabbed |
| `Mod+Grave` | scratchpad-toggle |
| `Mod+Shift+Grave` | scratchpad-focus-next |
| `Mod+Alt+D` | window-cycle-secondary-extent |
| `Mod+Alt+Shift+D` | window-cycle-secondary-extent-back |
| `Mod+Alt+Shift+R` | window-cycle-primary-extent-back |
| `Mod+Alt+T` | column-set-display tabbed |
| `Mod+Ctrl+Comma` | spawn noctalia msg settings-toggle |
| `Ctrl+Mod+N` | column-move-tab-next |
| `Alt+Mod+Semicolon` | window-swap-right |
| `Mod+Alt+Left` | window-set-region left |
| `Mod+Alt+Right` | window-set-region right |
| `Mod+Alt+Up` | window-set-region top |
| `Mod+Alt+Down` | window-set-region bottom |
| `Mod+Alt+Home` | window-set-region top_left |
| `Mod+Alt+End` | window-set-region bottom_left |
| `Mod+Alt+Prior` | window-set-region top_right |
| `Mod+Alt+Next` | window-set-region bottom_right |
| `XF86AudioMicMute` | spawn wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle |

## i3 (Super)

| Keys | Action |
| --- | --- |
| `Super+Return` | kitty |
| `Super+b` | ~/.local/bin/browser-open |
| `Super+e` | thunar |
| `Super+space` | rofi -show drun |
| `Super+d` | rofi -show drun |
| `Super+Shift+d` | dmenu-themed |
| `Super+s` | pavucontrol |
| `Super+Shift+v` | copyq toggle |
| `Super+n` | dunstctl set-paused toggle |
| `Super+Shift+n` | dunstctl close-all |
| `Super+Ctrl+n` | dunstctl history-pop |
| `Super+Shift+slash` | ~/.local/bin/keyhelp |
| `Super+q` | kill |
| `Super+f` | fullscreen toggle |
| `Super+m` | fullscreen toggle |
| `Super+v` | floating toggle |
| `Super+c` | move position center |
| `Super+Tab` | rofi -show window |
| `Super+o` | rofi -show window |
| `Super+h` | focus left |
| `Super+j` | focus down |
| `Super+k` | focus up |
| `Super+l` | focus right |
| `Super+Left` | focus left |
| `Super+Down` | focus down |
| `Super+Up` | focus up |
| `Super+Right` | focus right |
| `Super+Shift+h` | move left |
| `Super+Shift+j` | move down |
| `Super+Shift+k` | move up |
| `Super+Shift+l` | move right |
| `Super+Shift+Left` | move left |
| `Super+Shift+Down` | move down |
| `Super+Shift+Up` | move up |
| `Super+Shift+Right` | move right |
| `Super+Ctrl+Left` | focus output left |
| `Super+Ctrl+Right` | focus output right |
| `Super+Ctrl+Shift+Left` | move workspace to output left |
| `Super+Ctrl+Shift+Right` | move workspace to output right |
| `Super+comma` | focus parent |
| `Super+period` | focus child |
| `Super+t` | layout tabbed |
| `Super+Ctrl+t` | layout toggle split |
| `Super+Ctrl+s` | layout stacking |
| `Super+Ctrl+h` | split h |
| `Super+Ctrl+v` | split v |
| `h` | resize shrink width 10 px or 10 ppt |
| `j` | resize grow height 10 px or 10 ppt |
| `k` | resize shrink height 10 px or 10 ppt |
| `l` | resize grow width 10 px or 10 ppt |
| `Left` | resize shrink width 10 px or 10 ppt |
| `Down` | resize grow height 10 px or 10 ppt |
| `Up` | resize shrink height 10 px or 10 ppt |
| `Right` | resize grow width 10 px or 10 ppt |
| `Return` | mode "default" |
| `Escape` | mode "default" |
| `Super+r` | mode "default" |
| `Super+r` | mode "resize" |
| `Super+minus` | resize shrink width 5 ppt |
| `Super+equal` | resize grow width 5 ppt |
| `Super+1` | workspace number 1 |
| `Super+2` | workspace number 2 |
| `Super+3` | workspace number 3 |
| `Super+4` | workspace number 4 |
| `Super+5` | workspace number 5 |
| `Super+6` | workspace number 6 |
| `Super+7` | workspace number 7 |
| `Super+8` | workspace number 8 |
| `Super+9` | workspace number 9 |
| `Super+0` | workspace number 10 |
| `Super+Shift+1` | move container to workspace number 1 |
| `Super+Shift+2` | move container to workspace number 2 |
| `Super+Shift+3` | move container to workspace number 3 |
| `Super+Shift+4` | move container to workspace number 4 |
| `Super+Shift+5` | move container to workspace number 5 |
| `Super+Shift+6` | move container to workspace number 6 |
| `Super+Shift+7` | move container to workspace number 7 |
| `Super+Shift+8` | move container to workspace number 8 |
| `Super+Shift+9` | move container to workspace number 9 |
| `Super+Shift+0` | move container to workspace number 10 |
| `Super+Next` | workspace next |
| `Super+Prior` | workspace prev |
| `Super+Shift+Next` | move container to workspace next |
| `Super+Shift+Prior` | move container to workspace prev |
| `Super+Alt+l` | i3lock -c 001419 |
| `Super+Shift+e` | ~/.local/bin/powermenu |
| `Super+Shift+r` | reload |
| `Super+Shift+c` | restart |
| `Super+Shift+p` | xset dpms force off |
| `Super+Shift+t` | ~/.local/bin/terminal-opacity toggle |
| `Super+Ctrl+l` | ~/.local/bin/qylock-picker |
| `Super+w` | ~/.local/bin/wallpaper-select |
| `Super+Shift+w` | ~/.local/bin/wallpaper-set |
| `XF86AudioRaiseVolume` | pactl set-sink-volume @DEFAULT_SINK@ +5% |
| `XF86AudioLowerVolume` | pactl set-sink-volume @DEFAULT_SINK@ -5% |
| `XF86AudioMute` | pactl set-sink-mute @DEFAULT_SINK@ toggle |
| `Super+Ctrl+m` | teams-mic toggle |
| `XF86AudioMicMute` | pactl set-source-mute @DEFAULT_SOURCE@ toggle |
| `XF86MonBrightnessUp` | brightnessctl set +5% |
| `XF86MonBrightnessDown` | brightnessctl set 5%- |
| `XF86AudioPlay` | playerctl play-pause |
| `XF86AudioNext` | playerctl next |
| `XF86AudioPrev` | playerctl previous |
| `Print` | sh -c 'maim -s \| xclip -selection clipboard -t image/png' |
| `Ctrl+Print` | sh -c 'mkdir -p ~/Pictures/Screenshots && maim ~/Pictures/Screenshots/$(date +%Y%m%d-%H... |
| `Alt+Print` | sh -c 'maim -i "$(xdotool getactivewindow)" \| xclip -selection clipboard -t image/png' |
| `Super+Shift+s` | sh -c 'maim -s \| xclip -selection clipboard -t image/png' |

## tmux (prefix is Ctrl+a)

| Keys | Action |
| --- | --- |
| `prefix Ctrl+a` | send-prefix |
| `prefix |` | split-window -h -c "#{pane_current_path}" |
| `prefix -` | split-window -v -c "#{pane_current_path}" |
| `prefix c` | new-window -c "#{pane_current_path}" |
| `prefix h` | select-pane -L |
| `prefix j` | select-pane -D |
| `prefix k` | select-pane -U |
| `prefix l` | select-pane -R |
| `prefix H` | resize-pane -L 5 |
| `prefix J` | resize-pane -D 5 |
| `prefix K` | resize-pane -U 5 |
| `prefix L` | resize-pane -R 5 |
| `[copy-mode-vi] v` | send -X begin-selection |
| `[copy-mode-vi] y` | send -X copy-selection-and-cancel |
| `prefix ^` | last-window |
| `prefix f` | run-shell "tmux neww tmux-sessionizer" |
| `prefix Ctrl+f` | run-shell "tmux neww tmux-sessionizer" |
| `prefix r` | source-file ~/.config/tmux/tmux.conf \; display "reloaded" |
| `prefix N` | display-popup -E -w 45% -h 3 -b rounded -T " New session " "~/.config/tmux/sh... |
| `prefix W` | display-popup -E -w 45% -h 3 -b rounded -T " Rename session " "~/.config/tmux... |
| `prefix T` | display-popup -E -w 45% -h 3 -b rounded -T " Rename window " "~/.config/tmux/... |
| `prefix D` | display-popup -E -w 45% -h 3 -b rounded -T " Kill session " "~/.config/tmux/s... |
| `Alt+1` | select-window -t :1 |
| `Alt+2` | select-window -t :2 |
| `Alt+3` | select-window -t :3 |
| `Alt+4` | select-window -t :4 |
| `Alt+5` | select-window -t :5 |
| `Alt+6` | select-window -t :6 |
| `Alt+7` | select-window -t :7 |
| `Alt+8` | select-window -t :8 |
| `Alt+9` | select-window -t :9 |
| `Alt+h` | select-pane -L |
| `Alt+j` | select-pane -D |
| `Alt+k` | select-pane -U |
| `Alt+l` | select-pane -R |
| `prefix Space` | show-wk-menu-root |

## Neovim (with a description in the config)

| Keys | Action |
| --- | --- |
| `-` | Open parent directory |
| `<F5>` | CP: compile and run |
| `<F6>` | CP: test all cases |
| `Ctrl+a` | Select all |
| `Ctrl+c` | Escape |
| `Ctrl+d` | Half page down (centred) |
| `Ctrl+e` | Harpoon: menu |
| `Ctrl+f` | tmux-sessionizer |
| `Ctrl+k` | Signature help |
| `Ctrl+s` | Save |
| `Ctrl+u` | Half page up (centred) |
| `EscEsc` | Exit terminal mode |
| `J` | Join lines (cursor stays) |
| `J` | Move lines down |
| `K` | Move lines up |
| `N` | Previous match (centred) |
| `Space ?` | Find keybindings (key + description) |
| `Space Space ` | Find buffers |
| `Space X` | chmod +x this file |
| `Space a` | Harpoon: add file |
| `Space cm` | cargo check (errors to quickfix) |
| `Space f/` | Fuzzy find in buffer |
| `Space fb` | Find buffers |
| `Space fc` | Find git commits |
| `Space fd` | Find diagnostics |
| `Space ff` | Find files |
| `Space fg` | Find by grep |
| `Space fh` | Find help |
| `Space fk` | Find keybindings (key + description) |
| `Space fo` | Find recent files |
| `Space fr` | Find resume |
| `Space fs` | Find symbols |
| `Space fw` | Find word under cursor |
| `Space gP` | Git push |
| `Space gp` | Git pull --rebase |
| `Space gs` | Git status (fugitive) |
| `Space j` | Previous location |
| `Space k` | Next location |
| `Space p` | Paste over selection (keep register) |
| `Space rs` | Substitute word under cursor |
| `Space u` | Undo tree |
| `force` | Bold (type inside) |
| `force` | Bold selection |
| `force` | Bold word |
| `force` | Italic (type inside) |
| `force` | Italic selection |
| `force` | Italic word |
| `n` | CP  |
| `n` | Harpoon: file  |
| `n` | Next match (centred) |
| `x` | Save |
| `x` | Select all |

## VS Code

| Keys | Action |
| --- | --- |
| `ctrl+shift+a` | workbench.action.toggleActivityBarVisibility |
| `ctrl+shift+b` | workbench.action.toggleSidebarVisibility |
| `ctrl+shift+x` | workbench.view.extensions |
| `ctrl+b` | editor.action.insertSnippet |
| `ctrl+shift+e` | workbench.view.explorer |
| `ctrl+shift+e` | workbench.action.toggleSidebarVisibility |
| `ctrl+t` | workbench.action.terminal.toggleTerminal |
| `ctrl+alt+[` | editor.fold |
| `ctrl+alt+]` | editor.unfold |
| `ctrl+shift+alt+[` | editor.foldAll |
| `ctrl+shift+alt+]` | editor.unfoldAll |

## kitty

| Keys | Action |
| --- | --- |
| `ctrl+shift+equal` | change_font_size all +1.0 |
| `ctrl+shift+minus` | change_font_size all -1.0 |
| `ctrl+shift+backspace` | change_font_size all 0 |
| `ctrl+shift+u` | increase_background_opacity |
| `ctrl+shift+d` | decrease_background_opacity |

## ghostty

| Keys | Action |
| --- | --- |
| `ctrl+shift+equal` | increase_font_size:1 |
| `ctrl+shift+minus` | decrease_font_size:1 |
| `ctrl+shift+backspace` | reset_font_size |

## yazi

| Keys | Action |
| --- | --- |
| `c a` | Compress selected files |
| `c x` | Extract selected archives |
| `m s` | Show size |
| `m t` | Show modified time |
| `m p` | Show permissions |
| `m n` | Hide the column |

## zsh

| Keys | Action |
| --- | --- |
| `^L` | clear-screen |
| `^[[A` | history-beginning-search-backward |
| `^[[B` | history-beginning-search-forward |
| `^[[H` | beginning-of-line |
| `^[[F` | end-of-line |
| `^[[3~` | delete-char |
| `^[[1;5C` | forward-word |
| `^[[1;5D` | backward-word |
| `^[[1;3C` | forward-word |
| `^[[1;3D` | backward-word |
| `^H` | backward-kill-word |
| `^[[3;5~` | kill-word |

## Notes and workflows

| Keys | Action |
| --- | --- |
| `tmux prefix` | Ctrl+a |
| `tmux prefix Space` | which-key menu: every tmux action by letter |
| `yazi ?` | every yazi key (built in) |
| `F5 / <leader>pr (nvim, emacs)` | competitive programming: compile and run on <name>.in |
| `F6 / <leader>pt` | test all <name>[.N].in against .out |
| `F7 / <leader>pi` | open <name>.in / <name>.out |
| `<leader>pn / M-x cp-template` | insert the template |
| `nvim Ctrl+B / Ctrl+I (markdown)` | bold / italic: selection, word, or insert mode; again to remove |
| `nvim <leader>? / <leader>fk / :Keys` | search every nvim keybinding (Telescope) |
| `niri Mod+Shift+/` | hotkey overlay |
| `umbriel Mod+Shift+C` | cheatsheet |
