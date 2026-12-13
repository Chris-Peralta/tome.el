;;; tome-debug.el --- Debugger commands by voice -*- lexical-binding: t -*-

;; SPDX-License-Identifier: AGPL-3.0-or-later

;;; Commentary:

;; Talon's debugger commands, on gud (gdb, pdb...) and edebug: "debug
;; start", "step in", "step over", "step out", "continue", "debug
;; stop", "debug restart", "back trace", "list break points", and
;; Cursorless's "break point <target>" with "clear break point <target>".  Each calls a command
;; here, which a `[remap ...]' binding points at another debugger (dape).

;;; Code:

(require 'tome-edits)

(defvar gud-minor-mode)
(defvar gud-comint-buffer)
(defvar edebug-mode)
(declare-function gud-step "gud")
(declare-function gud-next "gud")
(declare-function gud-finish "gud")
(declare-function gud-cont "gud")
(declare-function gud-break "gud")
(declare-function gud-remove "gud")
(declare-function gud-call "gud")
(declare-function gdb-display-breakpoints-buffer "gdb-mi")
(declare-function edebug-unset-breakpoint "edebug")
(declare-function edebug-pop-to-backtrace "edebug")
(declare-function edebug-step-in "edebug")
(declare-function edebug-next-mode "edebug")
(declare-function edebug-step-out "edebug")
(declare-function edebug-go-mode "edebug")
(declare-function edebug-set-breakpoint "edebug")
(declare-function edebug-defun "edebug")

(defun tome-debugging-p ()
  "Whether a debugger runs in this buffer: gud or edebug."
  (or (bound-and-true-p gud-minor-mode) (bound-and-true-p edebug-mode)))

(defun tome--debugger (gud edebug)
  "Call GUD under gud and EDEBUG under edebug, interactively with the
prefix argument, or refuse."
  (call-interactively
   (cond ((bound-and-true-p edebug-mode) edebug)
         ((bound-and-true-p gud-minor-mode) gud)
         (t (user-error "no debugger here")))))

(defun tome-debug-start ()
  "Instrument the function at point for edebug in Emacs Lisp, or start gdb."
  (interactive)
  (if (derived-mode-p 'emacs-lisp-mode 'lisp-interaction-mode)
      (edebug-defun)
    (call-interactively #'gdb)))

(defun tome-debug-stop ()
  "Stop the debugger: leave edebug, or kill gud's process."
  (interactive)
  (cond ((bound-and-true-p edebug-mode) (top-level))
        ((and (bound-and-true-p gud-comint-buffer) (get-buffer-process gud-comint-buffer))
         (kill-process (get-buffer-process gud-comint-buffer)))
        (t (user-error "no debugger here"))))

(defun tome-debug-step-into ()
  "Step into the next call."
  (interactive)
  (tome--debugger #'gud-step #'edebug-step-in))

(defun tome-debug-step-over ()
  "Step over the next call."
  (interactive)
  (tome--debugger #'gud-next #'edebug-next-mode))

(defun tome-debug-step-out ()
  "Run until the current function returns."
  (interactive)
  (tome--debugger #'gud-finish #'edebug-step-out))

(defun tome-debug-continue ()
  "Run until the next breakpoint."
  (interactive)
  (tome--debugger #'gud-cont #'edebug-go-mode))

(defun tome-break-point ()
  "Set a breakpoint on the line at point."
  (interactive)
  (tome--debugger #'gud-break #'edebug-set-breakpoint))

(defun tome-clear-break-point ()
  "Remove the breakpoint on the line at point."
  (interactive)
  (tome--debugger #'gud-remove #'edebug-unset-breakpoint))

(defun tome--gud-say (gdb pdb)
  "Send gud's debugger GDB under gdb, or PDB under pdb, or refuse."
  (pcase (bound-and-true-p gud-minor-mode)
    ((guard (bound-and-true-p edebug-mode)) (user-error "edebug cannot do that"))
    ((or 'gdb 'gdbmi) (gud-call gdb))
    ('pdb (gud-call pdb))
    ('nil (user-error "no debugger here"))
    (mode (user-error "%s cannot do that by voice" mode))))

(defun tome-debug-backtrace ()
  "Show the call stack."
  (interactive)
  (if (bound-and-true-p edebug-mode)
      (edebug-pop-to-backtrace)
    (tome--gud-say "backtrace" "where")))

(defun tome-debug-restart ()
  "Run the program again from the start, under gud."
  (interactive)
  (tome--gud-say "run" "restart"))

(defun tome-debug-breakpoints ()
  "List the breakpoints, under gud."
  (interactive)
  (if (eq (bound-and-true-p gud-minor-mode) 'gdbmi)
      (gdb-display-breakpoints-buffer)
    (tome--gud-say "info breakpoints" "break")))

(incant-define-commands
 'debugger '(("step in" tome-debug-step-into :count t)
             ("step over" tome-debug-step-over :count t)
             ("step out" tome-debug-step-out)
             ("continue" tome-debug-continue)
             ("debug stop" tome-debug-stop)
             ("debug restart" tome-debug-restart)
             ("back trace" tome-debug-backtrace)
             ("list break points" tome-debug-breakpoints))
 :when (lambda () (tome-debugging-p)))

(provide 'tome-debug)
;;; tome-debug.el ends here
