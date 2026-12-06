;;; evil-config.el --- Vim bindings via evil-mode -*- lexical-binding: t; -*-

(use-package evil
  :demand t
  :init
  ;; These must be set before evil loads.
  (setq evil-want-integration t)     ; required by evil-collection
  (setq evil-want-keybinding nil)    ; let evil-collection own third-party keymaps
  (setq evil-want-C-u-scroll t)      ; C-u = scroll up, like real vim (not universal-argument)
  (setq evil-want-C-i-jump nil)      ; don't clobber TAB in terminal Emacs
  (setq evil-want-fine-undo t)       ; undo behaves like vim's undo, not Emacs' undo-tree-ish default
  (setq evil-respect-visual-line-mode t)
  (setq evil-undo-system 'undo-fu)   ; see editing.el; requires undo-fu to be loaded first
  (setq evil-search-module 'evil-search)
  (setq evil-ex-search-persistent-highlight t)
  :config
  (evil-mode 1)

  ;; jk to escape insert state, matching a common Neovim remap
  (define-key evil-insert-state-map (kbd "j") #'my/evil-jk)
  (evil-define-command my/evil-jk ()
    :repeat change
    (interactive)
    (let ((next (read-event nil nil 0.3)))
      (if (and next (eq next ?k))
          (evil-normal-state)
        (insert "j")
        (when next (push next unread-command-events)))))

  ;; Some modes are more usable left in Emacs state (dashboards, wizards, etc)
  (dolist (mode '(custom-mode
                   messages-buffer-mode
                   dashboard-mode))
    (add-to-list 'evil-emacs-state-modes mode)))

;; Retrofits evil bindings onto ~every built-in and third-party mode
;; (dired, magit, help, compile, etc). This is the single highest-value
;; package for making Emacs feel modal-native rather than modal-tolerant.
(use-package evil-collection
  :after evil
  :demand t
  :custom
  (evil-collection-setup-minibuffer t)
  :config
  (evil-collection-init))

;; surround.vim equivalent: cs"' , ds" , ys<motion>"  etc.
(use-package evil-surround
  :after evil
  :demand t
  :config
  (global-evil-surround-mode 1))

;; gcc / gc<motion> to comment, matching tpope/comment.nvim muscle memory
(use-package evil-commentary
  :after evil
  :demand t
  :config
  (evil-commentary-mode 1))

;; Text-object niceties: `ae`/`ie` (entire buffer), improved indent objects, etc.
(use-package evil-indent-plus
  :after evil
  :demand t
  :config
  (evil-indent-plus-default-bindings))

;; %  matching for a much wider range of pairs than vanilla Emacs
(use-package evil-matchit
  :after evil
  :demand t
  :config
  (global-evil-matchit-mode 1))

(provide 'evil-config)
;;; evil-config.el ends here
