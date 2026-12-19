;;; tome-registry.el --- Tome's actions and commands, and running them -*- lexical-binding: t -*-

;; SPDX-License-Identifier: AGPL-3.0-or-later

;;; Commentary:

;; The registry of actions and commands: those `tome-define-command' and
;; `tome-define-action' make, the rows of `tome-define-commands', the
;; families of `tome-define-family', and the slots filled at runtime.
;; `tome-run' runs a voice command a front end hands it.

;;; Code:

(require 'cl-lib)
(require 'tome-define)
(require 'tome-engine)
(require 'tome-compat-edit)

;;;; Registries

(defvar tome--actions nil
  "Alist of (NAME . PROPERTIES), the actions a command set registered.")

(defvar tome--commands nil
  "Alist of (NAME . PROPERTIES), the commands `tome-define-command' made.")

(eval-and-compile
  (defun tome--say-symbol (name)
    "The command that runs NAME from M-x: tome-say-NAME, with dashes for\nspaces."
    (intern (concat "tome-say-" (string-replace " " "-" name))))

  (defun tome--handler-symbol (name)
    (intern (concat "tome--say-" (string-replace " " "-" name))))

  (defun tome--lax-arglist (arglist)
    "ARGLIST taking, and ignoring, any keywords it does not name."
    (cond ((memq '&allow-other-keys arglist) arglist)
          ((memq '&key arglist) (append arglist '(&allow-other-keys)))
          (t (append arglist '(&key &allow-other-keys)))))

  (defun tome--definition (registry name arglist docstring body)
    "Code defining NAME's handler, its command `tome--say-symbol', and
registering them in REGISTRY with the properties BODY starts with."
    (let ((handler (tome--handler-symbol name))
          (words (and (eq registry 'tome--commands)
                      (seq-some (lambda (a) (and (symbolp a) (not (memq a '(&key count))))) arglist)))
          props)
      (while (keywordp (car body))
        (push (pop body) props)
        (push (pop body) props))
      ;; `find-function' finds the command by its property in Emacs 31,
      ;; and in Emacs 30 by expanding this to the defalias.
      `(progn
         (cl-defun ,handler ,(tome--lax-arglist arglist) ,docstring ,@body)
         (defalias ',(tome--say-symbol name)
           (tome--say-command ',registry ,name ,(and words t)) ,docstring)
         (tome--register ',registry ,name
                            (list :function #',handler
                                  :command (tome--said-command ,name ,docstring)
                                  ,@(nreverse props)))
         (put ',(tome--say-symbol name) 'find-function-type-alist '((nil . tome--find-definition)))))))

(defun tome--say-command (registry name needs-words)
  "The body of NAME's command, which runs NAME from REGISTRY as
`tome--say-interactively' says.  With NEEDS-WORDS it refuses, since
only speech fills its arguments."
  (lambda (&optional arg)
    (interactive "P")
    (tome--say-interactively registry name arg needs-words)))

(defun tome--said-command (name doc)
  "Finish NAME's command `tome--say-symbol', documented by DOC, and
return it."
  (let ((fn (tome--say-symbol name)))
    (put fn 'tome-name name)
    (put fn 'function-documentation `(tome--say-doc ,doc ,name))
    (when tome-engine-started (tome-run-once (list fn) t))
    fn))

(defun tome--say-commands ()
  "Every command `tome--said-command' finished."
  (let (commands)
    (mapatoms (lambda (s) (when (get s 'tome-name) (push s commands))))
    commands))

(defvar tome--front-end-commands nil
  "The voice front end's commands `tome-run' marked to run once.")

(defun tome--run-say-commands-once ()
  "Have multiple-cursors run each voice command once, not at each cursor."
  (tome-run-once (append '(tome-replay tome-replay-saying) (tome--say-commands)) t))

(defun tome--run-say-commands-at-each-cursor ()
  (tome-run-once (append '(tome-replay tome-replay-saying) tome--front-end-commands (tome--say-commands)) nil)
  (setq tome--front-end-commands nil))

(add-hook 'tome-engine-start-hook #'tome--run-say-commands-once)
(add-hook 'tome-engine-stop-hook #'tome--run-say-commands-at-each-cursor)

(defun tome--define-say (registry name doc &optional needs-words)
  "Define NAME's command `tome--say-symbol', documented by DOC, which runs
NAME from REGISTRY.  With NEEDS-WORDS it refuses.  Return the command."
  (defalias (tome--say-symbol name) (tome--say-command registry name needs-words) doc)
  (tome--said-command name doc))

(defun tome--say-doc (doc name)
  "DOC, then how to say NAME, as `tome-spoken-forms' has it now."
  (concat doc "\n\nSay: " (string-join (tome-sayings name) "\n     ")))

(defun tome--say-interactively (registry name arg needs-words)
  "Run NAME from REGISTRY as a command: under `repeat', the words last
spoken for it again; otherwise an action on the selection or the cursor,
or a command with ARG as its count, refusing with NEEDS-WORDS."
  (let ((fn (tome--say-symbol name)))
    (cond ((and (eq real-this-command 'repeat) (eq (car tome--spoken) fn))
           (tome--dispatch (cdr tome--spoken)))
          (needs-words (user-error "`%s' takes words; say it instead" fn))
          (t (with-current-buffer (window-buffer (selected-window))
               (tome--dispatch (if (eq registry 'tome--actions)
                                   (list :action name)
                                 (append (list :command name) (and arg (list :count (prefix-numeric-value arg)))))))))))

(defun tome--find-definition (fn)
  "Move to the definition that made FN in this buffer, for
`find-function'."
  (re-search-forward (format "^([^ ()]+-define-[a-z]+ %S" (get fn 'tome-name)) nil t))

(defun tome--register (registry name props)
  (when (assoc name (symbol-value (if (eq registry 'tome--actions) 'tome--commands 'tome--actions)))
    (error "tome: %S is both an action and a command" name))
  (setf (alist-get name (symbol-value registry) nil nil #'equal) props))

(defmacro tome-define-command (name arglist docstring &rest body)
  "Define the command NAME, the words the vocabulary names it by, and the
command `tome--say-symbol' names, whose prefix argument is the count.  BODY
takes the keywords ARGLIST names from the fields the grammar fills, such
as :count, and signals a `user-error' to refuse.  Returning `ignored'
reports the command ignored.  BODY may start with properties, a command
set's own or:
  :history nil   neither `repeat' nor a macro records it"
  (declare (indent 2) (doc-string 3))
  (tome--definition 'tome--commands name arglist docstring body))

(defun tome--action (name &optional property)
  "The properties of action NAME, or its PROPERTY."
  (let ((props (cdr (assoc name tome--actions))))
    (if property (plist-get props property) props)))

(defun tome--command (name)
  "The properties of command NAME."
  (cdr (assoc name tome--commands)))

(defvar tome--tables nil
  "Alist of (TABLE . NAMES), what `tome--register-table' registered.")

(defun tome--register-table (table registry entries function doc)
  "Register ENTRIES, each (SPOKEN COMMAND . OPTIONS), in REGISTRY in place
of what TABLE, a symbol, registered before.  Each is SPOKEN's command,
FUNCTION of COMMAND and OPTIONS, documented by DOC formatted with
COMMAND, with OPTIONS as its properties."
  (dolist (name (alist-get table tome--tables))
    (set registry (assoc-delete-all name (symbol-value registry))))
  (setf (alist-get table tome--tables) nil)
  (pcase-dolist (`(,spoken ,command . ,options) entries)
    (when (or (tome--action spoken) (tome--command spoken))
      (error "tome: %S already means something" spoken))
    (let ((handler (tome--handler-symbol spoken))
          (doc (format doc command)))
      (defalias handler (funcall function command options) doc)
      (tome--register registry spoken (append (list :function handler :calls command
                                                       :command (tome--define-say registry spoken doc))
                                                 options)))
    (push spoken (alist-get table tome--tables))))

;;;; Commands defined at runtime

(defun tome--register-command-rows (table entries)
  "Register ENTRIES, each (SPOKEN COMMAND . OPTIONS), for TABLE as commands
that call COMMAND.  A count said after one is its prefix argument.  With
the option :text FN, the words dictated after it, as FN returns them,
are typed at its first prompt (see `tome-call-with-text').
With :edits t, what COMMAND changes is one voice command for \"scratch
that\"."
  (tome--register-table table 'tome--commands entries
                           (lambda (command options)
                             (let ((typed (plist-get options :text))
                                   (edits (plist-get options :edits)))
                               (cl-function
                                (lambda (&key count text &allow-other-keys)
                                  (if typed
                                      (tome-call-with-text command (funcall typed text) edits)
                                    (tome-call-command command count edits))))))
                           "Call `%s'."))

(defvar tome--command-conditions nil
  "Alist of (TABLE . CONDITION), the tables of `tome-define-commands'.")

(defvar tome--action-conditions nil
  "Alist of (TABLE . CONDITION), the tables of actions a command set
registered with `tome--register-table', heard while CONDITION holds.")

(defvar tome--families nil
  "Alist of (MODE SPOKEN PREFIX SOURCE), the families of
`tome-define-family' whose mode has not been on yet.")

(defun tome-define-commands (table entries &rest options)
  "Make each of ENTRIES, (SPOKEN COMMAND . OPTIONS), a voice command that
calls COMMAND interactively, or the command remapped in its place, with
the options `tome--register-command-rows' takes; :count t lets a
count, its prefix argument, follow it.  They replace what TABLE, a
symbol, defined before.  With :when CONDITION they are heard only while
CONDITION holds in the selected window's buffer: a symbol names a mode,
major or minor, and a function is called with no arguments.  SPOKEN
must not already mean something."
  (tome--register-command-rows table entries)
  (setf (alist-get table tome--command-conditions) (plist-get options :when))
  (tome--update-slots))

(defun tome-define-family (spoken mode prefix &rest options)
  "Make the commands in MODE's keymap whose names start with PREFIX voice
commands while MODE is on: SPOKEN and the rest of the name, so with
\"merge\", `smerge-mode' and \"smerge-\", `smerge-keep-upper' is
\"merge keep upper\".  :map names the keymap's variable, MODE-map by
default.  For a mode whose keymap is empty, :commands gives the commands
instead, or t for every command named with PREFIX.  The commands are
read when MODE is first on, and skip names that already mean something."
  (tome--register-command-rows mode nil)
  (setq tome--command-conditions (assq-delete-all mode tome--command-conditions))
  (setf (alist-get mode tome--families)
        (list spoken prefix (or (plist-get options :commands) (plist-get options :map)
                                (intern (format "%s-map" mode))))))

(defvar tome-command-spoken-function
  (lambda (name) (and (string-match-p "\\`[a-z]+\\(-[a-z]+\\)*\\'" name) (string-replace "-" " " name)))
  "Function from part of a command's name to the words a family says it
with, or nil when it says none.")

(defun tome-family-entries (spoken prefix source)
  "Entries (SPOKEN COMMAND) for the commands named with PREFIX in SOURCE:
a keymap variable, a list of commands, or t for every command."
  (let (entries)
    (cl-flet ((add (command)
                (when (and (symbolp command) (commandp command)
                           (string-prefix-p prefix (symbol-name command)))
                  (when-let* ((rest (funcall tome-command-spoken-function (substring (symbol-name command) (length prefix)))))
                    (cl-pushnew (list (concat spoken " " rest) command) entries :test #'equal :key #'car)))))
      (cl-labels ((walk (keymap)
                    (map-keymap (lambda (_ binding) (if (keymapp binding) (walk binding) (add binding)))
                                keymap)))
        (cond ((eq source t) (mapatoms #'add))
              ((consp source) (mapc #'add source))
              ((boundp source) (walk (symbol-value source))))))
    (sort entries (lambda (a b) (string< (car a) (car b))))))

(defun tome--holds-p (condition)
  (cond ((null condition) t)
        ((symbolp condition) (if (boundp condition) (symbol-value condition) (derived-mode-p condition)))
        (t (funcall condition))))

(defvar tome--slot-providers nil
  "Alist of (SLOT . FUNCTION), the slots of `tome-define-slot', which a
voice engine fills with FUNCTION's words.")

(defvar tome--row-slots nil
  "Alist of (SLOT . KIND), the slots `tome-define-slot' fills with rows.")

(defvar tome-command-set)

(defun tome-define-slot (slot &rest options)
  "Fill the vocabulary's SLOT, a string, with the words the function
:words returns, called with no arguments in the selected window's buffer
before each voice command is parsed and after each command.  A slot
whose words change only on an event may return a list it keeps.
With :rows KIND instead, fill it with the words of the rows and
families heard here: KIND is `commands', `counts' (commands that take
a count) or `actions'.  A slot defined after the voice front end
started Tome is heard once it starts Tome again."
  (let ((kind (plist-get options :rows)))
    (setf (alist-get slot tome--row-slots nil t #'equal) kind)
    (setf (alist-get slot tome--slot-providers nil nil #'equal)
          (if kind (lambda () (tome--heard-words kind)) (plist-get options :words))))
  (when (boundp 'tome-command-set)
    (setq tome-command-set (plist-put tome-command-set :slots (copy-sequence tome--slot-providers))))
  (tome-words-changed))

(defun tome--row-slot-words (rows)
  "The row slots filled from ROWS, an alist from each kind to its words."
  (mapcar (pcase-lambda (`(,slot . ,kind)) (cons slot (alist-get kind rows))) (reverse tome--row-slots)))

(defun tome--update-slots ()
  "Load the families whose mode is on in the selected window's buffer,
and have the engine hear the slots' words again."
  (tome--load-families)
  (tome-words-changed))

(defun tome--load-families ()
  (with-current-buffer (window-buffer (selected-window))
    (dolist (family (copy-sequence tome--families))
      (when (tome--holds-p (car family))
        (tome--load-family family)))))

(defun tome-slot-words (slot)
  "The words of SLOT, a string: its provider's, or the vocabulary's."
  (if-let* ((provider (cdr (assoc slot tome--slot-providers))))
      (with-current-buffer (window-buffer (selected-window)) (funcall provider))
    (tome-vocabulary-get 'slots (intern slot))))

(defvar tome--slots nil
  "Every slot while help gathers many sayings, so it is built once.")

(defun tome-slots ()
  "Every slot, as an alist of (NAME-STRING . WORDS)."
  (or tome--slots (tome--build-slots)))

(defun tome--build-slots ()
  (let ((slots (mapcar (lambda (s) (symbol-name (car s))) (tome-vocabulary-get 'slots))))
    (mapcar (lambda (name) (cons name (tome-slot-words name)))
            (append slots (mapcar (lambda (c) (symbol-name (car c))) (tome-vocabulary-get 'copies))))))

(defun tome--said-template (template)
  "TEMPLATE as said: each {literal} after `tome-spoken', and each
one-word slot that only joins, as <pasted>, as its word."
  (let ((meanings (tome-vocabulary-get 'meanings))
        (slots (tome-slots)))
    (replace-regexp-in-string
     "<\\([^>]*\\)>"
     (lambda (m)
       (let* ((slot (substring m 1 -1))
              (words (cdr (assoc slot slots))))
         (if (and words (null (cdr words))
                  (not (assq (intern slot) (alist-get 'commands meanings)))
                  (not (member slot (alist-get 'actions meanings)))
                  (not (assq (intern slot) (alist-get 'fields meanings))))
             (tome-spoken (car words))
           m)))
     (replace-regexp-in-string "{\\([^}]*\\)}" (lambda (m) (tome-spoken (substring m 1 -1))) template t t)
     t t)))

(defun tome--names-p (template slot meanings)
  "Whether SLOT names the action or command in TEMPLATE: the first
action slot, or without one the first {literal} or command slot."
  (let* ((actions (alist-get 'actions meanings))
         (in (lambda (slots text) (seq-some (lambda (s) (string-search (format "<%s>" s) text)) slots)))
         (before (substring template 0 (string-search (format "<%s>" slot) template))))
    (if (member slot actions)
        (not (funcall in actions before))
      (not (or (funcall in actions template)
               (string-search "{" before)
               (funcall in (mapcar (lambda (c) (symbol-name (car c))) (alist-get 'commands meanings)) before))))))

(defun tome-template-sayings (name)
  "How to say the action or command NAME, from Tome's templates in their
order: each with a slot that names it, with the slot's words for it, or
with NAME as a {literal}."
  (let* ((meanings (tome-vocabulary-get 'meanings))
         (templates (delete-dups (mapcan (lambda (v) (copy-sequence (tome-vocabulary-get 'templates v)))
                                         '(awake dictation))))
         ;; A target that takes text, as "seek <text>" does, is said as <target> is.
         (searches (mapcan (lambda (r) (unless (equal (cdr r) "") (list (symbol-name (car r)))))
                           (alist-get 'targets meanings)))
         (naming (mapcan (pcase-lambda (`(,slot . ,words))
                           (let ((head (alist-get (intern slot) (alist-get 'commands meanings))))
                             (cond ((equal head name) (list (cons slot (format "<%s>" slot))))
                                   ((and (or (equal head "") (member slot (alist-get 'actions meanings)))
                                         (member name words))
                                    (list (cons slot (tome-spoken name)))))))
                         (tome-slots)))
         sayings)
    (dolist (template templates)
      (pcase-dolist (`(,slot . ,said) naming)
        (when (and (string-search (format "<%s>" slot) template)
                   (tome--names-p template slot meanings)
                   (not (seq-some (lambda (r) (string-search (format "<%s>" r) template)) searches)))
          (push (tome--said-template (string-replace (format "<%s>" slot) said template)) sayings)))
      (when (string-search (format "{%s}" name) template)
        (push (tome--said-template template) sayings)))
    (nreverse (delete-dups sayings))))

(defun tome--heard-words (kind)
  "The words of KIND from the conditional tables heard here."
  (tome--load-families)
  (alist-get kind (tome--conditional-words (lambda (_ condition) (tome--holds-p condition)))))

(defun tome--family-rows (family)
  "The rows of FAMILY, an entry of `tome--families', whose words mean
nothing yet."
  (pcase-let ((`(,_ ,spoken ,prefix ,source) family))
    (seq-remove (lambda (e) (or (tome--action (car e)) (tome--command (car e))))
                (tome-family-entries spoken prefix source))))

(defun tome--load-family (family)
  "Register the commands of FAMILY, an entry of `tome--families'."
  (let ((mode (car family)))
    (setq tome--families (assq-delete-all mode tome--families))
    (tome--register-command-rows mode (tome--family-rows family))
    (setf (alist-get mode tome--command-conditions) mode)))

(defun tome--conditional-words (keep)
  "The words of the conditional tables for which KEEP of the table and its
condition holds, as an alist from each kind of `tome-define-slot''s
:rows to their sorted words."
  (let (commands counts actions)
    (pcase-dolist (`(,table . ,condition) tome--command-conditions)
      (when (funcall keep table condition)
        (dolist (word (alist-get table tome--tables))
          (if (plist-get (tome--command word) :count) (push word counts) (push word commands)))))
    (pcase-dolist (`(,table . ,condition) tome--action-conditions)
      (when (funcall keep table condition)
        (setq actions (append (alist-get table tome--tables) actions))))
    (list (cons 'commands (sort commands #'string<))
          (cons 'counts (sort counts #'string<))
          (cons 'actions (sort actions #'string<)))))


(defun tome-slot-candidates ()
  "The fills of the row slots that may be heard here next: one for each
conditional table not heard here, and each family not read yet, as
heard once its condition holds."
  (with-current-buffer (window-buffer (selected-window))
    (append
     (cl-loop for (table . condition) in (append tome--command-conditions tome--action-conditions)
              when (and (alist-get table tome--tables) (not (tome--holds-p condition)))
              collect (tome--row-slot-words
                       (tome--conditional-words (lambda (tb c) (or (eq tb table) (tome--holds-p c))))))
     (cl-loop for family in tome--families
              for source = (nth 3 family)
              when (and (not (tome--holds-p (car family)))
                        (or (eq source t) (consp source) (boundp source)))
              collect (let* ((rows (tome--conditional-words (lambda (_ c) (tome--holds-p c))))
                             (commands (assq 'commands rows)))
                        (setcdr commands (sort (append (mapcar #'car (tome--family-rows family)) (cdr commands))
                                               #'string<))
                        (tome--row-slot-words rows))))))

;;;; Running

(defvar tome-read-function #'cddr
  "Function of a command, as `tome-run' takes it, that gives the plist
after its name its handler takes.")

(defvar tome--spoken nil
  "(COMMAND . PLIST): the last voice command \"again\" and `repeat' run
again, as its say command and the command `tome-run' took.")

(defun tome--command-of (command)
  "The properties of the action or command COMMAND names."
  (tome--load-families)
  (or (if-let* ((action (plist-get command :action)))
          (tome--action action)
        (tome--command (plist-get command :command)))
      (user-error "no %s %s" (if (plist-get command :action) "action" "command")
                  (or (plist-get command :action) (plist-get command :command)))))

(defvar tome-action-function nil
  "Function of an action's name and its plist after the name that runs it.")

(defun tome--without-snapshots (command)
  "COMMAND without the hats' snapshots, so it finds hats where they are."
  (cl-loop for (k v) on command by #'cddr
           unless (memq k '(:chain-snapshot :screen-snapshot)) append (list k v)))

(defun tome--dispatch (command)
  "Run COMMAND, a plist whose first key is :action or :command.  Return
the say command that ran, or `ignored'."
  (let* ((props (tome--command-of command))
         (action (plist-get command :action))
         (result (unwind-protect
                     (if action
                         (funcall tome-action-function action (funcall tome-read-function command))
                       (apply (plist-get props :function) (funcall tome-read-function command)))
                   (unless (and (plist-member props :history) (not (plist-get props :history)))
                     (setq last-repeatable-command (plist-get props :command)
                           tome--spoken (cons (plist-get props :command) (tome--without-snapshots command)))))))
    (if (eq result 'ignored) 'ignored (plist-get props :command))))


(defvar tome--chain-snapshot nil
  "While a voice command runs, the hats its utterance named as they were
when it was heard: what `tome--snapshot-hats' gave.")

(defvar tome--screen-snapshot nil
  "While a voice command runs, the hats on the screen when its utterance
began: what `tome-hats-snapshot' gave.")

(defun tome-command-event (command)
  "An event that runs COMMAND, as `tome-run' takes it, in simulacrum's
event shape."
  (list 'tome-command nil nil (list command)))

(defun tome-say-event (text)
  "An event that has the voice engine run TEXT as if said."
  (list 'tome-say nil nil (list text)))

(defun tome-replay ()
  "Run the voice command a keyboard macro recorded."
  (interactive)
  (let ((fn (tome--dispatch (car (nth 3 last-input-event)))))
    (when (and fn (not (eq fn 'ignored)))
      (setq this-command fn real-this-command fn))))

(defun tome-replay-saying ()
  "Have the voice engine run the words a saved macro holds."
  (interactive)
  (funcall tome-say-function (car (nth 3 last-input-event))))

(defvar-keymap tome-events-map
  "<tome-command>" #'tome-replay
  "<tome-say>" #'tome-replay-saying)

(define-minor-mode tome-events-mode
  "Run the events Tome's keyboard macros hold."
  :global t :group 'tome :keymap tome-events-map)

(defun tome--record-in-macro (command props)
  "While a keyboard macro is defined, have it hold COMMAND, whose
definition has PROPS, without its hats' snapshots, rather than the
events that ran it, unless PROPS keep it out of history."
  (when (and defining-kbd-macro (not executing-kbd-macro))
    (cancel-kbd-macro-events)
    (unless (and (plist-member props :history) (not (plist-get props :history)))
      (tome-events-mode 1)
      (store-kbd-macro-event (tome-command-event (tome--without-snapshots command))))))

(defvar tome--from-command-loop nil
  "Whether the running voice command runs as the command loop's command,
from the front end's own event.")

(defun tome--from-own-event-p ()
  "Whether the command loop's command is the front end's, run from its
own event."
  (and this-command (consp last-input-event) (symbolp this-original-command)
       (eq (key-binding (vector (event-basic-type last-input-event)) t) this-original-command)))

(defun tome-run (command done)
  "Run COMMAND, as a voice front end hands it, and call DONE with nil, or
the error that refused it, once it has run, after any call or prompt it
queued.  Signal the error that refuses it at once.  Return the say
command that ran, or `ignored'."
  (let ((own (tome--from-own-event-p)))
    ;; The front end's command that ran this one runs it once, not at
    ;; each cursor.
    (when (and tome-engine-started own
               (not (memq this-original-command tome--front-end-commands)))
      (push this-original-command tome--front-end-commands)
      (tome-run-once (list this-original-command) t))
    (let* ((tome--from-command-loop own)
           (tome-engine--done done)
           (tome--chain-snapshot (plist-get command :chain-snapshot))
           (tome--screen-snapshot (plist-get command :screen-snapshot))
           (result (progn (tome--record-in-macro command (tome--command-of command))
                          (tome--dispatch command))))
      ;; Unless a call or prompt took it.
      (when tome-engine--done (funcall done nil))
      result)))

(provide 'tome-registry)
;;; tome-registry.el ends here
