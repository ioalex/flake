;;; init.el --- Entry point -*- lexical-binding: t; -*-

;;; Bootstrap straight.el
;;; git-based, commit-pinned package manager -- fully auditable, no opaque
;;; binary archive downloads like package.el/MELPA. Pin straight.el itself
;;; to a specific commit for full reproducibility once you're happy with it
;;; (see `straight-repository-branch` / lockfiles: `M-x straight-freeze-versions`).
;;;
;;; straight-base-dir controls where the "straight/" tree (package repos,
;;; builds, caches -- the actual "installed packages" data) lives. Point it
;;; at the XDG data dir set in early-init.el rather than the default of
;;; `user-emacs-directory`, so it ends up in ~/.local/share/emacs/straight/
;;; instead of mixed in with the git-tracked config.

(setq straight-base-dir my/xdg-data-dir)

(defvar bootstrap-version)
(let ((bootstrap-file
       (expand-file-name "straight/repos/straight.el/bootstrap.el" straight-base-dir))
      (bootstrap-version 7))
  (unless (file-exists-p bootstrap-file)
    (with-current-buffer
        (url-retrieve-synchronously
         "https://raw.githubusercontent.com/radian-software/straight.el/develop/install.el"
         'silent 'inhibit-cookies)
      (goto-char (point-max))
      (eval-print-last-sexp)))
  (load bootstrap-file nil 'nomessage))

;; use-package integration: straight.el becomes the default :ensure backend,
;; so `(use-package foo)` alone is enough to pull it in -- no `:straight t`
;; boilerplate needed on every declaration.
(straight-use-package 'use-package)
(setq straight-use-package-by-default t)
(setq use-package-always-defer nil) ; set t later once you're tuning startup time

;;; Module path

(add-to-list 'load-path (expand-file-name "lisp" user-emacs-directory))

;;; Custom-file: keep M-x customize output out of this file / out of git noise

(setq custom-file (expand-file-name "custom.el" user-emacs-directory))
(when (file-exists-p custom-file)
  (load custom-file 'noerror 'nomessage))

;;; Load modules, in dependency order.
;;; Each module is self-contained and require'd, mirroring a `dot.*`-style
;;; namespace: enable/disable a whole concern by commenting one line here.

(require 'core)         ; sane defaults, no-littering, backups/autosave hygiene
(require 'ui)           ; theme, modeline, minimal chrome, terminal cursor shape
(require 'clipboard)    ; OSC52 system clipboard bridge (terminal-only setup)
(require 'evil-config)  ; evil + evil-collection + surround + commentary
(require 'completion)   ; vertico/orderless/consult/marginalia/corfu
(require 'editing)      ; which-key, general.el leader keys, undo-fu
(require 'project-config) ; project.el, magit
(require 'lsp-config)   ; eglot, treesit
(require 'org-config)   ; org-mode baseline

(provide 'init)
;;; init.el ends here
