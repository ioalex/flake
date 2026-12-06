;;; clipboard.el --- System clipboard from a terminal -*- lexical-binding: t; -*-

;;; This only matters because we're terminal-only. GUI Emacs gets the system
;;; clipboard for free via X11/Wayland selection protocols; a terminal
;;; process has no direct access to it, so yanks/kills stay trapped inside
;;; Emacs unless something bridges the gap.

;;; clipetty: uses OSC 52, a terminal escape sequence that asks the
;;; *terminal emulator itself* to set the system clipboard. This is the
;;; most robust option for your setup specifically, because:
;;;   - it works identically on atlas, boreas (WSL2), and mbp
;;;   - it works over SSH/Tailscale without needing wl-clipboard/xclip
;;;     binaries installed on the remote host, or any DISPLAY/WAYLAND_DISPLAY
;;;     forwarding
;;;   - foot supports OSC 52 out of the box; so does tmux as of a
;;;     reasonably recent version (see README for the one tmux setting
;;;     required to pass it through)
;;;
;;; The alternative (xclip.el shelling out to wl-copy/wl-paste) only works
;;; when Emacs is running on the same machine as the Wayland session, which
;;; breaks the moment you're SSH'd into atlas from boreas or mbp -- so OSC 52
;;; is the better default given you regularly work across hosts.

(use-package clipetty
  :unless (display-graphic-p)
  :demand t
  :config
  (global-clipetty-mode 1))

;;; Evil already maps its yank/delete/paste operators onto the kill-ring by
;;; default (y/d/p etc.), and clipetty hooks the kill-ring -> OSC52 path, so
;;; no extra evil-specific wiring is needed: `yy` in normal state reaches
;;; the system clipboard automatically once clipetty is active.

(provide 'clipboard)
;;; clipboard.el ends here
