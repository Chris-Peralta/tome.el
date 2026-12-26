;;; example-config.el --- Example Tome settings -*- lexical-binding: t -*-

;; Copy what you want into your init file.  `setopt' and
;; use-package's :custom both apply these at once, even while Tome
;; is listening; plain `setq' only works before Tome loads.
;;
;; incant.el hears Tome's words once this names it.
(setopt incant-command-set 'tome)

;; The shipped words were picked by measuring recognition accuracy.
;; A word you choose may be heard less reliably, or mistaken for another
;; command, so prefer words that sound unlike the rest of the vocabulary.

;;; Hats

;; Shapes besides the plain hat.  More shapes put hats on more tokens
;; but make commands longer: "chuck blue fox air".  Say "glim" for eye.
(setopt tome-hat-shapes '(fox wing frame eye))

;; Which of the five default colors are drawn.  Uncolored hats always are.
(setopt tome-hat-colors '(blue green red pink))

;; Colors besides blue, green, red, pink and yellow.
(setopt tome-hat-extra-colors '(navy apricot))

;; Your own names for styles, as Cursorless's hat_color.csv and
;; hat_shape.csv: "azure" names blue too, and "apricot" is no longer
;; said.  Tome's names were measured; yours are not.
(setopt tome-hat-color-names '(("azure" . blue) ("apricot")))
(setopt tome-hat-shape-names '(("spark" . bolt)))

;; Change how a color looks.
(with-eval-after-load 'tome-hats
  (set-face-attribute 'tome-hat-navy nil :foreground "#4060d0"))

;; Bigger hats, if small ones are hard to tell apart.
(setopt hatty-scale-factor 1.5)

;; No hats at all: name targets by scope, position and marks ("take next
;; funk", "take row twelve", "take glyph air").  The rest of this file
;; says hats, so this stays off here.
;; (setopt tome-hats nil)

;; Which styles the tokens near the cursor get, and whether hats stay
;; put or move to the best tokens, are hatty's own options.  A lower
;; penalty puts a style nearer the cursor.
(setopt hatty-color-penalties '((default . 0) (blue . 1) (green . 1) (red . 2) (pink . 2))
        hatty-shape-penalties '((default . 0) (fox . 1) (wing . 2) (frame . 2) (eye . 2))
        hatty-reallocation-priority 'stability)

;;; Words and letters

;; Rename words and phrases from the word lists: letters, actions,
;; commands, scopes, colors, shapes, symbols.  Joining words such as
;; "at" and "with" keep their words.  The new words must not already mean
;; something else, unless you rename that too.
(setopt incant-spoken-forms
        '(;; Letters
          ("air" . "alpha")
          ("bomb" . "bravo")
          ("cap" . "charlie")
          ;; Two letters swapped
          ("pit" . "sun")
          ("sun" . "pit")
          ;; An action, a modifier, a color and a command
          ("chuck" . "remove")
          ("start of" . "beginning of")
          ("pink" . "rose")
          ("scratch that" . "undo that")))

;; Actions that call an Emacs command at a target: "push down air"
;; selects air, runs `xref-find-references' there and puts the cursor
;; back; :stay t leaves it at the target.
(setopt tome-custom-actions
        '(("push down" xref-find-references)
          ("visit" xref-find-definitions :stay t)))

;; Phrases that call an Emacs command.  :edits t makes what the command
;; changes one step for "scratch that"; :count t takes a count as its
;; prefix argument: "next error three".
(defun my-insert-date ()
  (interactive)
  (insert (format-time-string "%Y-%m-%d")))

(setopt tome-custom-commands
        '(("save all" save-some-buffers)
          ("insert date" my-insert-date :edits t)
          ("fill paragraph" fill-paragraph :edits t)
          ("next error" next-error :count t)))

;; Commands heard only in some buffers, here Org's.  A table's name, the
;; first argument, is what a later call replaces.
(with-eval-after-load 'tome
  (tome-define-commands 'my-org-commands
                        '(("to do" org-todo :edits t)
                          ("archive tree" org-archive-subtree :edits t)
                          ("next heading" org-next-visible-heading :count t))
                        :when 'org-mode))

;; Every command in a mode's keymap, said with a word in front: in
;; Dired, `dired-do-rename' is "dired do rename".
(with-eval-after-load 'tome
  (tome-define-family "dired" 'dired-mode "dired-"))

;; Code scopes in a language the shipped node types miss: Nix's
;; attribute sets are maps ("take map").
(setopt tome-scopes-node-types
        '((nix ("map" . "\\`attrset_expression\\'"))))

;; Scopes whose instances are a regexp's matches on a line, with the
;; plural for "every" and counts: "take path air", "chuck two paths".
(setopt tome-custom-scopes
        '(("path" "[[:alnum:]_.~-]*/[[:alnum:]_./~-]*" "paths")))

;; Scopes and marks defined in Lisp are said by their names: "take
;; email air", "chuck line top".
(with-eval-after-load 'tome
  (tome-define-scope "email"
    :containing (lambda (_ beg _end)
                  (save-excursion (goto-char beg) (bounds-of-thing-at-point 'email)))
    :plural "emails")
  (tome-define-mark "top"
    :regions (lambda (_)
               (let ((start (window-start)))
                 (list (cons (copy-marker start) (copy-marker start)))))))

;; A formatter, "shout hello" typing "HELLO!", and more Ruby: "math
;; spaceship", "put end" and "import open struct".  Defining a shipped
;; language again adds to it.  A language's words are heard in every
;; buffer and refused where the language lacks them.
(with-eval-after-load 'tome
  (tome-define-formatter "shout" (lambda (words) (concat (upcase (string-join words " ")) "!")))
  (tome-define-language "ruby"
    :operators '(("spaceship" . " <=> "))
    :keywords '(("end" . "end"))
    :libraries '(("open struct" . "ostruct"))))

;; The phrase that wakes Tome after "sleep now".
(setopt incant-wake-phrase "hey voxmacs")

;; "brief <spoken>" types the text.  These add to and override the
;; shipped abbreviations.
(setopt tome-abbreviations '(("okay" . "OK")
                                ("tomorrow" . "tmrw")))

;; Parts of Emacs command names said differently after "run" and in
;; families: `dired' becomes "run dir ed".  Keep the default "goto".
(setopt tome-command-spellings '(("goto" . "go to")
                                    ("dired" . "dir ed")))

;;; Feedback

;; How long the mode line shows the last phrase heard, and how long
;; what a voice command changed stays highlighted.  0 turns either off.
(setopt incant-heard-seconds 6)
(setopt tome-changed-duration 1.0)

;;; Focus

;; Two ways to stop listening while no Emacs frame has focus; add only
;; one to `after-focus-change-function'.

;; Sleep, and wake when a frame gets focus back, unless you had put
;; Tome to sleep yourself.  The microphone stays open, so the wake
;; phrase still works meanwhile.
(defvar my-incant-slept-on-blur nil)

(defun my-incant-follow-focus ()
  (if (seq-some #'frame-focus-state (frame-list))
      (when my-incant-slept-on-blur
        (setq my-incant-slept-on-blur nil)
        (incant-wake))
    (when (eq incant-state 'awake)
      (setq my-incant-slept-on-blur t)
      (incant-sleep))))

;; Or stop the helper, closing the microphone, and start it again when
;; a frame gets focus back, asleep if it was.  Starting reloads the
;; models, so it waits a few seconds before stopping, and switching
;; back sooner keeps it running.
(defvar my-incant-stopped-state nil)
(defvar my-incant-stop-timer nil)

(defun my-incant-stop-on-blur ()
  (when (incant-running-p)
    (setq my-incant-stopped-state incant-state)
    (incant-off)))

(defun my-incant-follow-focus-closing-microphone ()
  (when my-incant-stop-timer
    (cancel-timer my-incant-stop-timer)
    (setq my-incant-stop-timer nil))
  (cond ((not (seq-some #'frame-focus-state (frame-list)))
         (setq my-incant-stop-timer (run-with-timer 3 nil #'my-incant-stop-on-blur)))
        (my-incant-stopped-state
         (incant-on)
         (when (eq my-incant-stopped-state 'asleep) (incant-sleep))
         (setq my-incant-stopped-state nil))))

(with-eval-after-load 'incant
  (add-function :after after-focus-change-function #'my-incant-follow-focus)
  ;; (add-function :after after-focus-change-function
  ;;               #'my-incant-follow-focus-closing-microphone)
  )

;;; Mixed mode

;; In code, type speech that is not a command as a name in the
;; language's style: "get user name" types get_user_name in Python.
;; A command heard wrongly is typed as a name too.
(setopt tome-mixed-code-names t)

;;; Your own commands

;; Keep phony for Talon.  By default `incant-mode' makes Tome
;; phony's recognition engine, so Talon stops hearing your phony
;; commands.  Set this before `incant-mode' turns on.
(setopt incant-phony-engine nil)

;;; leyline

;; leyline.el, a package of its own, runs each voice command the way a
;; typed command runs.  Without it Tome uses Emacs's own undo and
;; prompts.  With it:
;; - "scratch that" undoes the whole last voice command in every buffer
;;   it changed and puts point back, and refuses if you typed since.
;; - A command that opens a prompt finishes before the rest of what you
;;   said runs, so "run rename file then save all" saves after the rename.
;; - Incant hears that a command ran only once its prompt is answered.
;; Each line stands alone, except that the undo pair undoes only what
;; `tome-edit-function' records: keep the three together.
(setopt tome-call-function           #'leyline-call
        tome-prompt-function         #'leyline-prompt
        tome-keys-function           #'leyline-next
        tome-call-with-text-function #'leyline-call-with-text
        tome-edit-function           #'leyline-undoable
        tome-undo-function           #'leyline-undo
        tome-redo-function           #'leyline-redo)
(add-hook 'leyline-command-functions #'tome-run-once)
(setopt incant-run-function #'leyline-run)

;;; Microphone

;; Leave the microphone's level alone.  By default speech that is too
;; quiet or clipping is brought to a normal level; M-x
;; incant-check-microphone shows how yours reads.
(setopt incant-normalize-microphone nil)

;; Talon default, voice activity timeout
(setopt incant-trailing-silence 0.3)

;;; example-config.el ends here
