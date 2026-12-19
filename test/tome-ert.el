;;; tome-ert.el --- Recorded voice commands for Tome's ERT suite -*- lexical-binding: t -*-

;; SPDX-License-Identifier: AGPL-3.0-or-later

;;; Commentary:

;; Tome's tests say words.  Its own suite runs them with no voice front
;; end: each phrase a test says is the commands the record,
;; test/commands.eld, holds for it, in order, as a front end handed them
;; to Tome when the record was made, and they run through `tome-run' as
;; one would run them.  TOME_ERT says what a phrase does:
;; - unset: the record's commands run, and a phrase the test did not say
;;   when the record was made fails it;
;; - check: `tome-ert-say-function', which a front end's glue sets, runs
;;   the phrase, and the test fails when the commands it parsed differ
;;   from the record's;
;; - record: as check, and the record is written when Emacs exits.

;;; Code:

(require 'ert)
(require 'tome)

(defvar tome-ert--file nil "The record's file.")
(defvar tome-ert--record (make-hash-table) "Test name to its phrases.")
(defvar tome-ert--heard (make-hash-table) "Test name to its phrases this run, newest first.")
(defvar tome-ert--ran nil "The tests run, in record mode.")

(defvar tome-ert-say-function nil
  "Function of a phrase and NOW that has a voice front end run it, at
once with NOW, returning the commands it parsed the phrase as, each
\(WORDS . COMMAND), or nil when it is not a command.  Set by a front
end's glue for check and record.")

(defvar tome-ert--now nil
  "Whether a phrase said runs at once: `command' as the command it is
said in, t from Lisp.")

(defvar tome-ert-command-functions nil
  "Functions called with the words of each command run and how it went:
`executed', `ignored', `failed' or `rejected'.")

(defun tome-ert--mode ()
  (pcase (getenv "TOME_ERT")
    ((or 'nil "") 'replay)
    ("check" 'check)
    ("record" 'record)
    (other (error "TOME_ERT is %s, not check or record" other))))

(defun tome-ert--read (file)
  (let ((table (make-hash-table)))
    (when (file-exists-p file)
      (with-temp-buffer
        (insert-file-contents file)
        (condition-case nil
            (while t
              (let ((entry (read (current-buffer))))
                (puthash (car entry) (cdr entry) table)))
          (end-of-file nil))))
    table))

(defun tome-ert--write ()
  "Write the record: the phrases of each test run, and the record's of
each test not run that is still defined."
  (dolist (test tome-ert--ran)
    (if-let* ((phrases (gethash test tome-ert--heard)))
        (puthash test (reverse phrases) tome-ert--record)
      (remhash test tome-ert--record)))
  (let ((names (sort (seq-filter #'ert-test-boundp (hash-table-keys tome-ert--record))
                     (lambda (a b) (string< (symbol-name a) (symbol-name b))))))
    (with-temp-file tome-ert--file
      (insert ";; The commands a voice front end handed Tome for each phrase each\n"
              ";; test says, in order, written by TOME_ERT=record (tools/compat.sh -record).\n")
      (let ((print-length nil) (print-level nil) (print-escape-newlines t))
        (dolist (name names)
          (insert "(" (symbol-name name))
          (dolist (phrase (gethash name tome-ert--record))
            (insert "\n ")
            (prin1 phrase (current-buffer)))
          (insert ")\n"))))))

(defun tome-ert--test ()
  (or (and (ert-running-test) (ert-test-name (ert-running-test)))
      (error "tome-ert: words said outside a test")))

(defun tome-ert--recorded (test phrase n)
  "The commands the record holds for PHRASE, TEST's Nth."
  (let ((entry (nth n (gethash test tome-ert--record))))
    (unless (equal (car entry) phrase)
      (error "tome-ert: %s's phrase %d, %S, is not recorded (the record has %S); \
rerecord with tools/compat.sh -record" test (1+ n) phrase (car entry)))
    (cdr entry)))

(defun tome-ert--start-test (test &rest _)
  (remhash (ert-test-name test) tome-ert--heard)
  (push (ert-test-name test) tome-ert--ran))

(defun tome-ert-use (file)
  "Run the phrases tests say as TOME_ERT says, with FILE the record."
  (setq tome-ert--file file
        tome-ert--record (tome-ert--read file))
  (advice-add 'ert-run-test :before #'tome-ert--start-test)
  (when (eq (tome-ert--mode) 'record)
    (add-hook 'kill-emacs-hook #'tome-ert--write)))

;;;; Saying a phrase

(defun tome-ert--comparable (commands)
  "COMMANDS without what changes from run to run: the hats' snapshots."
  (mapcar (lambda (c) (cons (car c) (tome--without-snapshots (cdr c)))) commands))

(defun tome-ert-say (phrase)
  "Run PHRASE as TOME_ERT says, as a voice front end would: at once in
a prompt, else from the command loop."
  (let* ((test (tome-ert--test))
         (n (length (gethash test tome-ert--heard)))
         (entry (list phrase)))
    (push entry (gethash test tome-ert--heard))
    (pcase (tome-ert--mode)
      ('replay (tome-ert--run phrase (tome-ert--recorded test phrase n)))
      (mode
       (let ((got (tome-ert--comparable (funcall tome-ert-say-function phrase tome-ert--now))))
         (when (eq mode 'check)
           (let ((want (tome-ert--recorded test phrase n)))
             (unless (equal want got)
               (error "tome-ert: %S was handed to Tome as %S, the record as %S" phrase got want))))
         (setcdr entry got))))))

(defun tome-ert--report (words result &optional note fmt &rest args)
  (when fmt (message "voice: %s%s" (apply #'format fmt args) (or note "")))
  (run-hook-with-args 'tome-ert-command-functions words result))

(defun tome-ert--run (phrase commands)
  "Run COMMANDS, PHRASE's, one at a time, as a front end runs a chain:
each once the one before succeeded."
  (if (null commands)
      (tome-ert--report phrase 'rejected nil "not a command: %S" phrase)
    (let* ((shown (window-buffer (selected-window)))
           (snapshot (when (cdr commands)
                       (with-current-buffer shown (tome--snapshot-hats (mapcar #'cdr commands)))))
           (screen (with-current-buffer shown (tome-hats-snapshot)))
           (total (length commands))
           (now (or tome-ert--now (active-minibuffer-window))))
      (named-let next ((rest commands))
        (pcase-let* ((`(,words . ,command) (car rest))
                     (left (length (cdr rest)))
                     (note (and (> left 0) (format " (command %d of %d; %d dropped)" (- total left) total left)))
                     (run
                      (lambda ()
                        (cond
                         ((plist-get command :refused)
                          (tome-ert--report words 'failed note "%s" (plist-get command :message))
                          nil)
                         ((plist-get command :drop) (tome-ert--report words 'ignored) nil)
                         (t
                          (let ((reported nil))
                            (condition-case err
                                (tome-run (append command (list :chain-snapshot snapshot :screen-snapshot screen))
                                          (lambda (err)
                                            (setq reported t)
                                            (if err
                                                (tome-ert--report words 'failed note "%s" (error-message-string err))
                                              (tome-ert--report words 'executed)
                                              (when (cdr rest) (next (cdr rest))))))
                              ;; An error DONE got is signaled too.
                              (user-error (unless reported
                                            (tome-ert--report words 'failed note "%s" (error-message-string err)))
                                          nil))))))))
          (if now
              (let ((tome-ert--now nil)) (funcall run))
            (push (list 'tome-ert-voice nil nil (list run)) unread-command-events)))))))

(defun tome-ert--voice ()
  "Run a voice command a test said, as the command loop's command."
  (interactive)
  (let ((fn (funcall (car (nth 3 last-input-event)))))
    (when (and fn (symbolp fn) (not (eq fn 'ignored)))
      (setq this-command fn real-this-command fn))))

(defun tome-ert-event (phrase)
  "An event that says PHRASE as the command it runs, for a keyboard macro."
  (list 'tome-ert-say nil nil (list phrase)))

(defun tome-ert--said ()
  "Say the phrase of a `tome-ert-event' as this command."
  (interactive)
  (let ((fn (let ((tome-ert--now 'command)) (tome-ert-say (car (nth 3 last-input-event))))))
    (when (and fn (symbolp fn) (not (eq fn 'ignored)) (eq this-command 'tome-ert--said))
      (setq this-command fn real-this-command fn))))

(define-key global-map [tome-ert-voice] #'tome-ert--voice)
(define-key global-map [tome-ert-say] #'tome-ert--said)
(add-to-list 'mc--default-cmds-to-run-once 'tome-ert--voice)
(add-to-list 'mc--default-cmds-to-run-once 'tome-ert--said)

(provide 'tome-ert)
;;; tome-ert.el ends here
