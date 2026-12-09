;;; cp.el --- competitive programming: compile, run on <name>.in, judge against <name>.out  -*- lexical-binding: t; -*-
;; Same keys and behaviour as the Neovim setup (configs/nvim/lua/cp.lua).
;;   F5  cp-run       compile + run, stdin from <name>.in when it exists
;;   F6  cp-test      run every <name>[.N].in and compare with the matching .out (AC / WA / RE / TLE)
;;   F7  cp-input     open <name>.in and <name>.out beside the code
;;   M-x cp-template  fill an empty buffer with the template (automatic for new files under cp/, contest/, codeforces/ ...)
(require 'cl-lib)

(defvar cp-timeout 5 "Seconds before a run counts as TLE.")
(defvar cp-template-dir (expand-file-name "cp" user-emacs-directory))
(defvar cp-auto-dirs '("cp" "contest" "contests" "codeforces" "atcoder" "cses" "leetcode" "kattis" "codechef"))
(defvar cp-build-dir (expand-file-name "cp-build" user-emacs-directory))

(defun cp--exe (stem)
  (make-directory cp-build-dir t)
  (expand-file-name (if (eq system-type 'windows-nt) (concat stem ".exe") stem) cp-build-dir))

(defun cp--plan (file)
  "Return (COMPILE-ARGV . RUN-ARGV) for FILE, or signal a user error."
  (let* ((ext (file-name-extension file))
         (stem (file-name-sans-extension (file-name-nondirectory file)))
         (exe (cp--exe stem))
         (san (unless (eq system-type 'windows-nt) '("-fsanitize=address,undefined"))))
    (cond
     ((equal ext "cpp")
      (let ((cc (or (executable-find "g++") (executable-find "clang++") (user-error "no g++ or clang++ on PATH"))))
        (cons `(,cc "-std=c++20" "-O2" "-Wall" "-Wextra" "-Wshadow" "-DLOCAL" ,file "-o" ,exe ,@san) (list exe))))
     ((equal ext "c")
      (let ((cc (or (executable-find "gcc") (executable-find "clang") (user-error "no gcc or clang on PATH"))))
        (cons `(,cc "-std=c17" "-O2" "-Wall" "-Wextra" "-DLOCAL" ,file "-o" ,exe ,@san) (list exe))))
     ((equal ext "rs") (cons `("rustc" "--edition" "2021" "-O" ,file "-o" ,exe) (list exe)))
     ((equal ext "py") (cons nil (list (or (executable-find "python3") (executable-find "python") "python") file)))
     ((equal ext "go") (cons nil (list "go" "run" file)))
     (t (user-error "cp: .%s is not set up" ext)))))

(defun cp--call (argv infile)
  "Run ARGV with stdin from INFILE (or nothing). Return (CODE OUT ERR MS TLE)."
  (let* ((errf (make-temp-file "cp-err"))
         (t0 (float-time))
         (tle nil) (code nil) out)
    (with-temp-buffer
      (let ((proc (make-process
                   :name "cp" :buffer (current-buffer) :noquery t :connection-type 'pipe
                   :stderr errf :command argv :sentinel #'ignore)))
        (when (and infile (file-exists-p infile))
          (process-send-string proc (with-temp-buffer (insert-file-contents-literally infile) (buffer-string))))
        (process-send-eof proc)
        (while (and (process-live-p proc) (< (- (float-time) t0) cp-timeout))
          (accept-process-output proc 0.05))
        (when (process-live-p proc) (setq tle t) (delete-process proc))
        (setq code (if tle 124 (process-exit-status proc))
              out (buffer-string))))
    (prog1 (list code out (with-temp-buffer (insert-file-contents errf) (buffer-string))
                 (round (* 1000 (- (float-time) t0))) tle)
      (delete-file errf))))

(defun cp--show (text)
  (let ((buf (get-buffer-create "*cp*")))
    (with-current-buffer buf
      (let ((inhibit-read-only t)) (erase-buffer) (insert text) (goto-char (point-min)))
      (special-mode))
    (display-buffer buf '(display-buffer-below-selected (window-height . 14)))))

(defun cp--prepare ()
  "Save, compile. Return (PLAN . FILE) or nil after showing the compile error."
  (unless buffer-file-name (user-error "cp: save the file first"))
  (save-buffer)
  (let* ((file buffer-file-name) (plan (cp--plan file)))
    (if (null (car plan))
        (cons plan file)
      (let* ((errf (make-temp-file "cp-cc"))
             (code (apply #'call-process (caar plan) nil (list nil errf) nil (cdar plan)))
             (msg (with-temp-buffer (insert-file-contents errf) (buffer-string))))
        (delete-file errf)
        (if (zerop code)
            (cons plan file)
          (cp--show (concat "--- compile error ---\n" msg))
          nil)))))

(defun cp--tokens (s) (split-string s "[ \t\r\n]+" t))

(defun cp-run ()
  (interactive)
  (let ((p (cp--prepare)))
    (when p
      (let* ((file (cdr p))
             (r (cp--call (cdr (car p)) (concat (file-name-sans-extension file) ".in"))))
        (cp--show (format "--- %s | exit %d | %d ms ---\n%s%s"
                          (cond ((nth 4 r) "TLE") ((zerop (nth 0 r)) "ran") (t "RE")) (nth 0 r) (nth 3 r)
                          (nth 1 r)
                          (if (string-empty-p (nth 2 r)) "" (concat "--- stderr ---\n" (nth 2 r)))))))))

(defun cp--cases (file)
  (let ((base (file-name-sans-extension file)))
    (sort (delete-dups (append (and (file-exists-p (concat base ".in")) (list (concat base ".in")))
                               (file-expand-wildcards (concat base ".*.in") t)))
          #'string<)))

(defun cp-test ()
  (interactive)
  (let ((p (cp--prepare)))
    (when p
      (let ((cases (cp--cases (cdr p))) (pass 0) lines)
        (if (null cases)
            (message "cp: no <name>.in files next to the source (use F7)")
          (dolist (inf cases)
            (let* ((outf (concat (file-name-sans-extension inf) ".out"))
                   (exp (and (file-exists-p outf) (with-temp-buffer (insert-file-contents outf) (buffer-string))))
                   (r (cp--call (cdr (car p)) inf))
                   (verdict (cond ((nth 4 r) "TLE") ((/= 0 (nth 0 r)) "RE") ((null exp) "RAN (no .out)")
                                  ((equal (cp--tokens exp) (cp--tokens (nth 1 r))) (cl-incf pass) "AC") (t "WA"))))
              (push (format "%-14s %-5s %d ms" (file-name-nondirectory inf) verdict (nth 3 r)) lines)
              (when (equal verdict "WA")
                (push (format "  expected: %s" (mapconcat #'identity (seq-take (cp--tokens exp) 12) " ")) lines)
                (push (format "  got:      %s" (mapconcat #'identity (seq-take (cp--tokens (nth 1 r)) 12) " ")) lines))))
          (cp--show (format "--- %d/%d passed ---\n%s\n" pass (length cases) (mapconcat #'identity (nreverse lines) "\n"))))))))

(defun cp-input ()
  (interactive)
  (unless buffer-file-name (user-error "cp: save the file first"))
  (let ((base (file-name-sans-extension buffer-file-name)))
    (delete-other-windows)
    (find-file-other-window (concat base ".in"))
    (split-window-below)
    (other-window 1)
    (find-file (concat base ".out"))
    (other-window -2)))

(defun cp-template ()
  (interactive)
  (let ((tpl (expand-file-name (concat "template." (or (file-name-extension (or buffer-file-name "")) "cpp")) cp-template-dir)))
    (unless (file-exists-p tpl) (user-error "cp: no template %s" tpl))
    (erase-buffer)
    (insert-file-contents tpl)
    (goto-char (point-min))
    (when (re-search-forward "^void solve() {\n *" nil t) (goto-char (match-end 0)))))

(defun cp--maybe-template ()
  (when (and buffer-file-name (= (buffer-size) 0)
             (cl-some (lambda (d) (string-match-p (format "/%s/" d) (downcase buffer-file-name))) cp-auto-dirs))
    (cp-template)))
(dolist (h '(c++-mode-hook python-mode-hook rust-mode-hook rustic-mode-hook)) (add-hook h #'cp--maybe-template))

(dolist (m (list c-mode-map c++-mode-map))
  (define-key m (kbd "<f5>") #'cp-run)
  (define-key m (kbd "<f6>") #'cp-test)
  (define-key m (kbd "<f7>") #'cp-input))
(global-set-key (kbd "<f5>") #'cp-run)
(global-set-key (kbd "<f6>") #'cp-test)
(global-set-key (kbd "<f7>") #'cp-input)

(provide 'cp)
;;; cp.el ends here
