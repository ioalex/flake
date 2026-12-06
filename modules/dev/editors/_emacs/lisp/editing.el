;;; editing.el --- Leader-key bindings, undo, discoverability -*- lexical-binding: t; -*-

;;; undo-fu: a thin wrapper around Emacs' native undo that behaves like vim's
;;; linear undo instead of undo-tree's branching model. Paired with
;;; `evil-undo-system` in evil-config.el.

(use-package undo-fu
  :demand t)

(use-package undo-fu-session
  :after undo-fu
  :demand t
  :config
  (undo-fu-session-global-mode 1)) ; persist undo history across restarts

;;; which-key: shows available keybindings as you type a prefix -- the
;;; discoverability net that makes a big leader-key namespace usable without
;;; memorizing everything up front.

(use-package which-key
  :demand t
  :custom
  (which-key-idle-delay 0.4)
  :config
  (which-key-mode 1))

;;; general.el: ergonomic key-binding macro, used here to build a SPC-leader
;;; scheme analogous to a Neovim <leader> setup. Bound in evil's normal/visual
;;; states so it doesn't fight with insert-state typing.

(use-package general
  :after evil
  :demand t
  :config
  (general-create-definer my/leader-def
    :states '(normal visual motion)
    :keymaps 'override
    :prefix "SPC")

  (general-create-definer my/local-leader-def
    :states '(normal visual motion)
    :keymaps 'override
    :prefix "SPC m") ; mode-local actions, e.g. SPC m ... for org/eglot commands

  (my/leader-def
    "SPC" '(execute-extended-command :which-key "M-x")
    ;; files
    "f"  '(:ignore t :which-key "file")
    "ff" '(find-file :which-key "find file")
    "fr" '(consult-recent-file :which-key "recent files")
    "fs" '(save-buffer :which-key "save")
    ;; buffers
    "b"  '(:ignore t :which-key "buffer")
    "bb" '(consult-buffer :which-key "switch buffer")
    "bd" '(kill-current-buffer :which-key "kill buffer")
    "bn" '(next-buffer :which-key "next buffer")
    "bp" '(previous-buffer :which-key "prev buffer")
    ;; search
    "s"  '(:ignore t :which-key "search")
    "sg" '(consult-ripgrep :which-key "grep (project)")
    "sl" '(consult-line :which-key "search line")
    ;; project (see project-config.el)
    "p"  '(:ignore t :which-key "project")
    "pf" '(project-find-file :which-key "find file in project")
    "pp" '(project-switch-project :which-key "switch project")
    "pg" '(magit-status :which-key "magit status")
    ;; window management
    "w"  '(:ignore t :which-key "window")
    "wv" '(split-window-right :which-key "split vertical")
    "ws" '(split-window-below :which-key "split horizontal")
    "wd" '(delete-window :which-key "delete window")
    "wo" '(delete-other-windows :which-key "delete other windows")
    ;; toggles
    "t"  '(:ignore t :which-key "toggle")
    "tw" '(whitespace-mode :which-key "whitespace-mode")
    "tl" '(display-line-numbers-mode :which-key "line numbers")))

;;; Line numbers: relative, matching vim's relativenumber -- off by default,
;;; toggle with SPC t l above, or flip this hook on if you want it always on
;;; in prog-mode.

(use-package display-line-numbers
  :straight nil
  :custom
  (display-line-numbers-type 'relative))

(provide 'editing)
;;; editing.el ends here
