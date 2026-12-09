;;; init.el -*- lexical-binding: t; -*-
;; Doom Emacs modules. Run `doom sync` after changing this file; `doom doctor` shows what is missing.
;; Press SPC (leader) and wait: which-key lists every command. SPC SPC finds a file in the project.

;; UTF-8 everywhere, also in the `doom` command-line tool (sync, install), which reads this file but not Doom's own
;; UTF-8 setup. On Windows it otherwise uses the ANSI code page and stops to ask "Select coding system" when it writes
;; a file with other characters.
(set-language-environment "UTF-8")
(prefer-coding-system 'utf-8)

(doom! :input

       :completion
       company           ; auto-complete
       vertico           ; fuzzy M-x, buffers, files

       :ui
       doom              ; look
       dashboard
       hl-todo
       indent-guides
       modeline
       nav-flash
       ophints
       (popup +defaults)
       (treemacs +lsp)   ; SPC o p: project tree
       vc-gutter
       workspaces        ; SPC TAB: tab-like workspaces
       zen               ; SPC t z: writing mode

       :editor
       (evil +everywhere) ; Vim keys, same muscle memory as Neovim
       file-templates
       fold
       (format +onsave)  ; format on save (SPC c f by hand)
       snippets
       word-wrap

       :emacs
       (dired +icons)
       electric
       undo              ; vundo: SPC u
       vc

       :term
       vterm             ; SPC o t: terminal (fish)

       :checkers
       syntax            ; flycheck

       :tools
       (eval +overlay)
       (lookup +docsets) ; gd, K
       (lsp +eglot)      ; built-in eglot, no extra server manager
       magit             ; SPC g g
       make
       tmux

       :lang
       (cc +lsp)         ; C, C++ (clangd)
       emacs-lisp
       (go +lsp)
       (javascript +lsp)
       json
       lua
       (markdown +grip)
       (org +pretty)
       (python +lsp)
       (rust +lsp)
       (sh +lsp)
       yaml

       :config
       (default +bindings +smartparens))
