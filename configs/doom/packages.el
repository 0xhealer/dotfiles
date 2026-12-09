;; -*- no-byte-compile: t; -*-
;; Extra packages go here, for example: (package! some-package)
;; Run `doom sync` afterwards. The Ayu Mirage and Kanagawa Wave themes and the cp commands come from the dotfiles repo (see config.el).

;; J/K move the selected lines (Neovim: visual J/K)
(package! move-text)

;; evil-snipe takes over `s`; the Neovim config uses ss/sv/sh/sj/sk/sl for splits and windows
(package! evil-snipe :disable t)
