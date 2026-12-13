;;; tome-test-helpers.el --- Shared test utilities -*- lexical-binding: t -*-

(require 'ert)
(require 'tome)

(defconst tome-test-tome-dir
  (expand-file-name "../" (file-name-directory (or load-file-name buffer-file-name)))
  "Tome's directory, which holds its words, docs and test data.")

;; Typed words are parsed by the Incant tools/ert.sh names.
(setq incant-parse-program
      (or (getenv "INCANT_PROGRAM") (error "INCANT_PROGRAM is not set: run tools/ert.sh")))

(defmacro tome-test-with-buffer (text hats &rest body)
  "Run BODY in a selected buffer containing TEXT with HATS pinned.
HATS is a list of (COLOR CHAR POS).  Point starts at `point-max'."
  (declare (indent 2))
  `(let ((buf (generate-new-buffer "*tome-test*")))
     (unwind-protect
         (save-window-excursion
           (switch-to-buffer buf)
           (buffer-enable-undo)
           (insert ,text)
           (undo-boundary)
           (let ((tome-hats-test-map ,hats)
                 (tome-flash-duration 0)
                 (incant-state 'awake)
                 (incant-speech-mode 'command)
                 (incant-dictation-available t)
                 (tome-dictate-next nil)
                 (tome--recent nil)
                 (incant--queue nil)
                 (unread-command-events nil)
                 (this-command nil)
                 (incant--history nil)
                 (incant--redo nil)
                 (tome--that nil))
             ,@body))
       (kill-buffer buf))))

(defun tome-test-region (region)
  "REGION, markers, as (BUFFER-NAME BEG . END)."
  (when region
    (cons (buffer-name (marker-buffer (car region)))
          (cons (marker-position (car region)) (marker-position (cdr region))))))

(defun tome-test-end ()
  "End `tome-test--command-loop', leaving what C-x z repeats alone."
  (interactive)
  (setq real-this-command last-repeatable-command))

(defvar tome-test--repeatable nil)

(defun tome-test-restore ()
  "Give a keyboard macro, which starts without it, what C-x z repeats."
  (interactive)
  (setq real-this-command tome-test--repeatable))

(define-key global-map [tome-test-restore] #'tome-test-restore)
(add-to-list 'mc--default-cmds-to-run-once 'tome-test-restore)

(define-key global-map [tome-test-end] #'tome-test-end)
(add-to-list 'mc--default-cmds-to-run-once 'tome-test-end)
(incant-loop--events-mode 1)

(defun tome-test--command-loop (&rest during-prompt)
  "Let the command loop handle queued events, saying DURING-PROMPT in any prompt."
  (let ((say (lambda () (apply #'tome-test-from-timer during-prompt))))
    (add-hook 'minibuffer-setup-hook say 90)
    (setq tome-test--repeatable last-repeatable-command)
    (push 'tome-test-restore unread-command-events)
    (unwind-protect (condition-case nil (execute-kbd-macro [tome-test-end]) (quit nil))
      (remove-hook 'minibuffer-setup-hook say))))

(defun tome-test-from-timer (&rest commands)
  "Run COMMANDS through `incant-execute' from timers, as a process filter
would, each followed by the command loop when Emacs waits for a command."
  (dolist (c commands)
    (let ((done nil))
      (run-at-time 0 nil (lambda () (unwind-protect (incant-execute c) (setq done t))))
      (while (not done) (accept-process-output nil 0.01))
      (unless this-command (tome-test--command-loop)))))

(defun tome-test-buffer-after (command)
  (tome-test-from-timer command)
  (buffer-string))

(defun tome-test-selections ()
  "Text each cursor selects, in buffer order, with point for an empty one."
  (let ((at (lambda (pt mk active)
              (if active (buffer-substring (min pt mk) (max pt mk)) pt))))
    (mapcar #'cdr
            (sort (cons (cons (point) (funcall at (point) (mark t) (region-active-p)))
                        (when (bound-and-true-p multiple-cursors-mode)
                          (mapcar (lambda (c)
                                    (let ((pt (marker-position (overlay-get c 'point))))
                                      (cons pt (funcall at pt (marker-position (overlay-get c 'mark))
                                                        (overlay-get c 'mark-active)))))
                                  (mc/all-fake-cursors))))
                  #'car-less-than-car))))

(defun tome-test-taken (command)
  "Run COMMAND, then return what each cursor selects, and put point and
the region back."
  (transient-mark-mode 1)
  (let ((pt (point)))
    (tome-test-from-timer command)
    (prog1 (tome-test-selections)
      (when (bound-and-true-p multiple-cursors-mode) (multiple-cursors-mode 0))
      (deactivate-mark)
      (goto-char pt))))

(defmacro tome-test-at (text pos &rest body)
  "Run BODY in a text buffer holding TEXT, point at POS (a string to
find, point before it), with a hat on its first character: blue for the
word \"bravo\" and default on \"alpha\"."
  (declare (indent 2))
  `(tome-test-with-buffer ,text
       (delq nil (list (when (string-search "alpha" ,text) (list "default" ?a (1+ (string-search "alpha" ,text))))
                       (when (string-search "bravo" ,text) (list "blue" ?b (1+ (string-search "bravo" ,text))))))
     (goto-char (1+ (string-search ,pos ,text)))
     ,@body))

(defmacro tome-test-python (text pos &rest body)
  (declare (indent 2))
  `(progn
     (skip-unless (and (fboundp 'treesit-language-available-p) (treesit-language-available-p 'python)))
     (tome-test-with-buffer ,text nil
       (python-ts-mode)
       (goto-char (1+ (string-search ,pos ,text)))
       ,@body)))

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

(provide 'tome-test-helpers)
