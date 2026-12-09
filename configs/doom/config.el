;;; config.el -*- lexical-binding: t; -*-
;; Doom Emacs user config, set up to feel like configs/nvim: same leader (SPC), same options, same moves.
;; Cheat sheet: SPC h t (Doom tutorial), SPC h k KEY (what a key does), SPC : (M-x), `docs/EMACS.md` in the repo.

;; Emacs on Windows takes %APPDATA% as "~", so the shared folders are found from %USERPROFILE% there: the same
;; ~/workspace and ~/.config/theme that Neovim and the shells use
(defconst my/home (if (featurep :system 'windows) (file-name-as-directory (getenv "USERPROFILE")) "~/"))

;;; Look: the theme `theme` picked (Ayu Mirage by default, Kanagawa Wave with `theme kanagawa`), Maple Mono NF, transparent.
;; Both themes live in themes/; `theme` writes ~/.config/theme/mode, read once at startup (restart Emacs after switching).
(defun my/theme-mode ()
  (let ((f (expand-file-name ".config/theme/mode" my/home)))
    (if (file-readable-p f)
        (string-trim (with-temp-buffer (insert-file-contents f) (buffer-string)))
      "ayu-mirage")))
(setq doom-theme (if (equal (my/theme-mode) "kanagawa") 'kanagawa 'ayu-mirage))
(setq doom-font (font-spec :family "Maple Mono NF" :size 15))
(setq display-line-numbers-type 'relative)

;; Opaque/transparent background. Linux (Emacs 29+, GTK/Wayland/X11) uses alpha-background, Windows uses alpha.
(defvar my/alpha-on 90 "Opacity in percent when transparency is on.")
(defconst my/alpha-param (if (featurep :system 'windows) 'alpha 'alpha-background))
(defun my/alpha-set (value)
  (set-frame-parameter nil my/alpha-param value)
  (setf (alist-get my/alpha-param default-frame-alist) value))
(defun my/transparency-toggle ()
  "Switch between a transparent and an opaque background (same as <leader>zt in Neovim)."
  (interactive)
  (my/alpha-set (if (eql (frame-parameter nil my/alpha-param) 100) my/alpha-on 100)))
(add-to-list 'default-frame-alist (cons my/alpha-param my/alpha-on))

;;; Options (settings.lua): 2-space indent, scrolloff 10, no swap/backup files, wrap off, relative numbers
(setq-default tab-width 2
              indent-tabs-mode nil
              standard-indent 2
              evil-shift-width 2
              truncate-lines t)
(setq scroll-margin 10
      scroll-conservatively 101
      make-backup-files nil
      create-lockfiles nil
      auto-save-default nil
      evil-want-fine-undo t
      evil-ex-search-case 'smart
      evil-split-window-below t
      evil-vsplit-window-right t)

;; Strip trailing whitespace on save, except in Markdown (two spaces are a line break) and diffs
(add-hook! 'before-save-hook
  (unless (derived-mode-p 'markdown-mode 'diff-mode 'git-commit-mode)
    (delete-trailing-whitespace)))

;;; Prime's moves (prime.lua): centred scrolling and search, J keeps the cursor, selected lines move with J/K
(defun my/recenter (&rest _) (recenter))
(advice-add 'evil-scroll-down :after #'my/recenter)
(advice-add 'evil-scroll-up :after #'my/recenter)
(advice-add 'evil-ex-search-next :after #'my/recenter)
(advice-add 'evil-ex-search-previous :after #'my/recenter)

(evil-define-command my/join-keep-cursor ()
  "Join the next line, cursor stays (nvim: mzJ`z)."
  (save-excursion (evil-join (line-beginning-position) (line-end-position 2))))

(evil-define-command my/delete-char-void ()
  "Delete the character under the cursor without touching the register (nvim: \"_x)."
  (evil-delete-char (point) (min (1+ (point)) (line-end-position)) 'exclusive ?_))

(defun my/substitute-word ()
  "Start :%s on the word under the cursor (nvim: <leader>rs)."
  (interactive)
  (let ((w (thing-at-point 'symbol t)))
    (when w (evil-ex (format "%%s/\\<%s\\>/%s/gI" w w)))))

(defun my/chmod-x ()
  "chmod +x the current file (nvim: <leader>X)."
  (interactive)
  (when buffer-file-name
    (set-file-modes buffer-file-name (logior (file-modes buffer-file-name) #o111))
    (message "chmod +x %s" buffer-file-name)))

(map! :n "J" #'my/join-keep-cursor
      :n "x" #'my/delete-char-void
      :v "J" #'move-text-down
      :v "K" #'move-text-up
      ;; keymaps.lua: save and select all
      :nvi "C-s" #'save-buffer
      :nvi "C-a" #'mark-whole-buffer
      ;; buffers and windows: S-h / S-l, ss / sv / sh / sj / sk / sl (evil-snipe is disabled in packages.el)
      :n "H" #'previous-buffer
      :n "L" #'next-buffer
      :n "ss" #'evil-window-split
      :n "sv" #'evil-window-vsplit
      :n "sh" #'evil-window-left
      :n "sj" #'evil-window-down
      :n "sk" #'evil-window-up
      :n "sl" #'evil-window-right
      :n "te" #'+workspace/new
      ;; harpoon: C-e opens the bookmark list, SPC a adds the file
      :n "C-e" #'consult-bookmark)

;;; Leader keys (Doom's own groups stay: f file, b buffer, g git, c code, w window, p project, s search, o open)
(map! :leader
      :desc "Explorer"            "e" #'+treemacs/toggle
      :desc "Terminal"            "T" #'my/terminal
      :desc "Save all"            "W" #'evil-write-all
      :desc "Undo tree"           "u" #'vundo
      :desc "Bookmark file"       "a" #'bookmark-set
      :desc "chmod +x"            "X" #'my/chmod-x
      ;; Doom binds SPC x to the scratch buffer (a command, not a prefix), so "x x" alone fails with "starts with
      ;; non-prefix key x". :prefix-map turns SPC x into the diagnostics menu, as <leader>x in Neovim; the scratch
      ;; buffer stays on Doom's SPC b x.
      (:prefix-map ("x" . "diagnostics")
       :desc "Diagnostics list"    "x" #'flycheck-list-errors
       :desc "Next diagnostic"     "n" #'flycheck-next-error
       :desc "Previous diagnostic" "p" #'flycheck-previous-error)
      :desc "Substitute word"     "r s" #'my/substitute-word
      :desc "Zen mode"            "z z" #'+zen/toggle
      :desc "Transparency"        "z t" #'my/transparency-toggle
      :desc "Transparency"        "t T" #'my/transparency-toggle)

;;; Tools
(defun my/terminal ()
  "vterm where the vterm module is on (Linux); eshell on Windows, where init.el leaves vterm out."
  (interactive)
  (if (fboundp '+vterm/toggle) (call-interactively #'+vterm/toggle) (eshell)))

(setq org-directory (expand-file-name "workspace/orgmode/" my/home))
(setq projectile-project-search-path (list (expand-file-name "workspace/github" my/home)))
;; Fish in the terminal; shell-file-name stays POSIX because Doom and Emacs expect that
(setq vterm-shell (or (executable-find "fish") (getenv "SHELL")))

;;; Competitive programming (cp.lua): F5 run, F6 test against the cases, F7 edit input
(load! "cp")
(setq cp-template-dir (expand-file-name "cp" doom-user-dir)
      cp-build-dir (expand-file-name "cp-build" doom-cache-dir))
