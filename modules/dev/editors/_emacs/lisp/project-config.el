;;; project-config.el --- Project navigation + git -*- lexical-binding: t; -*-

;;; project.el is built-in as of Emacs 28 and is enough for project-root
;;; detection, project-find-file, project-switch-project etc without pulling
;;; in projectile. Kept minimal deliberately.

(use-package project
  :straight nil
  :demand t
  :custom
  (project-switch-commands
   '((project-find-file "Find file")
     (project-find-dir "Find directory")
     (magit-status "Magit status")
     (project-eshell "Eshell"))))

;;; Magit: near-universally regarded as better than any git TUI, including
;;; lazygit/fugitive equivalents. This is likely the single biggest reason
;;; to have Emacs open at all alongside Neovim.

(use-package magit
  :commands (magit-status magit-dispatch)
  :custom
  (magit-diff-refine-hunk t)
  (magit-save-repository-buffers 'dontask)
  ;; Don't let Magit ask about every unsaved buffer in every repo you touch
  (magit-repository-directories `(("~/Sync/nix" . 0))))

;; Shows a diff-mode fringe/margin indicator for unstaged hunks, useful while
;; editing without needing to run `magit-status` every time.
(use-package diff-hl
  :demand t
  :config
  (global-diff-hl-mode 1)
  (add-hook 'magit-post-refresh-hook #'diff-hl-magit-post-refresh))

(provide 'project-config)
;;; project-config.el ends here
