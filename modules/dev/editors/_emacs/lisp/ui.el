;;; ui.el --- Theme, modeline, minimal chrome -*- lexical-binding: t; -*-

;;; Chrome: most of this is already handled in early-init.el (menu/tool/scroll
;;; bars) to avoid a startup flash; a couple of remaining bits here.

(blink-cursor-mode -1)
(column-number-mode 1)
(size-indication-mode 1)

;; Highlight the current line -- cheap and genuinely useful, unlike a lot of
;; "visual" modes.
(global-hl-line-mode 1)

;; Show matching parens
(show-paren-mode 1)
(setq show-paren-delay 0)

;;; Font: nothing to set here -- terminal-only Emacs renders with whatever
;;; font your terminal emulator uses. Since foot is already configured with
;;; JetBrainsMono Nerd Font, glyphs (including nerd-icons below) come from
;;; that, not from Emacs.

;;; Cursor shape per evil state: a real Emacs frame can vary `cursor-type`
;;; per evil state out of the box, but a *terminal* cursor shape is normally
;;; fixed by the terminal itself. This package sends the right DECSCUSR
;;; escape sequences so normal-state shows a block cursor and insert-state
;;; shows a bar/line cursor, matching typical Neovim terminal behaviour.
;;; foot supports this; so does tmux as long as `terminal-overrides` passes
;;; DECSCUSR through (see README).

(use-package evil-terminal-cursor-changer
  :after evil
  :unless (display-graphic-p)
  :demand t
  :config
  (evil-terminal-cursor-changer-activate))

;;; Theme
;;; gruvbox-dark to match your foot terminal palette. If you later wire this
;;; through stylix/home-manager instead, this whole block can be deleted and
;;; replaced with a stylix-generated theme file.

(use-package gruvbox-theme
  :demand t
  :config
  (load-theme 'gruvbox-dark-medium t))

;;; Modeline
;;; doom-modeline is a bit heavier than strict suckless taste might like, but
;;; it's a single well-maintained package rather than hand-rolling one, and
;;; it respects all-the-icons/nerd-icons for a look consistent with your bar
;;; (dwlb/someblocks) setup. Swap for `mood-line` if you want something
;;; genuinely minimal instead.

(use-package nerd-icons
  :demand t)

(use-package doom-modeline
  :after nerd-icons
  :demand t
  :custom
  (doom-modeline-height 25) ; no-op in a terminal frame, harmless to leave set
  (doom-modeline-icon t)    ; renders fine in-terminal as long as foot's font has the glyphs
  (doom-modeline-major-mode-icon t)
  (doom-modeline-buffer-file-name-style 'truncate-with-project)
  (doom-modeline-minor-modes nil)
  :config
  (doom-modeline-mode 1))

;;; Whitespace visualization: trailing whitespace + tabs, nothing noisier

(use-package whitespace
  :straight nil
  :hook (prog-mode . whitespace-mode)
  :config
  (setq whitespace-style '(face trailing tabs tab-mark)))

(provide 'ui)
;;; ui.el ends here
