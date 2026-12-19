;;; tome-controls.el --- The voice commands besides actions -*- lexical-binding: t -*-

;; SPDX-License-Identifier: AGPL-3.0-or-later

;;; Commentary:

;; Every command that is not an action on targets, each defined once
;; with `tome-define-command' under the words that name it: state
;; and modes, undo, repeat and macros, typing and keys, Emacs commands,
;; dictation, windows and tabs.

;;; Code:

(require 'cl-lib)
(require 'tome-act)
(require 'tome-commands)
(require 'tome-dictate)
(require 'tome-words)
(declare-function Info-find-file "info")

(defvar tome--recent nil
  "Phrases typed in dictation, newest first.")

(defvar tome--macros nil
  "Saved keyboard macros: (SPOKEN-NAME . EVENTS).")

(defcustom tome-macros-file (locate-user-emacs-file "tome-macros.eld")
  "File holding the voice macros \"macro save as\" names."
  :type 'file
  :group 'tome)

(defun tome-load-macros ()
  "Read the saved macros from `tome-macros-file'.  A macro saved as a
list of phrases, as before keyboard macros, says them."
  (setq tome--macros
        (mapcar (pcase-lambda (`(,name . ,macro))
                  (cons name (if (listp macro) (vconcat (mapcar #'tome-say-event macro)) macro)))
                (tome-read-saved tome-macros-file))))

(tome-define-slot "macro" :words (lambda () (mapcar #'car tome--macros)))

(defconst tome--abbreviations
  '(("argument" . "arg") ("arguments" . "args") ("attribute" . "attr") ("boolean" . "bool")
    ("buffer" . "buf") ("character" . "char") ("configuration" . "config") ("context" . "ctx")
    ("database" . "db") ("directory" . "dir") ("document" . "doc") ("environment" . "env")
    ("error" . "err") ("expression" . "expr") ("function" . "func") ("index" . "idx")
    ("information" . "info") ("initialize" . "init") ("iterator" . "iter") ("length" . "len")
    ("library" . "lib") ("maximum" . "max") ("message" . "msg") ("minimum" . "min")
    ("number" . "num") ("object" . "obj") ("parameter" . "param") ("pointer" . "ptr")
    ("previous" . "prev") ("reference" . "ref") ("request" . "req") ("response" . "resp")
    ("source" . "src") ("temporary" . "temp") ("utilities" . "utils") ("value" . "val")
    ("variable" . "var"))
  "The abbreviations Tome ships, as (SPOKEN . TEXT).")

(defcustom tome-abbreviations nil
  "Abbreviations \"brief <spoken>\" types, as (SPOKEN . TEXT), added to
and overriding those Tome ships."
  :type '(alist :key-type string :value-type string)
  :group 'tome)

(tome-define-slot "abbreviation"
                     :words (lambda ()
                              (delete-dups (mapcar #'car (append tome-abbreviations tome--abbreviations)))))

(defcustom tome-split-resize-lines 5
  "Lines or columns \"split grow\", \"split shrink\", \"split widen\" and
\"split narrow\" take without a number."
  :type 'natnum
  :group 'tome)

;;;; State and modes

(tome-define-command "wake" ()
  "Start listening for commands."
  :history nil
  (tome-set-state 'awake))

(tome-define-command "sleep now" ()
  "Stop listening for anything but the wake phrase."
  :history nil
  (tome-set-state 'asleep))

(tome-define-command "cancel cancel" ()
  "Throw the utterance away."
  :history nil
  'ignored)

(tome-define-command "command mode" ()
  "Take awake speech as commands only."
  :history nil
  (tome-set-speech-mode 'command))

(tome-define-command "dictation mode" ()
  "Type everything said, but dictation mode's commands."
  :history nil
  (tome-set-speech-mode 'dictation))

(tome-define-command "mixed mode" ()
  "Run commands, and type anything else said."
  :history nil
  (tome-set-speech-mode 'mixed))

(defun tome--force (spoken)
  "Force the language SPOKEN names in the selected buffer, or with nil
go back to its major mode's."
  (let ((name (and spoken (tome-words-language spoken))))
    (when (and name (not (tome-languages-mode name)))
      (user-error "no mode for %s here" spoken))
    (with-current-buffer (window-buffer (or (minibuffer-selected-window) (selected-window)))
      (setq tome-language name))))

(tome-define-command "force" (&key language)
  "Edit the selected buffer as LANGUAGE, as inside a code block."
  :cursorless '("force python" "sets the language everywhere" "sets it for the current buffer, and only for languages Emacs has a mode for")
  (tome--force language))

(tome-define-command "clear language mode" ()
  "Go back to the selected buffer's own language."
  (tome--force nil))

;;;; Undo, repeat and macros

(tome-define-command "scratch that" ()
  "Undo the last voice command."
  :cursorless '(nil "undoes the last thing you dictated" "with leyline, undoes the last voice command in every buffer it changed and puts point back, refusing once you've typed in one of them since; without it, undoes the last change, as `undo-only` does")
  ;; `undo' takes the change group before as this command's boundary.
  (undo-boundary)
  ;; Or `undo' would undo only in the region.
  (deactivate-mark)
  ;; So "again" repeats this command, not `undo', which would redo.
  (let ((this-command this-command))
    (funcall tome-undo-function)))

(tome-define-command "redo that" ()
  "Redo what \"scratch that\" undid."
  :cursorless '(nil "(Talon) redoes the last undo" "redoes the last \"scratch that\"; with leyline in every buffer it changed, until you say another command")
  (undo-boundary)
  (deactivate-mark)
  (let ((this-command this-command))
    (funcall tome-redo-function)))

(defun tome-show-history ()
  "Show what the voice front end heard and how each command went."
  (interactive)
  (funcall tome-show-history-function))

(defvar tome--repeated nil
  "(COMMAND . ARG): the typed command \"again\" last ran, with the prefix
argument it was typed with.")

(defun tome--calls (n fn)
  "Call FN N times, each a command of its own, the voice command done
once the last has run."
  (when (> n 0)
    (let ((done (tome-engine--take-done)))
      (dotimes (i n)
        (let ((tome-engine--done (and (= i (1- n)) done)))
          (tome-call fn))))))

(defun tome--repeat (n)
  "Run the last command N more times, typed or spoken."
  (let* ((command (if (eq last-repeatable-command 'repeat)
                      (bound-and-true-p repeat-previous-repeated-command)
                    last-repeatable-command))
         (arg (if (eq command (car tome--repeated)) (cdr tome--repeated) last-prefix-arg))
         (char (with-current-buffer (window-buffer (selected-window)) (char-before))))
    (cond ((and command (eq command (car tome--spoken)))
           (tome--calls n (lambda ()
                            (setq this-command command)
                            (tome--dispatch (cdr tome--spoken)))))
          (command
           (setq tome--repeated (cons command arg))
           (tome--calls n (lambda ()
                            (let ((current-prefix-arg arg)
                                  (last-command-event (if (eq command 'self-insert-command) char last-command-event)))
                              (setq this-command command)
                              (call-interactively command)))))
          (t (user-error "nothing to repeat")))))

(tome-define-command "repeat that" (&key count)
  "Run the last command once more, or COUNT more times."
  :history nil
  (tome--repeat (or count 1)))

(tome-define-command "again" ()
  "Run the last command once more."
  :history nil
  (tome--repeat 1))

(tome-define-command "twice" ()
  "Run the last command once more, making two."
  :history nil
  (tome--repeat 1))

(tome-define-command "times" (&key count)
  "Run the last command until it has run COUNT times."
  :history nil
  (tome--repeat (1- count)))

(tome-define-command "macro record" ()
  "Start recording a keyboard macro, as C-x (."
  :history nil
  (when defining-kbd-macro (user-error "already recording a macro"))
  (kmacro-start-macro nil))

(tome-define-command "macro stop" ()
  "Stop recording the keyboard macro, as C-x )."
  :history nil
  (unless defining-kbd-macro (user-error "not recording a macro"))
  (kmacro-end-macro nil))

(tome-define-command "macro play" (&key text)
  "Run the last keyboard macro, or the saved macro TEXT."
  :history nil
  (let ((macro (if text (cdr (assoc text tome--macros)) last-kbd-macro)))
    (unless macro (user-error "no macro to play"))
    (tome-call (lambda ()
                 (tome-events-mode 1)
                 ;; A keyboard macro reads waiting events before its own.
                 (let ((waiting unread-command-events))
                   (setq unread-command-events nil)
                   (unwind-protect (execute-kbd-macro macro)
                     (setq unread-command-events (append unread-command-events waiting))))))))

(tome-define-command "macro save" (&key text)
  "Save the last keyboard macro under the name TEXT."
  :history nil
  (unless last-kbd-macro (user-error "no macro to save"))
  (setf (alist-get text tome--macros nil nil #'equal) last-kbd-macro)
  (tome-write-saved tome-macros-file tome--macros))

;;;; Typing and keys

(tome-define-command "typed" (&key text)
  "Type the symbol's TEXT, such as \"=>\" for \"dub arrow\"."
  (tome--type-command text))

(tome-define-command "number" (&key text)
  "Type the digits TEXT."
  (tome--type-command text))

(tome-define-command "spell" (&key text)
  "Type the letters spelled."
  (tome--type-command text))

(tome-define-command "ship" (&key text)
  "Type the letters spelled, in capitals."
  (tome--type-command (upcase text)))

(tome-define-command "brief" (&key name)
  "Type the abbreviation spoken as NAME."
  (tome--type-command (cdr (assoc name (append tome-abbreviations tome--abbreviations)))))

(tome-define-command "date insert" ()
  "Type today's date, as 2026-01-31."
  (tome--type-command (format-time-string "%F")))

(tome-define-command "timestamp insert" ()
  "Type the date and time, as 2026-01-31 13:45:00."
  (tome--type-command (format-time-string "%F %T")))

(tome-define-command "padding" ()
  "Type two spaces, with point between them."
  (tome--edit (lambda () (prog1 (list (tome--type "  ")) (backward-char)))))

(tome-define-command "pad" (&key keys)
  "Type a symbol with a space on each side, as \" + \" for \"pad plus\"."
  (tome--type-command (format " %c " (tome-words-letter-char (caar keys)))))

(tome-define-command "pair" (&key name)
  "Type the paired delimiters NAME names, with point between them."
  (let ((d (tome-scopes-delimiters name)))
    (tome--edit (lambda ()
                     (prog1 (list (tome--type (concat (car d) (cdr d))))
                       (backward-char (length (cdr d))))))))

;;;; Code

(defun tome--code-command (typed)
  "Type TYPED, as `tome-code-insert' takes it, as one voice command."
  (tome--edit (lambda () (list (tome-code-insert typed)))))

(tome-define-command "math" (&key name)
  "Type an operator in the language at point, such as \" + \" for \"math
plus\" in Python."
  :cursorless '(nil "(Talon) op plus, heard where the language has the operator" "heard everywhere, refusing where the language has none of that name; Emacs Lisp gets a form, (+ )")
  (tome--code-command (tome-code-value :operators name)))

(tome-define-command "is" (&key name)
  "Type a comparison in the language at point, such as \" == \" for \"is
equal\" in Python."
  (tome--code-command (tome-code-value :comparisons name)))

(tome-define-command "put" (&key name)
  "Type a keyword in the language at point."
  :cursorless '(nil "(Talon) one or more keywords" "one keyword")
  (tome--code-command (tome-code-value :keywords name)))

(tome-define-command "type" (&key name)
  "Type a type in the language at point."
  (tome--code-command (tome-code-value :types name)))

(tome-define-command "returns" (&key name)
  "Type a function's return type in the language at point, such as
\" -> int\" in Python."
  (tome--code-command (tome-code-formatted :returns :types name)))

(tome-define-command "is type" (&key name)
  "Type a type after a name in the language at point, such as \": int\"
in Python."
  (tome--code-command (tome-code-formatted :hint :types name)))

(tome-define-command "cast to" (&key name)
  "Type a conversion to a type in the language at point, such as
\"(int)\" in C."
  (tome--code-command (tome-code-formatted :cast :types name)))

(tome-define-command "phrase" (&key name)
  "Type what the words said alone type in the language at point, such
as \"self.\" for \"self dot\" in Python."
  :cursorless '(nil "(Talon) each language's own commands, as \"self taught\" and \"state if let some\"" "words of every language's table, said alone: \"self dot\", \"if let some\"")
  (tome--code-command (tome-code-value :phrases name)))

(tome-define-command "funk" (&key name)
  "Type a call of a common function in the language at point, with point
in its arguments."
  (tome--code-command (tome-code-formatted :call :functions name)))

(tome-define-command "dot" (&key name)
  "Type a call of a common method in the language at point, such as
\".append()\" in Python, with point in its arguments."
  (tome--code-command (tome-code-formatted :method :methods name)))

(tome-define-command "import" (&key name)
  "Type an import of a common library in the language at point."
  (tome--code-command (tome-code-formatted :import :libraries name)))

(tome-define-command "include" (&key name)
  "Type an import of a common library in the language at point, as
\"import\" does."
  (tome--code-command (tome-code-formatted :import :libraries name)))

(tome-define-command "anno" (&key name)
  "Type a decorator, annotation or macro in the language at point, such
as \"@property\" in Python."
  :cursorless '(nil "(Talon) Rust's macros" "also Python's decorators and Java's annotations")
  (tome--code-command (tome-code-value :annotations name)))

(tome-define-command "raise" (&key name)
  "Type the raising of an exception in the language at point, with point
in its arguments."
  :cursorless '(nil "(Talon) Python's" "every language with exceptions")
  (tome--code-command (tome-code-formatted :raise :exceptions name)))

(tome-define-command "except" (&key name)
  "Type the catching of an exception in the language at point."
  :cursorless '(nil "(Talon) Python's" "every language with exceptions")
  (tome--code-command (tome-code-formatted :except :exceptions name)))

(tome-define-command "funky" (&key text)
  "Start a function in the language at point, named by the dictated
TEXT in the language's naming convention, with point in its parameters."
  :cursorless '(nil "(Talon) takes modifiers, as \"pub funky\"" "no modifiers")
  (tome--code-command (tome-code-function text)))

(tome-define-command "key" (&key keys)
  "Press KEYS, each a list of modifier words and a key word."
  (apply #'tome-keys (mapcar #'tome-commands-key keys)))

;;;; Emacs commands and prompts

(tome-define-command "run" (&key name)
  "Run the Emacs command spoken as NAME, prompting as M-x does."
  (when (active-minibuffer-window) (user-error "finish the current prompt first"))
  (tome-prompt (tome-commands-lookup name)))

(tome-define-command "go ahead" ()
  "Confirm the current prompt."
  (unless (tome-press ?\r) (user-error "no prompt to confirm")))

(tome-define-command "cancel" ()
  "Cancel the current prompt."
  (unless (tome-press ?\C-g) (user-error "no prompt to cancel")))

;;;; Dictation

(defcustom tome-mixed-code-names nil
  "Whether mixed mode types speech that is not a command as a name in
code, written as the language's :naming says (snake_case in Python,
camelCase in JavaScript).  Speech in strings and comments stays prose.
A command heard wrongly is then typed as a name."
  :type 'boolean
  :group 'tome)

(defun tome--prose (words raw &optional formatter)
  "Type WORDS as prose, as dictation does, RAW when already formatted,
or as FORMATTER formats them."
  (tome--edit (lambda ()
                   (let ((r (if formatter (tome-dictate-insert formatter words) (tome-dictate-prose words raw))))
                     (push (buffer-substring-no-properties (car r) (cdr r)) tome--recent)
                     (tome-trim 'tome--recent 100)
                     (list r)))))

(defun tome--naming ()
  "The formatter names take at point in mixed mode, or nil when speech
is typed as prose there, as in languages whose :naming is a prose
formatter (Markdown)."
  (when (and tome-mixed-code-names (eq (tome-speech-mode) 'mixed) (not (nth 8 (syntax-ppss))))
    (when-let* ((language (ignore-error user-error (tome-code-language)))
                (naming (or (plist-get (cdr language) :naming) "snake")))
      (unless (tome-dictate--prose-p naming) naming))))

(tome-define-command "prose" (&key text)
  "Type TEXT as prose.  In code in mixed mode, type it as a name when
`tome-mixed-code-names' says so."
  (let ((formatter (tome--naming))
        (words (string-replace "'" "" (tome-dictate-unformat text))))
    (if (and formatter (not (string-empty-p words)))
        (progn (setq tome-dictate-next nil)
               (tome--prose words nil formatter))
      (tome--prose text nil))))

(tome-define-command "dictate" (&key formatter text)
  "Type TEXT as FORMATTER formats it, or without TEXT the last kill
\(\"snake paste\"), its words unformatted unless FORMATTER is for prose."
  (let ((text (or text
                  (let ((kill (or (ignore-errors (current-kill 0 t)) (user-error "The kill ring is empty"))))
                    (if (tome-dictate--prose-p formatter) kill (tome-dictate-unformat kill))))))
    (tome--edit (lambda () (list (tome-dictate-insert formatter text))))))

(tome-define-command "spell that" (&key formatter text)
  "Type the letters spelled, formatted when FORMATTER says how."
  (tome--prose (if formatter (tome-dictate-format formatter text) text) t))

(defun tome--selected-text ()
  (unless (use-region-p) (user-error "nothing selected"))
  (buffer-substring-no-properties (region-beginning) (region-end)))

(tome-define-command "format selection" (&key formatter)
  "Reformat the selection as FORMATTER says."
  (tome--type-command (tome-dictate-format formatter (tome-dictate-unformat (tome--selected-text)))))

(tome-define-command "scratch selection" ()
  "Delete the selection."
  (tome--selected-text)
  (tome--type-command ""))

(tome-define-command "select that" ()
  "Select what the last command acted on."
  (tome--run-action "take" '(:modifiers nil :mark "that")))

(tome-define-command "before that" ()
  "Put the cursor before what the last command acted on."
  :cursorless '(nil "(Talon) moves before the last phrase, in any mode" "in dictation mode; \"front that\" while awake")
  (tome--run-action "front" '(:modifiers nil :mark "that")))

(tome-define-command "capital" ()
  "Capitalize the next phrase."
  (setq tome-dictate-next "cap"))

(tome-define-command "no cap" ()
  "Take the capital off the next phrase."
  (setq tome-dictate-next "no cap"))

(tome-define-command "no space" ()
  "Join the next phrase to the text before it."
  (setq tome-dictate-next "no space"))

(defun tome--reformat (how)
  "Capitalize the last phrase, take its capital away, or join it to the
text before it, as HOW says."
  (pcase-let ((`(,beg . ,end) (car tome--that)))
    (unless (and beg (marker-buffer beg)) (user-error "nothing to call that yet"))
    (with-current-buffer (marker-buffer beg)
      (tome--edit
       (lambda ()
         (if (equal how "no space")
             (delete-region (save-excursion (goto-char beg) (skip-chars-backward " \t") (point)) beg)
           (save-excursion
             (goto-char beg)
             (when-let* ((c (and (< (point) end) (char-after))))
               (delete-char 1)
               (insert (if (equal how "cap") (upcase c) (downcase c))))))
         (list (cons beg end)))))))

(tome-define-command "capital that" ()
  "Capitalize the last phrase."
  (tome--reformat "cap"))

(tome-define-command "no cap that" ()
  "Take the capital off the last phrase."
  (tome--reformat "no cap"))

(tome-define-command "no space that" ()
  "Join the last phrase to the text before it."
  (tome--reformat "no space"))

(defun tome--motion-target (direction n unit)
  "Where moving N UNITs (\"line\", \"word\" or \"char\") toward DIRECTION
from point ends."
  (save-excursion
    (pcase unit
      ("line" (let ((column (current-column)))
                (forward-line (if (equal direction "up") (- n) n))
                (move-to-column column)))
      ("word" (forward-word (if (equal direction "left") (- n) n)))
      ("char" (goto-char (max (point-min) (min (point-max) (+ (point) (if (equal direction "left") (- n) n)))))))
    (point)))

(defun tome--unit (spoken)
  (cond ((string-prefix-p "line" spoken) "line")
        ((string-prefix-p "word" spoken) "word")
        (t "char")))

(tome-define-command "go" (&key name count unit)
  "Move point COUNT units toward NAME, a direction."
  (deactivate-mark)
  (goto-char (tome--motion-target name (or count 1) (tome--unit unit))))

(tome-define-command "go line start" ()
  "Move point to the start of the line."
  (deactivate-mark)
  (beginning-of-line))

(tome-define-command "go line end" ()
  "Move point to the end of the line."
  (deactivate-mark)
  (end-of-line))

(tome-define-command "select" (&key name count unit)
  "Extend the selection COUNT units toward NAME, a direction."
  (let ((target (tome--motion-target name (or count 1) (tome--unit unit))))
    (unless (use-region-p) (push-mark (point) t))
    (goto-char target)
    (activate-mark)
    (setq deactivate-mark nil)))

(tome-define-command "clear" (&key name count unit)
  "Delete COUNT units toward NAME, a direction, and the selection, as
Talon extends the selection and then deletes."
  (let ((target (tome--motion-target name (or count 1) (tome--unit unit)))
        (from (if (use-region-p) (mark) (point))))
    (tome--edit (lambda ()
                     (delete-region (min from target) (max from target))
                     (list (cons (point-marker) (point-marker)))))))

(defun tome--recent-phrase (n)
  (or (nth (1- n) tome--recent) (user-error "no phrase %d" n)))

(tome-define-command "recent list" ()
  "Show the phrases dictated last, numbered."
  :cursorless '(nil "in a window" "in the echo area, the last ten")
  :history nil
  (unless tome--recent (user-error "nothing dictated yet"))
  (message "tome: %s" (string-join (seq-map-indexed (lambda (p i) (format "%d: %s" (1+ i) p))
                                                       (seq-take tome--recent 10))
                                      "  ")))

(tome-define-command "recent repeat" (&key count)
  "Type a recent phrase again: COUNT 1 is the newest."
  :history nil
  (tome--prose (tome--recent-phrase count) t))

(tome-define-command "recent copy" (&key count)
  "Copy a recent phrase to the kill ring: COUNT 1 is the newest."
  :history nil
  (kill-new (tome--recent-phrase count)))

(defun tome--add-replacement (spoken)
  "Type the selection whenever SPOKEN, or what the selection says, is
dictated."
  (let ((written (tome--selected-text)))
    (tome-dictate-add-replacement (or spoken (tome-dictate-unformat written)) written)))

(tome-define-command "copy to vocabulary" (&key text)
  "Teach dictation the selected word, said as TEXT or as it reads."
  :cursorless '("copy to vocab" "teaches the recognizer the word" "types the word when you say it, as a replacement, since the dictation model can't learn words")
  (tome--add-replacement text))

(tome-define-command "copy to replacements" (&key text)
  "Type the selection whenever TEXT is dictated."
  (tome--add-replacement text))

;;;; Windows and tabs

(defmacro tome--window-errors (&rest body)
  "Run BODY, refusing with the message of any error it signals."
  `(condition-case err (progn ,@body)
     (error (user-error "%s" (error-message-string err)))))

(defun tome-split-right ()
  "Split the selected window and select the new one on the right."
  (interactive)
  (select-window (split-window-right)))

(defun tome-split-down ()
  "Split the selected window and select the new one below."
  (interactive)
  (select-window (split-window-below)))

(defun tome-split-last ()
  "Select the previous window."
  (interactive)
  (other-window -1))

(defun tome--resize-lines ()
  (if current-prefix-arg (prefix-numeric-value current-prefix-arg) tome-split-resize-lines))

(defun tome-split-grow (lines)
  "Make the selected window LINES taller, or wider when it is full height,
by `tome-split-resize-lines' without a prefix argument."
  (interactive (list (tome--resize-lines)))
  (enlarge-window lines (window-full-height-p)))

(defun tome-split-shrink (lines)
  "Make the selected window LINES shorter, or narrower when it is full
height, by `tome-split-resize-lines' without a prefix argument."
  (interactive (list (tome--resize-lines)))
  (shrink-window lines (window-full-height-p)))

(defun tome-split-widen (columns)
  "Make the selected window COLUMNS wider, by `tome-split-resize-lines'
without a prefix argument."
  (interactive (list (tome--resize-lines)))
  (enlarge-window columns t))

(defun tome-split-narrow (columns)
  "Make the selected window COLUMNS narrower, by
`tome-split-resize-lines' without a prefix argument."
  (interactive (list (tome--resize-lines)))
  (shrink-window columns t))

(defun tome-tab-final ()
  "Select the last tab."
  (interactive)
  (tab-bar-select-tab (length (funcall tab-bar-tabs-function))))

(defconst tome--command-rows
  '(("split right" tome-split-right) ("split down" tome-split-down)
    ("split next" other-window) ("split last" tome-split-last) ("split solo" delete-other-windows)
    ("split max" maximize-window) ("split rebalance" balance-windows)
    ("split clear" delete-window) ("split flip" window-swap-states)
    ("split grow" tome-split-grow
     :cursorless ("split grow, split shrink, split widen, split narrow" "(Talon)" "five lines or columns, or as many as you say"))
    ("split shrink" tome-split-shrink)
    ("split widen" tome-split-widen) ("split narrow" tome-split-narrow)
    ("tab next" tab-next) ("tab previous" tab-previous) ("tab close" tab-close) ("tab open" tab-new)
    ("tab restore" tab-undo) ("tab duplicate" tab-duplicate) ("go tab final" tome-tab-final)
    ("mark" set-mark-command) ("go back" pop-to-mark-command) ("global go back" pop-global-mark)
    ("rectangle kill" kill-rectangle) ("rectangle copy" copy-rectangle-as-kill) ("rectangle yank" yank-rectangle)
    ("rectangle open" open-rectangle) ("rectangle clear" clear-rectangle) ("rectangle type" string-rectangle)
    ("rectangle mark" rectangle-mark-mode) ("rectangle number" rectangle-number-lines)
    ("term left" backward-sexp) ("term right" forward-sexp) ("term up" backward-up-list)
    ("term down" down-list) ("term kill" kill-sexp)
    ("transpose char" transpose-chars) ("transpose word" transpose-words) ("transpose line" transpose-lines)
    ("transpose term" transpose-sexps) ("transpose sentence" transpose-sentences)
    ("find next" tome-search-next) ("find last" tome-search-last) ("widen buffer" widen)
    ("tutorial resume" tome-tutorial-resume) ("tutorial list" tome-tutorial-list)
    ("command history" tome-show-history
     :cursorless (nil "(Talon) a list on screen" "the voice front end's list of what it heard, with how each command went"))
    ("help voxmacs" tome-help
     :cursorless (nil "help cursorless, a cheat sheet in the browser" "a help buffer of every action and command; \"help alphabet\", \"help symbols\", \"help formatters\", \"help scopes\", \"help keys\", \"help pairs\", \"help operators\", \"help reserved\" and \"help snip\" list those words, code words as typed in the language at point; M-x tome-help-functions lists the common functions, methods and libraries"))
    ("help alphabet" tome-help-alphabet) ("help symbols" tome-help-symbols)
    ("help formatters" tome-help-formatters) ("help scopes" tome-help-scopes)
    ("help keys" tome-help-keys) ("help pairs" tome-help-pairs)
    ("help operators" tome-help-operators) ("help reserved" tome-help-keywords)
    ("help snip" tome-help-snippets)
    ("debug start" tome-debug-start
     :cursorless (nil "(Talon) the editor's debugger" "edebug on the function at point in Emacs Lisp, gdb elsewhere; remap tome-debug-start for dape")))
  "The commands that call an Emacs command, as entries of
`tome-custom-commands'.")

(tome--register-command-rows 'command-rows tome--command-rows)

(tome-define-command "scroll up" (&key count)
  "Scroll the window back COUNT lines, or half a window."
  :cursorless '("scroll up, scroll down" "(Talon) scroll by the mouse wheel" "half a window, or as many lines as you say; \"page up\" and \"page down\" are keys")
  (tome--window-errors (scroll-down (or count (/ (window-body-height) 2)))))

(tome-define-command "scroll down" (&key count)
  "Scroll the window forward COUNT lines, or half a window."
  (tome--window-errors (scroll-up (or count (/ (window-body-height) 2)))))

(tome-define-command "prefix" (&key count)
  "Give the next command COUNT as its prefix argument, or C-u without one."
  :history nil
  (prefix-command-preserve-state)
  (setq prefix-arg (or count '(4))))

(tome-define-command "go split" (&key count)
  "Select window number COUNT."
  (select-window (tome-window count)))

(declare-function tome-tutorial-step "tome-tutorial" (n))

(tome-define-command "tutorial" (&key count)
  "Go to the tutorial's step COUNT, opening the tutorial."
  :cursorless '("tutorial <number>, tutorial list" "starts one of several tutorials, or lists them" "goes to a step of the one tutorial, or lists the steps")
  (tome-tutorial-step count))

(tome-define-command "go tab" (&key count)
  "Select tab number COUNT."
  (unless (<= 1 count (length (funcall tab-bar-tabs-function)))
    (user-error "No tab %d" count))
  (tab-bar-select-tab count))

;;;; Lookups and search

(defun tome--lisp-name (text)
  (string-join (split-string text) "-"))

(defun tome--search-again (backward)
  "Find the newest search string again, BACKWARD or forward, from point,
wrapping around, and leave point after it, or before it backward."
  (let* ((string (or (car search-ring) (user-error "nothing searched yet")))
         (case-fold-search (isearch-no-upper-case-p string nil))
         (search (if backward #'search-backward #'search-forward))
         (start (point)))
    (unless (or (funcall search string nil t)
                (progn (goto-char (if backward (point-max) (point-min)))
                       (funcall search string nil t)))
      (goto-char start)
      (user-error "no %s" string))
    (unless (eq start (point)) (push-mark start t))))

(defun tome-search-forward (string)
  "Search forward for STRING, wrapping around, as isearch would."
  (interactive (list (read-string "Search: ")))
  (isearch-update-ring string)
  (tome--search-again nil))

(defun tome-search-backward (string)
  "Search backward for STRING, wrapping around, as isearch would."
  (interactive (list (read-string "Search backward: ")))
  (isearch-update-ring string)
  (tome--search-again t))

(defun tome-search-next ()
  "Search forward for the last string searched."
  (interactive)
  (tome--search-again nil))

(defun tome-search-last ()
  "Search backward for the last string searched."
  (interactive)
  (tome--search-again t))

(defconst tome--lookup-rows
  '(("describe function" describe-function :text tome--lisp-name
     :cursorless ("describe function, describe variable, describe symbol, customize face, manual"
                  "(Talon) types the name at the prompt" "show it at once when the name is exact"))
    ("describe variable" describe-variable :text tome--lisp-name)
    ("describe symbol" describe-symbol :text tome--lisp-name)
    ("customize face" customize-face :text tome--lisp-name)
    ("apropos" apropos :text identity)
    ("manual" info-display-manual :text tome--lisp-name)
    ("find" tome-search-forward :text identity
     :cursorless ("find, find back, find next, find last" "(Talon) hunt this, hunt next"
                  "wrap around, as isearch does"))
    ("find back" tome-search-backward :text identity)
    ("replace" query-replace :text identity
     :cursorless (nil "(Talon) replace this" "query-replace from the dictated text, asking for the replacement"))
    ("switch buffer" switch-to-buffer :text identity)
    ("occur" occur :text identity)
    ("help search" tome-help-search :text identity))
  "The commands that take dictated text at their first prompt, as entries
of `tome-custom-commands' with :text.")

(tome--register-command-rows 'lookup-rows tome--lookup-rows)

;;;; Custom commands

(defcustom tome-custom-commands nil
  "Commands that call an Emacs command, as Talon's commands do: entries
\(SPOKEN COMMAND . OPTIONS).  \"SPOKEN\" calls COMMAND interactively, or
the command remapped in its place.  The option :edits t makes what the
command changes one voice command for \"scratch that\".  SPOKEN must not
already mean something.  For example, (\"save all\" save-some-buffers)."
  :type '(alist :key-type (string :tag "Spoken")
                :value-type (cons (function :tag "Command") (plist :tag "Options")))
  :group 'tome
  :initialize #'custom-initialize-reset
  :set (lambda (symbol value)
         (set-default symbol value)
         (tome-define-commands 'custom-commands value)))

;;;; Families

(tome-define-family "merge" 'smerge-mode "smerge-")
(tome-define-family "outline" 'outline-minor-mode "outline-")
(tome-define-family "xref" 'xref--xref-buffer-mode "xref-")

(provide 'tome-controls)
;;; tome-controls.el ends here
