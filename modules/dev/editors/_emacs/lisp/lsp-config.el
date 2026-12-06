;;; lsp-config.el --- LSP via eglot, syntax via treesit -*- lexical-binding: t; -*-

;;; eglot over lsp-mode: eglot is built into Emacs 29+, has a much smaller
;;; surface area, and doesn't try to be its own IDE framework -- it just
;;; talks LSP and gets out of the way. This is the suckless-appropriate
;;; choice: one job, minimal abstraction, easy to read the whole source.

(use-package eglot
  :straight nil ; built-in on Emacs 29+
  :hook ((nix-mode        . eglot-ensure)
         (python-ts-mode  . eglot-ensure)
         (rust-ts-mode    . eglot-ensure)
         (lua-mode        . eglot-ensure)
         (bash-ts-mode    . eglot-ensure))
  :custom
  (eglot-autoshutdown t)       ; kill the LSP server when the last buffer using it closes
  (eglot-sync-connect nil)     ; don't block Emacs waiting on server startup
  (eglot-events-buffer-size 0) ; skip logging every LSP message; flip on when debugging
  :config
  ;; nix language server -- assumes `nil` (nixd) or `rnix-lsp` on PATH.
  ;; If you're managing this via Nix, this is one of the things worth moving
  ;; into `programs.emacs.extraPackages`/PATH rather than straight.el, since
  ;; the LSP server itself isn't an Emacs package.
  (add-to-list 'eglot-server-programs '(nix-mode . ("nixd"))))

;;; Treesitter: use the built-in tree-sitter (Emacs 29+) for better syntax
;;; highlighting and structural editing than the regexp-based major modes.
;;; Requires grammars to be installed once via `M-x treesit-install-language-grammar`.

(use-package treesit
  :straight nil
  :custom
  (treesit-font-lock-level 4) ; maximum highlighting detail
  :config
  (setq major-mode-remap-alist
        '((python-mode . python-ts-mode)
          (rust-mode   . rust-ts-mode)
          (bash-mode   . bash-ts-mode)
          (json-mode   . json-ts-mode)
          (yaml-mode   . yaml-ts-mode))))

;;; Nix mode (editing .nix files -- distinct from an LSP server for them above)

(use-package nix-mode
  :mode "\\.nix\\'")

;;; Direct/inline formatting on save via LSP, if the server supports it.
;;; Off by default -- flip on per-mode if you want it, since some formatters
;;; (nixfmt, alejandra, etc.) you may prefer running via your `just` recipes
;;; instead of on every save.

;; (add-hook 'nix-mode-hook
;;           (lambda ()
;;             (add-hook 'before-save-hook #'eglot-format-buffer nil t)))

(provide 'lsp-config)
;;; lsp-config.el ends here
