;;; tome-test-helpers.el --- Shared test utilities -*- lexical-binding: t -*-

(require 'ert)
(require 'tome)
(require 'tome-ert)

(defconst tome-test-tome-dir
  (expand-file-name "../" (file-name-directory (or load-file-name buffer-file-name)))
  "Tome's directory, which holds its words, docs and test data.")

;; Said words run as the record says a front end handed them to Tome.
(tome-ert-use (expand-file-name "test/commands.eld" tome-test-tome-dir))

(defvar tome-test-state 'awake)
(defvar tome-test-speech-mode 'command)
(defvar tome-test-dictation-available t)

(defvar tome-test-isolated
  '((tome-test-state . awake) (tome-test-speech-mode . command) (tome-test-dictation-available . t))
  "Each variable of the front end's state a test starts with its own
binding of, and the value.")

(defun tome-test-say (text)
  "Say TEXT as typed words: from Lisp at once, as a phrase answering a
running command, interactively from the command loop."
  (interactive "sSay: ")
  (let ((tome-ert--now (not (called-interactively-p 'any))))
    (tome-ert-say text)))

(defun tome-test-say-later (text)
  "Say TEXT for the command loop to run, as a phrase opening a prompt is."
  (let ((tome-ert--now nil))
    (tome-ert-say text)))

(defvar tome-test-services
  (list :set-state (lambda (state) (setq tome-test-state state))
        :set-speech-mode (lambda (mode) (setq tome-test-speech-mode mode)
                           (run-hooks 'tome-speech-mode-change-hook))
        :state (lambda () tome-test-state)
        :speech-mode (lambda () tome-test-speech-mode)
        :dictation-available (lambda () tome-test-dictation-available)
        :say (lambda (text) (tome-test-from-timer text)))
  "A voice front end's services, as tests give them when none runs.")

(unless tome-engine-started (tome-engine-start tome-test-services))

(defun tome-test-reported-p (said messages)
  "Whether one of MESSAGES reports SAID, after the front end's prefix."
  (seq-some (lambda (m) (string-match-p (concat "\\`[a-z-]+: " (regexp-quote said) "\\'") m)) messages))

(defun tome-test-reported-prefix-p (said messages)
  "Whether one of MESSAGES reports something starting with SAID."
  (seq-some (lambda (m) (string-match-p (concat "\\`[a-z-]+: " (regexp-quote said)) m)) messages))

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
           (cl-progv (mapcar #'car tome-test-isolated) (mapcar #'cdr tome-test-isolated)
            (let ((tome-hats-test-map ,hats)
                 (tome-flash-duration 0)
                 (tome-dictate-next nil)
                 (tome--recent nil)
                 (unread-command-events nil)
                 (this-command nil)
                 (tome--that nil))
             ,@body)))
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
(tome-events-mode 1)

(defun tome-test--command-loop (&rest during-prompt)
  "Let the command loop handle queued events, saying DURING-PROMPT in any prompt."
  (let ((say (lambda () (apply #'tome-test-from-timer during-prompt))))
    (add-hook 'minibuffer-setup-hook say 90)
    (setq tome-test--repeatable last-repeatable-command)
    (push 'tome-test-restore unread-command-events)
    (unwind-protect (condition-case nil (execute-kbd-macro [tome-test-end]) (quit nil))
      (remove-hook 'minibuffer-setup-hook say))))

(defun tome-test-from-timer (&rest commands)
  "Say COMMANDS from timers, as a process filter would hand them on, each
followed by the command loop when Emacs waits for a command."
  (dolist (c commands)
    (let ((done nil))
      (run-at-time 0 nil (lambda () (unwind-protect (tome-ert-say c) (setq done t))))
      (while (not done) (accept-process-output nil 0.01))
      (unless this-command (tome-test--command-loop)))))

(defun tome-test-reports (&rest commands)
  "The messages saying COMMANDS from timers shows, newest first."
  (let (messages)
    (cl-letf (((symbol-function 'message)
               (lambda (fmt &rest args) (when fmt (push (apply #'format fmt args) messages)))))
      (apply #'tome-test-from-timer commands))
    messages))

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

(provide 'tome-test-helpers)
