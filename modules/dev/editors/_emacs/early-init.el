;;; early-init.el --- Runs before init.el, before package/UI init -*- lexical-binding: t; -*-

;; Emacs 27+ loads this before init.el and before the UI is initialized.
;; Keep this file focused on startup performance and disabling UI chrome
;; before it ever gets a chance to render (avoids flash-of-unstyled-frame).

;;; XDG layout: separate git-tracked config from generated package/build
;;; data, matching the pattern used elsewhere in your dotfiles.
;;;
;;;   ~/.config/emacs/       <- init.el, early-init.el, lisp/*.el (this repo, git-tracked)
;;;   ~/.local/share/emacs/  <- straight.el package repos/builds, no-littering
;;;                             var/etc, eln-cache (generated, not git-tracked)
;;;
;;; Emacs 27+ *will* auto-use ~/.config/emacs as `user-emacs-directory`
;;; instead of ~/.emacs.d, but only if that directory already exists at the
;;; moment Emacs starts -- which makes behaviour depend on ordering/timing
;;; across atlas/boreas/mbp. Set both explicitly here instead, so it's
;;; deterministic regardless of what currently exists on disk.

(defvar my/xdg-data-dir
  (expand-file-name "emacs/" (or (getenv "XDG_DATA_HOME") "~/.local/share/"))
  "Where generated package/build data lives -- everything straight.el
installs, no-littering's var/etc trees, and the native-comp cache. Not
git-tracked; safe to delete and let Emacs regenerate on next start.")

(setq user-emacs-directory
      (expand-file-name "emacs/" (or (getenv "XDG_CONFIG_HOME") "~/.config/")))

;; Native-comp .eln cache is generated data, not config -- keep it out of
;; user-emacs-directory. Must be redirected before any native compilation
;; happens, hence early-init.el rather than init.el.
(when (fboundp 'startup-redirect-eln-cache)
  (startup-redirect-eln-cache (expand-file-name "eln-cache/" my/xdg-data-dir)))

;;; Performance: raise GC threshold during startup, restore after.

(defvar my/gc-cons-threshold (* 64 1024 1024)) ; 64MB steady-state
(setq gc-cons-threshold most-positive-fixnum   ; don't GC during startup
      gc-cons-percentage 0.6)

(add-hook 'emacs-startup-hook
          (lambda ()
            (setq gc-cons-threshold my/gc-cons-threshold
                  gc-cons-percentage 0.1)))

;; Also avoid GC pauses while the minibuffer is active (e.g. during vertico/consult).
(defun my/minibuffer-gc-setup ()
  (setq gc-cons-threshold most-positive-fixnum))
(defun my/minibuffer-gc-teardown ()
  (setq gc-cons-threshold my/gc-cons-threshold))
(add-hook 'minibuffer-setup-hook #'my/minibuffer-gc-setup)
(add-hook 'minibuffer-exit-hook #'my/minibuffer-gc-teardown)

;;; Don't bother scanning file-name-handler-alist during startup (regexp matching
;;; on every require/load is wasted work before the config has even loaded).

(defvar my/file-name-handler-alist file-name-handler-alist)
(setq file-name-handler-alist nil)
(add-hook 'emacs-startup-hook
          (lambda () (setq file-name-handler-alist my/file-name-handler-alist)))

;;; UI: terminal-only (emacs -nw / emacsclient -t), so there's no frame
;;; chrome to strip -- menu-bar/tool-bar/scroll-bars never render in a
;;; terminal in the first place. Just disable the modes explicitly so
;;; nothing surprises you if you ever do open a GUI frame by accident.

(menu-bar-mode -1)
(when (fboundp 'tool-bar-mode) (tool-bar-mode -1))
(when (fboundp 'scroll-bar-mode) (scroll-bar-mode -1))

(setq inhibit-splash-screen t
      inhibit-startup-message t
      initial-scratch-message nil)

;;; Package.el: we use straight.el instead, so keep package.el fully inert.
;;; This avoids package.el silently auto-initializing and duplicating work.

(setq package-enable-at-startup nil)

;;; Native compilation noise: don't pop up warnings buffers for every async
;;; native-comp deprecation/warning; log to *Warnings* only if severe.

(when (boundp 'native-comp-async-report-warnings-errors)
  (setq native-comp-async-report-warnings-errors 'silent))

(provide 'early-init)
;;; early-init.el ends here
