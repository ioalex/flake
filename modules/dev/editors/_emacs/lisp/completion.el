;;; completion.el --- Minibuffer + in-buffer completion -*- lexical-binding: t; -*-

;;; This is the modern, minimal, composable completion stack -- each package
;;; does one job and they compose via hooks rather than one framework owning
;;; everything (unlike helm or ivy). Roughly the fzf-tab/telescope.nvim
;;; territory of your Neovim setup.

;;; Vertico: vertical minibuffer completion UI

(use-package vertico
  :demand t
  :custom
  (vertico-cycle t)
  (vertico-count 12)
  :config
  (vertico-mode 1))

;;; Orderless: space-separated, out-of-order matching (like fzf's fuzzy matching,
;;; but based on regexp components rather than a fuzzy-score algorithm)

(use-package orderless
  :demand t
  :custom
  (completion-styles '(orderless basic))
  (completion-category-overrides '((file (styles basic partial-completion)))))

;;; Marginalia: annotations in the minibuffer (docstrings, file sizes, etc)

(use-package marginalia
  :demand t
  :config
  (marginalia-mode 1))

;;; Consult: the actual "search/jump to X" commands -- buffer switching,
;;; ripgrep, line search, etc. This is your <leader>ff / <leader>fg equivalent.

(use-package consult
  :demand t
  :bind
  (("C-s" . consult-line)
   ("C-x b" . consult-buffer)))

;;; Corfu: in-buffer completion popup (company.el alternative, much smaller
;;; footprint, uses the standard `completion-at-point-functions` mechanism
;;; instead of its own backend protocol)

(use-package corfu
  :demand t
  :custom
  (corfu-auto t)
  (corfu-auto-delay 0.15)
  (corfu-auto-prefix 2)
  (corfu-cycle t)
  (corfu-preselect 'prompt)
  :config
  (global-corfu-mode 1))

;; Corfu is GUI-native; this backport makes it usable in terminal Emacs too,
;; relevant if you're running Emacs inside foot rather than as a GUI frame.
(use-package corfu-terminal
  :after corfu
  :unless (display-graphic-p)
  :config
  (corfu-terminal-mode 1))

;;; cape: extra completion-at-point-functions sources (dabbrev, file paths)
;;; to feed corfu when a mode doesn't supply good completion on its own

(use-package cape
  :after corfu
  :init
  (add-to-list 'completion-at-point-functions #'cape-dabbrev)
  (add-to-list 'completion-at-point-functions #'cape-file))

(provide 'completion)
;;; completion.el ends here
