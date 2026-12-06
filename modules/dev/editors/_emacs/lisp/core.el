;;; core.el --- Sane defaults -*- lexical-binding: t; -*-

;;; Encoding

(set-default-coding-systems 'utf-8)
(prefer-coding-system 'utf-8)

;;; Keep the filesystem tidy: no scattered #foo# / foo~ / auto-save files
;;; next to the files you're editing. This is the single highest-value
;;; "stop littering my repo" fix.
;;;
;;; no-littering's own var/etc dirs default to living under
;;; `user-emacs-directory` (now ~/.config/emacs). Override them to the XDG
;;; data dir instead -- auto-save files, backups, and other per-package
;;; state are generated data, not config, so they belong in
;;; ~/.local/share/emacs, not mixed into the git-tracked directory. This
;;; must be `setq` *before* no-littering loads (it respects a pre-existing
;;; value rather than clobbering it), hence placed immediately above the
;;; use-package form rather than inside its :config section.

(setq no-littering-var-directory (expand-file-name "var/" my/xdg-data-dir)
      no-littering-etc-directory (expand-file-name "etc/" my/xdg-data-dir))

(use-package no-littering
  :demand t
  :config
  ;; Redirect var/etc files (auto-save, backups, etc) into no-littering's dirs
  (setq auto-save-file-name-transforms
        `((".*" ,(no-littering-expand-var-file-name "auto-save/") t)))
  (setq backup-directory-alist
        `((".*" . ,(no-littering-expand-var-file-name "backup/")))))

;;; Backups: keep them, but versioned and out of the way (see no-littering above)

(setq backup-by-copying t
      version-control t
      delete-old-versions t
      kept-new-versions 10
      kept-old-versions 4)

;;; Editing defaults

(setq-default indent-tabs-mode nil
              tab-width 4
              fill-column 100)

(setq sentence-end-double-space nil
      require-final-newline t
      confirm-kill-emacs 'y-or-n-p
      use-short-answers t          ; y/n instead of yes/no (Emacs 28+)
      ring-bell-function 'ignore
      create-lockfiles nil)        ; skip .#foo lockfiles -- fine for solo/single-host use

;; Delete trailing whitespace on save, but only in prog-mode -- don't
;; surprise-mangle prose/markdown files with meaningful trailing space.
(add-hook 'prog-mode-hook
          (lambda ()
            (add-hook 'before-save-hook #'delete-trailing-whitespace nil t)))

;;; Files: auto-revert buffers when the underlying file changes on disk
;;; (e.g. after `git checkout`, or edits from Neovim on another TTY).

(global-auto-revert-mode 1)
(setq global-auto-revert-non-file-buffers t
      auto-revert-verbose nil)

;;; History: remember minibuffer history and recent files across restarts

(use-package savehist
  :straight nil ; built-in
  :demand t
  :config
  (savehist-mode 1))

(use-package recentf
  :straight nil
  :demand t
  :config
  (setq recentf-max-saved-items 200)
  (recentf-mode 1))

(use-package saveplace
  :straight nil
  :demand t
  :config
  (save-place-mode 1))

;;; Scrolling: match terminal-editor feel instead of Emacs' default half-page jumps

(setq scroll-margin 4
      scroll-conservatively 101
      scroll-preserve-screen-position t
      fast-but-imprecise-scrolling t)

;;; Large files: don't choke on them

(setq large-file-warning-threshold (* 50 1024 1024))
(global-so-long-mode 1) ; degrade gracefully on minified/very-long-line files

;;; Terminal mouse support: off by default in `emacs -nw`. foot reports
;;; mouse events over the standard xterm mouse protocol, so this is enough
;;; to get click-to-move-point and wheel-scroll working without a GUI frame.

(unless (display-graphic-p)
  (xterm-mouse-mode 1)
  (setq mouse-wheel-follow-mouse t))

(provide 'core)
;;; core.el ends here
