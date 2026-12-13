;;; tome-compat-edit.el --- The editing packages' internals Tome uses -*- lexical-binding: t -*-

;; SPDX-License-Identifier: AGPL-3.0-or-later

;;; Commentary:

;; Every use of a private function or variable of hatty, cursorfree or
;; multiple-cursors goes through here, so a dependency update that
;; changes one touches only this file.

;;; Code:

(require 'hatty)
(require 'cursorfree-core)
(require 'multiple-cursors)
(require 'incant-loop)

;;;; hatty

(defun tome-compat-hats (&optional buffer)
  "The hats in BUFFER, or the current buffer."
  (copy-sequence (buffer-local-value 'hatty--hats (or buffer (current-buffer)))))

(defalias 'tome-compat-hat-marker #'hatty--hat-marker)
(defalias 'tome-compat-hat-color #'hatty--hat-color)
(defalias 'tome-compat-hat-shape #'hatty--hat-shape)
(defalias 'tome-compat-hat-character #'hatty--hat-character)
(defalias 'tome-compat-hat-token-region #'hatty--hat-token-region)

;;;; cursorfree

(defun tome-compat-parallel-targets (target)
  "The targets of TARGET when it is parallel, else nil."
  (and (cursorfree--parallel-p target) (cursorfree--parallel-targets target)))

(defun tome-compat-parallel (targets)
  (make-cursorfree--parallel :targets targets))

;;;; multiple-cursors

(defun tome-compat-fake-cursors ()
  "Each fake cursor as (POINT MARK MARK-ACTIVE)."
  (mapcar (lambda (c)
            (list (marker-position (overlay-get c 'point)) (marker-position (overlay-get c 'mark))
                  (overlay-get c 'mark-active)))
          (mc/all-fake-cursors)))

(defun tome-compat-remove-fake-cursors (beg end)
  "Remove the fake cursors from BEG to END."
  (dolist (c (mc/all-fake-cursors))
    (when (<= beg (overlay-get c 'point) end)
      (mc/remove-fake-cursor c))))

(defun tome-compat-run-once (commands on)
  "Have multiple-cursors run COMMANDS once rather than at each cursor,
or with ON nil no longer."
  (dolist (command commands)
    (if on
        (add-to-list 'mc--default-cmds-to-run-once command)
      (setq mc--default-cmds-to-run-once (delq command mc--default-cmds-to-run-once)))))

(add-hook 'incant-loop-command-functions #'tome-compat-run-once)

(provide 'tome-compat-edit)
;;; tome-compat-edit.el ends here
