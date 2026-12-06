;;; org-config.el --- Baseline Org-mode -*- lexical-binding: t; -*-

;;; This is intentionally minimal -- a baseline you can grow into agenda
;;; views, literate config, roam-style linking etc. once you know what you
;;; actually want from it, rather than importing someone else's 500-line
;;; Org setup wholesale.

(use-package org
  :straight nil ; built-in, but keeping it pinned via straight is also fine
  :commands (org-mode)
  :custom
  (org-directory "~/org")
  (org-agenda-files (list org-directory))
  (org-ellipsis " ▾")
  (org-hide-emphasis-markers t)
  (org-startup-indented t)
  (org-startup-folded 'content)
  (org-log-done 'time)
  (org-todo-keywords
   '((sequence "TODO(t)" "NEXT(n)" "|" "DONE(d)")
     (sequence "WAITING(w)" "|" "CANCELLED(c)")))
  :general
  (my/leader-def
    "o"  '(:ignore t :which-key "org")
    "oa" '(org-agenda :which-key "agenda")
    "oc" '(org-capture :which-key "capture")))

;; Evil-friendly Org bindings (gj/gk within folded headings, etc) --
;; evil-collection already covers most of this, this adds the couple of
;; org-specific gaps it doesn't.
(use-package evil-org
  :after (evil org)
  :hook (org-mode . evil-org-mode)
  :config
  (require 'evil-org-agenda)
  (evil-org-agenda-set-keys))

(provide 'org-config)
;;; org-config.el ends here
