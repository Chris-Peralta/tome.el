;;; tome-engine.el --- What Tome asks of a voice engine and of the command loop -*- lexical-binding: t -*-

;; SPDX-License-Identifier: AGPL-3.0-or-later

;;; Commentary:

;; A voice front end that runs Tome hands it its functions as it
;; starts (`tome-engine-start'); each goes in a variable here, whose
;; default lets Tome run alone, typed from M-x.  How Tome runs a call,
;; a prompt, keys and an edit are variables too, defaulting to Emacs's
;; own; a package that runs commands from outside the command loop may
;; give its functions instead (see README.md).

;;; Code:

(require 'cl-lib)
(require 'tome-define)

;;;; The engine

(defvar tome-engine--services
  '((:set-state tome-set-state-function ignore)
    (:set-speech-mode tome-set-speech-mode-function ignore)
    (:state tome-state-function tome-engine--awake)
    (:speech-mode tome-speech-mode-function tome-engine--command)
    (:dictation-available tome-dictation-available-function always)
    (:say tome-say-function tome-engine--no-engine)
    (:sayings tome-sayings-function tome-template-sayings)
    (:spoken tome-spoken-function identity)
    (:base tome-base-function tome-engine--base)
    (:words-changed tome-words-changed-function ignore)
    (:show-history tome-show-history-function tome-engine--no-engine))
  "Each service a voice front end gives Tome: (KEY VARIABLE DEFAULT).")

(defun tome-engine--awake () 'awake)
(defun tome-engine--command () 'command)
(defun tome-engine--no-engine (&rest _) (user-error "No voice engine runs Tome"))

(defun tome-engine--base ()
  "The base values Tome's own definitions give the letters, numbers and
ordinals."
  (mapcar (lambda (table) (cons table (mapcar (pcase-lambda (`(,word . ,value)) (cons (symbol-name word) value))
                                              (tome-vocabulary-get table))))
          '(letters numbers ordinals)))

(defvar tome-set-state-function #'ignore "The engine's: set its state, `awake' or `asleep'.")
(defvar tome-set-speech-mode-function #'ignore "The engine's: set its speech mode.")
(defvar tome-state-function #'tome-engine--awake "The engine's: its state.")
(defvar tome-speech-mode-function #'tome-engine--command
  "The engine's: its speech mode, `command', `dictation' or `mixed'.")
(defvar tome-dictation-available-function #'always "The engine's: whether it can take dictation.")
(defvar tome-say-function #'tome-engine--no-engine "The engine's: run words as if said.")
(declare-function tome-template-sayings "tome-registry" (name))
(defvar tome-sayings-function #'tome-template-sayings
  "The engine's: how to say an action or command, a list, or nil.")
(defvar tome-spoken-function #'identity "The engine's: how a word list's entry is said.")
(defvar tome-base-function #'tome-engine--base
  "The engine's: an alist from `letters', `numbers' and `ordinals' to
\(WORD . VALUE) entries.")
(defvar tome-words-changed-function #'ignore "The engine's: hear the slots' words again.")

(defvar tome-speech-mode-change-hook nil
  "Run when the engine's speech mode changes.")

(defvar tome-engine--hook nil "The engine's speech mode hook Tome added to.")

(defun tome-engine--speech-mode-changed ()
  (run-hooks 'tome-speech-mode-change-hook))

(defvar tome-engine-started nil "Whether a voice front end runs Tome.")

(defvar tome-show-history-function #'tome-engine--no-engine
  "The engine's: show what was heard and how each command went.")

(defvar tome-engine-start-hook nil "Run once a front end started Tome.")
(defvar tome-engine-stop-hook nil "Run once a front end stopped Tome.")

(defun tome-engine-start (services)
  "Take the engine's SERVICES, a plist."
  (setq tome-engine-started t)
  (pcase-dolist (`(,key ,variable ,default) tome-engine--services)
    (set variable (or (plist-get services key) default)))
  (when tome-engine--hook
    (remove-hook tome-engine--hook #'tome-engine--speech-mode-changed))
  (setq tome-engine--hook (plist-get services :speech-mode-change))
  (when tome-engine--hook
    (add-hook tome-engine--hook #'tome-engine--speech-mode-changed))
  (run-hooks 'tome-engine-start-hook))

(defun tome-engine-stop ()
  "Put back what `tome-engine-start' took."
  (setq tome-engine-started nil)
  (pcase-dolist (`(,_ ,variable ,default) tome-engine--services)
    (set variable default))
  (when tome-engine--hook
    (remove-hook tome-engine--hook #'tome-engine--speech-mode-changed)
    (setq tome-engine--hook nil))
  (run-hooks 'tome-engine-stop-hook))

(defun tome-state () (funcall tome-state-function))
(defun tome-speech-mode () (funcall tome-speech-mode-function))
(defun tome-set-state (state) (funcall tome-set-state-function state))
(defun tome-set-speech-mode (mode) (funcall tome-set-speech-mode-function mode))

(defun tome-sayings (name)
  "How to say NAME, the action or command."
  (or (funcall tome-sayings-function name) (list name)))

(defun tome-spoken (entry) (funcall tome-spoken-function entry))

(defun tome-base (table word)
  "The value of WORD, a string, in the base TABLE: `letters', `numbers'
or `ordinals'."
  (cdr (assoc word (alist-get table (funcall tome-base-function)))))

(defun tome-words-changed () (funcall tome-words-changed-function))

;;;; The command loop

(defun tome-engine--keys (&rest events)
  (setq unread-command-events (append unread-command-events events)))

(defun tome-engine--call-with-text (command text &optional done)
  (minibuffer-with-setup-hook
      (lambda ()
        (delete-minibuffer-contents)
        (insert text)
        (when (or (not minibuffer-completion-table)
                  (not minibuffer-completion-confirm)
                  (test-completion text minibuffer-completion-table minibuffer-completion-predicate))
          (push ?\r unread-command-events)))
    (tome-engine--then done (lambda () (tome-interactively command)))))

(defun tome-engine--then (done fn)
  "Call FN, then DONE, if any, with the error it signaled or nil."
  (let ((failed nil) result)
    (condition-case err (setq result (funcall fn))
      (t (setq failed err)))
    (when done (funcall done failed))
    (if failed (signal (car failed) (cdr failed)) result)))

(defun tome-engine--call (fn &optional done) (tome-engine--then done fn))

(defun tome-engine--prompt (command &optional done)
  (tome-engine--then done (lambda ()
                            (let ((name (symbol-name command)))
                              (minibuffer-with-setup-hook (lambda () (insert name))
                                (call-interactively #'execute-extended-command))))))

(defun tome-engine--edit (buffers fn)
  "Call FN as one undo step in each of BUFFERS, or the current buffer."
  (let* ((buffers (or buffers (list (current-buffer))))
         (group (progn (dolist (b buffers) (with-current-buffer b (undo-boundary)))
                       (mapcan #'prepare-change-group buffers))))
    (activate-change-group group)
    (unwind-protect (funcall fn)
      (setq group (seq-filter (lambda (entry) (buffer-live-p (car entry))) group))
      (accept-change-group group)
      (undo-amalgamate-change-group group)
      (dolist (b buffers)
        (when (buffer-live-p b) (with-current-buffer b (undo-boundary)))))))

(defcustom tome-call-function #'tome-engine--call
  "Function of FN and an optional DONE that calls FN as a command, so
that it may prompt and \\[keyboard-quit] quits it, then DONE with the
error it signaled or nil.  By default it calls FN at once."
  :type 'function
  :group 'tome)

(defcustom tome-prompt-function #'tome-engine--prompt
  "Function of a COMMAND and an optional DONE that opens \\[execute-extended-command]
with COMMAND filled in, then calls DONE.  By default at once."
  :type 'function
  :group 'tome)

(defcustom tome-keys-function #'tome-engine--keys
  "Function of EVENTS that has the command loop read them.  By default
they are added to `unread-command-events'."
  :type 'function
  :group 'tome)

(defcustom tome-call-with-text-function #'tome-engine--call-with-text
  "Function of COMMAND, TEXT and an optional DONE that calls COMMAND with
TEXT typed at its first prompt, which exits when the prompt takes any
text or TEXT completes exactly.  By default at once."
  :type 'function
  :group 'tome)

(defcustom tome-edit-function #'tome-engine--edit
  "Function of BUFFERS and FN that calls FN as one edit of BUFFERS, or,
with BUFFERS nil, of every buffer FN changes.  By default one undo step
in each of BUFFERS, or with BUFFERS nil in the current buffer only."
  :type 'function
  :group 'tome)

(defcustom tome-undo-function #'undo-only
  "Command that undoes the last voice command, and again the one before."
  :type 'function
  :group 'tome)
(defcustom tome-redo-function #'undo-redo "Command that redoes what was undone."
  :type 'function
  :group 'tome)

(defvar tome-engine--done nil
  "While a voice command runs, the function to call when it has run, as
the call functions take it, or nil.")

(defun tome-engine--take-done ()
  "The running voice command's DONE, once: a later call has none."
  (prog1 tome-engine--done (setq tome-engine--done nil)))

(defun tome-call (fn)
  "Call FN as a command, through `tome-call-function'."
  (funcall tome-call-function fn (tome-engine--take-done)))

(defun tome-prompt (command)
  "Open \\[execute-extended-command] with COMMAND, through `tome-prompt-function'."
  (funcall tome-prompt-function command (tome-engine--take-done)))

(defun tome-keys (&rest events)
  "Have the command loop read EVENTS, through `tome-keys-function'."
  (apply tome-keys-function events))

(defun tome-call-with-text (command text &optional edits)
  "Call COMMAND with TEXT at its first prompt, through
`tome-call-with-text-function'.  With EDITS, what it changes is one edit."
  (funcall tome-call-with-text-function
           (if edits
               (lambda () (interactive) (tome-edit nil (lambda () (tome-interactively command))))
             command)
           text (tome-engine--take-done)))

(defun tome-edit (buffers fn)
  "Call FN as one edit of BUFFERS, through `tome-edit-function'."
  (funcall tome-edit-function buffers fn))

(defun tome-press (key)
  "Press KEY in the active minibuffer.  Return nil when there is none."
  (when (active-minibuffer-window)
    (tome-keys key)
    t))

(defvar tome--called nil
  "The command a voice command called last.")

(defun tome-interactively (command)
  "Call COMMAND interactively, or the command remapped in its place, as
the command the command loop runs, so `last-command' and repeat maps
see it."
  (let ((command (or (command-remapping command) command)))
    (setq this-command command real-this-command command tome--called command)
    (call-interactively command)))

(defun tome-call-command (command &optional count edits)
  "Call COMMAND as a command, with COUNT as its prefix argument, or else
the one typed before.  With EDITS, what it changes is one edit."
  (let ((arg (or count current-prefix-arg)))
    (tome-call (lambda ()
                 (funcall (if edits (lambda (fn) (tome-edit nil fn)) #'funcall)
                          (lambda ()
                            (let ((current-prefix-arg arg))
                              (tome-interactively command))))))))

(defun tome-trim (stack length)
  "Keep the newest LENGTH entries of STACK, a symbol."
  (when-let* ((cut (nthcdr (1- length) (symbol-value stack))))
    (setcdr cut nil)))

(provide 'tome-engine)
;;; tome-engine.el ends here
