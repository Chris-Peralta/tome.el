;;; tome.el --- Voice editing with hats -*- lexical-binding: t -*-

;; SPDX-License-Identifier: AGPL-3.0-or-later
;; Version: 0.0.3
;; Package-Requires: ((emacs "30.1") (hatty "2.2.0") (cursorfree "1.1.0") (multiple-cursors "1.4.0") (phony "4.2.0"))
;; URL: https://github.com/Chris-Peralta/tome.el

;;; Commentary:

;; Tome is a command set: speak commands such as "chuck blue air" to
;; edit tokens marked with hatty hats.  A voice front end, such as
;; incant.el, runs it from `tome-command-set'.  See README.md.

;;; Code:

;;;###autoload (autoload 'tome-tutorial "tome" nil t)
;;;###autoload (autoload 'tome-tutorial-code "tome" nil t)

(require 'tome-define)
(require 'tome-engine)
(require 'tome-registry)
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

(defgroup tome nil "Tome, a command set for voice editing." :group 'convenience)

(defun tome--saying-table ()
  "A completion table of what can be said for every action and command,
annotated with the first sentence of its documentation."
  (let ((commands (make-hash-table :test #'equal)))
    (pcase-dolist (`(,_ ,sayings ,command)
                   (append (tome-help-entries 'tome--actions) (tome-help-entries 'tome--commands)))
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

(defun tome-start (services)
  "Start Tome for a voice front end that gives SERVICES: hats everywhere,
help, keyboard macros said by name and Emacs's commands said by name."
  (tome-engine-start services)
  (add-hook 'help-fns-describe-function-functions #'tome-help-describe-function)
  (tome-hats-enable)
  (tome-load-macros)
  (when tome-commands--table (tome-commands-refresh))
  (add-hook 'after-load-functions #'tome-commands--after-load)
  (add-hook 'post-command-hook #'tome-help-suggest))

(defun tome-stop ()
  "Undo `tome-start'."
  ;; First, so the front end is not sent the slots of a set it stops.
  (tome-engine-stop)
  (remove-hook 'help-fns-describe-function-functions #'tome-help-describe-function)
  (tome-hats-disable)
  (remove-hook 'after-load-functions #'tome-commands--after-load)
  (remove-hook 'post-command-hook #'tome-help-suggest))

(defvar tome-command-set
  (list :contract 1
        :vocabulary #'tome-define-vocabulary
        :run #'tome-run
        :start #'tome-start
        :stop #'tome-stop
        :slots (copy-sequence tome--slot-providers)
        :slot-candidates #'tome-slot-candidates
        :vocabulary-function #'tome--code-vocabulary
        :mixed-vocabularies '((code . mixed-code))
        :chain-snapshot #'tome--snapshot-hats
        :screen-snapshot #'tome-hats-snapshot
        :record #'tome-hats--record
        :provider-check '((tome-target . tome-reader-target-p))
        :stdlib-module 'tome
        :completion-table #'tome--saying-table)
  "Tome as a voice front end runs it.")

(provide 'tome)
;;; tome.el ends here
