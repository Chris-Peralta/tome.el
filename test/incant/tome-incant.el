;;; tome-incant.el --- Tome's tests run through incant.el -*- lexical-binding: t -*-

;; SPDX-License-Identifier: AGPL-3.0-or-later

;;; Commentary:

;; Loaded first by tools/compat.sh: Tome runs as incant.el's command set,
;; each phrase a test says goes through incant.el and the Incant it is
;; checked against, and `tome-ert' checks or records the commands
;; incant.el handed Tome.  The tests of this directory test Tome with
;; incant.el, and run only here.

;;; Code:

(require 'incant-mode)
(require 'incant-ert)
(require 'tome-test-helpers)

(incant-ert-use (expand-file-name "test/incant/parses.eld" tome-test-tome-dir))

(setq incant-command-set 'tome)

(defun tome-incant--start ()
  "Have incant.el hear Tome, without Tome's parts `incant-mode' turns on,
unless it does already."
  (unless (and incant-command-set--running (not incant-mode))
    (let ((tome-command-set (append (list :start #'tome-engine-start :stop #'tome-engine-stop) tome-command-set)))
      (when incant-mode (incant-mode -1))
      (tome-engine-stop)
      (incant-command-set--start))))

(tome-incant--start)
;; A test that turned `incant-mode' on and off stopped the command set.
(advice-add 'ert-run-test :after (lambda (&rest _) (tome-incant--start)))

(defvar tome-incant--heard nil
  "While a phrase is said, (PHRASE . COMMANDS) once incant.el parsed it.")

(defun tome-incant--parsed (chain text &rest _)
  (when (and tome-incant--heard (equal text (car tome-incant--heard)) (not (cdr tome-incant--heard)))
    (setcdr tome-incant--heard (list chain)))
  chain)

(advice-add 'incant--parse-chain :around
            (lambda (parse text &rest args)
              (tome-incant--parsed (apply parse text args) text)))

(setq tome-ert-say-function
      (lambda (phrase now)
        (let ((tome-incant--heard (list phrase)))
          (pcase now
            ('command
             ;; As `incant-voice-command' runs it, from the command it is said in.
             (when-let* ((fn (let ((incant-loop--queued 0)
                                   (incant--waiting (copy-sequence unread-command-events)))
                               (incant--run phrase))))
               (setq this-command fn real-this-command fn)))
            ('nil (incant-execute phrase))
            (_ (incant-run-command phrase)))
          (cadr tome-incant--heard))))

(setq tome-test-isolated
      (append tome-test-isolated
              '((incant-state . awake) (incant-speech-mode . command) (incant-dictation-available . t)
                (incant--queue . nil) (incant--history . nil) (incant--redo . nil))))

(add-hook 'incant-command-functions
          (lambda (text result) (run-hook-with-args 'tome-ert-command-functions text result)))

(defun tome-test-parse (text vocabulary)
  "TEXT as incant.el parses it in VOCABULARY and Tome reads each command,
the commands after the first as :then COMMANDS; nil when not a command."
  (when-let* ((chain (incant-parse-chain text vocabulary)))
    (let ((read (mapcar (lambda (c)
                          (let ((command (cdr c)))
                            (if (memq (car command) '(:action :command))
                                (append (seq-take command 2) (tome-reader-read command))
                              command)))
                        chain)))
      (append (car read) (when (cdr read) (list :then (cdr read)))))))

;; The grammar the helper is sent

(defun tome-test-sent-templates (vocabulary)
  "The text of each template the helper is sent for VOCABULARY."
  (mapcar (lambda (template) (alist-get 'text template))
          (alist-get 'templates (incant-grammar-protocol-vocabulary vocabulary))))

(defun tome-test-overlap-warnings ()
  "The warnings of the user's rules that take the command set's words,
once `incant lint' has found them."
  (let ((got 'waiting)
        (deadline (+ (float-time) 30)))
    (incant-parse-user-overlap-warnings (incant-grammar-user-rules (incant-compat-grammar))
                                        (lambda (warnings) (setq got warnings)))
    (while (and (eq got 'waiting) (< (float-time) deadline))
      (accept-process-output nil 0.05))
    (when (eq got 'waiting) (error "No overlap warnings came"))
    got))

(provide 'tome-incant)
;;; tome-incant.el ends here
