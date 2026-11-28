;;; init.el --- plain Emacs, modelled on tsoding's setup (rexim/dotfiles): stock keys, ido + smex, no Vim emulation  -*- lexical-binding: t; -*-
;; Packages come from MELPA and install themselves on the first start (needs internet once).

(setq custom-file (expand-file-name "custom.el" user-emacs-directory))
(require 'package)
(add-to-list 'package-archives '("melpa" . "https://melpa.org/packages/") t)
(package-initialize)

(defvar rc/refreshed nil)
(defun rc/require (&rest packages)
  "Install PACKAGES when missing; a failure (offline) is reported, not fatal."
  (dolist (p packages)
    (unless (package-installed-p p)
      (condition-case err
          (progn (unless rc/refreshed (setq rc/refreshed t) (package-refresh-contents))
                 (package-install p))
        (error (message "init: could not install %s: %s" p (error-message-string err)))))))

;;; Appearance
(defun rc/default-font ()
  (cond ((eq system-type 'windows-nt) "Maple Mono NF-12")
        (t "Maple Mono NF-14")))
(add-to-list 'default-frame-alist `(font . ,(rc/default-font)))

(when (fboundp 'tool-bar-mode) (tool-bar-mode 0))
(menu-bar-mode 0)
(when (fboundp 'scroll-bar-mode) (scroll-bar-mode 0))
(column-number-mode 1)
(show-paren-mode 1)
(global-display-line-numbers-mode 1)
(add-to-list 'custom-theme-load-path user-emacs-directory)
(load-theme 'ayu-mirage t)   ; ayu-mirage-theme.el next to this file
(add-to-list 'load-path user-emacs-directory)
(require 'cp nil t)      ; competitive programming: F5 run, F6 test, F7 input (cp.el + cp/ templates next to this file)

(setq-default inhibit-splash-screen t
              make-backup-files nil
              tab-width 4
              indent-tabs-mode nil
              compilation-scroll-output t
              visible-bell (eq system-type 'windows-nt))
(setq confirm-kill-emacs 'y-or-n-p
      auto-save-default nil
      create-lockfiles nil)
(windmove-default-keybindings)

;;; ido + smex
(rc/require 'smex 'ido-completing-read+)
(ido-mode 1)
(ido-everywhere 1)
(when (require 'ido-completing-read+ nil t) (ido-ubiquitous-mode 1))
(when (require 'smex nil t)
  (global-set-key (kbd "M-x") 'smex)
  (global-set-key (kbd "C-c C-c M-x") 'execute-extended-command))

;;; C (what you are learning): bsd style, 4 spaces
(setq-default c-basic-offset 4
              c-default-style '((java-mode . "java") (awk-mode . "awk") (other . "bsd")))
(add-hook 'c-mode-hook (lambda () (c-toggle-comment-style -1)))
;; C-c c in a C file pre-fills: compile, then run (Windows needs the .exe name)
(defun rc/c-compile-command ()
  (when buffer-file-name
    (let* ((src (file-name-nondirectory buffer-file-name))
           (base (file-name-sans-extension src))
           (exe (if (eq system-type 'windows-nt) (concat base ".exe") base)))
      (setq-local compile-command
                  (format "clang -Wall -Wextra -g %s -o %s && %s%s" src exe
                          (if (eq system-type 'windows-nt) ".\\" "./") exe)))))
(add-hook 'c-mode-hook 'rc/c-compile-command)

;;; Whitespace: strip trailing on save (nothing drawn; add (whitespace-mode 1) to show it)
(defun rc/set-up-whitespace-handling ()
  (add-to-list 'write-file-functions 'delete-trailing-whitespace))
(dolist (h '(c-mode-hook c++-mode-hook python-mode-hook rust-mode-hook go-mode-hook lua-mode-hook
             markdown-mode-hook yaml-mode-hook asm-mode-hook emacs-lisp-mode-hook))
  (add-hook h 'rc/set-up-whitespace-handling))

;;; Build and run: M-x compile, with ANSI colours in the output
(require 'ansi-color)
(defun rc/colorize-compilation-buffer ()
  (let ((inhibit-read-only t))
    (ansi-color-apply-on-region compilation-filter-start (point))))
(add-hook 'compilation-filter-hook 'rc/colorize-compilation-buffer)
(global-set-key (kbd "C-c c") 'compile)
(global-set-key (kbd "C-c r") 'recompile)

;;; Packages that need no configuration
(rc/require 'markdown-mode 'yaml-mode 'toml-mode 'lua-mode 'rust-mode 'go-mode 'cmake-mode
            'dockerfile-mode 'powershell 'nix-mode)
(add-to-list 'auto-mode-alist '("\\.ps1\\'" . powershell-mode))
(add-to-list 'auto-mode-alist '("\\.psm1\\'" . powershell-mode))
(add-hook 'markdown-mode-hook (lambda () (toggle-word-wrap 1)))

;;; magit
(rc/require 'magit)
(global-set-key (kbd "C-c m s") 'magit-status)
(global-set-key (kbd "C-c m l") 'magit-log)

;;; multiple cursors
(rc/require 'multiple-cursors)
(global-set-key (kbd "C-S-c C-S-c") 'mc/edit-lines)
(global-set-key (kbd "C->")         'mc/mark-next-like-this)
(global-set-key (kbd "C-<")         'mc/mark-previous-like-this)
(global-set-key (kbd "C-c C-<")     'mc/mark-all-like-this)
(global-set-key (kbd "C-\"")        'mc/skip-to-next-like-this)
(global-set-key (kbd "C-:")         'mc/skip-to-previous-like-this)

;;; move text: M-p / M-n move the line or region
(rc/require 'move-text)
(global-set-key (kbd "M-p") 'move-text-up)
(global-set-key (kbd "M-n") 'move-text-down)

;;; completion and snippets
(rc/require 'company 'yasnippet)
(when (require 'company nil t) (global-company-mode))
(when (require 'yasnippet nil t) (yas-global-mode 1))

;;; dired
(require 'dired-x)
(setq dired-omit-files (concat dired-omit-files "\\|^\\..+$")
      dired-listing-switches "-alh"
      dired-mouse-drag-files t)
(setq-default dired-dwim-target t)

;;; small helpers
(defun rc/duplicate-line ()
  "Duplicate the current line."
  (interactive)
  (let ((column (- (point) (line-beginning-position)))
        (line (let ((s (thing-at-point 'line t))) (if s (string-remove-suffix "\n" s) ""))))
    (move-end-of-line 1)
    (newline)
    (insert line)
    (move-beginning-of-line 1)
    (forward-char column)))
(global-set-key (kbd "C-,") 'rc/duplicate-line)
(global-set-key (kbd "C-x C-g") 'find-file-at-point)
(global-set-key (kbd "C-c i m") 'imenu)

(defun rc/rgrep-selected (beg end)
  "rgrep the selected text in the current directory."
  (interactive (if (use-region-p) (list (region-beginning) (region-end)) (list (point-min) (point-min))))
  (rgrep (buffer-substring-no-properties beg end) "*" default-directory))
(global-set-key (kbd "C-x p s") 'rc/rgrep-selected)

;;; Key cheat sheet: C-c ? or F12 (C-h b lists every binding of the current modes)
(defconst rc/keys-text
  "KEYS  (C = Ctrl, M = Alt, S = Shift)   q closes this window

FILES AND BUFFERS
  C-x C-f      open a file or folder (a new name creates it; Tab completes)
  C-x C-s      save
  C-x b        switch buffer
  C-x k        close this buffer
  C-x C-c      quit Emacs
  C-x C-g      open the file name under the cursor

WINDOWS
  C-x 3 / 2    split left-right / top-bottom
  C-x o        jump to the other window
  S-<arrow>    move to the window in that direction
  C-x 0 / 1    close this window / all others

EDITING
  C-Space      start selecting (then move)
  C-w / M-w    cut / copy the selection
  C-y          paste
  C-/          undo
  C-s / C-r    search forward / backward (again = next)
  C-,          duplicate the line
  M-p / M-n    move the line or selection up / down
  C->  C-<     add a cursor on the next / previous match
  C-c C-<      cursor on every match
  C-S-c C-S-c  one cursor per selected line

RUN COMMANDS
  M-x          run any command by name (smex)
  C-g          cancel whatever is happening

BUILD AND RUN
  C-c c        compile (C files: compile and run)
  C-c r        recompile

SEARCH AND GIT
  C-x p s      grep the selected text in this folder
  C-c i m      jump to a function (imenu)
  C-c m s      git status (magit): s stage, u unstage, c c commit, P p push, q quit
  C-c m l      git log

DIRED (folder view)
  Enter  open     ^  up     +  new folder
  R  rename       C  copy   D  delete (asks)

HELP
  C-h k KEY    what a key does     C-h f  describe a command
  C-h b        every key active in this buffer     C-c ? / F12  this sheet
")
(defun rc/keys ()
  "Show the key cheat sheet."
  (interactive)
  (let ((buf (get-buffer-create "*Keys*")))
    (with-current-buffer buf
      (let ((inhibit-read-only t))
        (erase-buffer)
        (insert rc/keys-text)
        (goto-char (point-min)))
      (special-mode))
    (pop-to-buffer buf)))
(global-set-key (kbd "C-c ?") 'rc/keys)
(global-set-key (kbd "<f12>") 'rc/keys)

(load custom-file t)
;;; init.el ends here
