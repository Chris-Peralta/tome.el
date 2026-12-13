;;; tome.el --- Voice editing with hats -*- lexical-binding: t -*-

;; SPDX-License-Identifier: AGPL-3.0-or-later
;; Version: 0.0.3
;; Package-Requires: ((emacs "30.1") (incant "0.0.3") (hatty "2.2.0") (cursorfree "1.1.0") (multiple-cursors "1.4.0") (phony "4.2.0"))
;; URL: https://github.com/Chris-Peralta/tome.el

;;; Commentary:

;; Tome is a command set for incant.el: speak commands such as "chuck blue
;; air" to edit tokens marked with hatty hats.  It turns its own parts
;; on and off with `incant-mode'.  See README.md.

;;; Code:

;; Installing Tome makes it what incant.el hears.
;;;###autoload (with-eval-after-load 'incant-mode (require 'tome))
;;;###autoload (autoload 'tome-tutorial "tome" nil t)
;;;###autoload (autoload 'tome-tutorial-code "tome" nil t)

(require 'incant-mode)
(require 'tome-vocabulary)
(require 'tome-hats)
(require 'tome-act)
(require 'tome-slots)
(require 'tome-edits)
(require 'tome-controls)
(require 'tome-git)
(require 'tome-debug)
(require 'tome-snippets)
(require 'tome-commands)
(require 'tome-help)
(require 'tome-tutorial)

(defgroup tome nil "Tome, a command set for incant.el." :group 'incant)

(defun tome--saying-table ()
  "A completion table of what can be said for every action and command,
annotated with the first sentence of its documentation."
  (let ((commands (make-hash-table :test #'equal)))
    (pcase-dolist (`(,_ ,sayings ,command)
                   (append (tome-help-entries 'incant--actions) (tome-help-entries 'incant--commands)))
      (dolist (saying sayings)
        (puthash saying command commands)))
    (lambda (string predicate action)
      (if (eq action 'metadata)
          `(metadata (category . tome-saying)
                     (annotation-function
                      . ,(lambda (saying)
                           (when-let* ((command (gethash saying commands)))
                             (concat "  " (tome-help-summary command))))))
        (complete-with-action action commands string predicate)))))

(setq incant-run-command-table #'tome--saying-table)

(defun tome--tome-mode ()
  "Turn Tome's parts on or off as `incant-mode' is: hats everywhere,
help, keyboard macros said by name and Emacs's commands said by name."
  (if incant-mode
      (progn
        (add-hook 'help-fns-describe-function-functions #'tome-help-describe-function)
        (tome-hats-enable)
        (tome-load-macros)
        (when tome-commands--table (tome-commands-refresh))
        (add-hook 'after-load-functions #'tome-commands--after-load)
        ;; Before the helper stops.
        (add-hook 'kill-emacs-hook #'tome-hats-clear-screen -50)
        (add-hook 'post-command-hook #'tome-help-suggest))
    (remove-hook 'help-fns-describe-function-functions #'tome-help-describe-function)
    (tome-hats-disable)
    (remove-hook 'after-load-functions #'tome-commands--after-load)
    (remove-hook 'kill-emacs-hook #'tome-hats-clear-screen)
    (remove-hook 'post-command-hook #'tome-help-suggest)))

(add-hook 'incant-mode-hook #'tome--tome-mode)

;; Loaded after the mode turned on.
(when incant-mode
  (tome--tome-mode)
  (incant-provide-stdlib))
(when incant-loop--events-mode (tome-compat-run-once (incant-loop-commands) t))

(provide 'tome)
;;; tome.el ends here
