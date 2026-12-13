;;; tome-tutorial-test.el --- The tutorial's exercises work -*- lexical-binding: t -*-

(require 'tome-test-helpers)
(require 'tome-tutorial)

(defun tome-test--spoken (word &optional context)
  "The spoken hat of the token WORD.
With CONTEXT, use the WORD inside the first occurrence of that text."
  (hatty-reallocate)
  (let* ((bounds (save-excursion
                   (goto-char (point-min))
                   (if (search-forward (or context word))
                       (cons (match-beginning 0) (match-end 0)))))
         (hat (seq-find (lambda (h)
                          (let ((r (hatty--hat-token-region h)))
                            (and (equal (buffer-substring-no-properties (car r) (cdr r)) word)
                                 (<= (car bounds) (car r)) (<= (cdr r) (cdr bounds))
                                 (tome-test--letter-word (hatty--hat-character h)))))
                        hatty--hats)))
    (should hat)
    (tome-test--spoken-target hat)))

(defun tome-test--hat-of (word &optional context)
  "The spoken hat of the token WORD, inside the first CONTEXT if given."
  (hatty-reallocate)
  (let* ((bounds (save-excursion
                   (goto-char (point-min))
                   (if (search-forward (or context word))
                       (cons (match-beginning 0) (match-end 0)))))
         (hat (seq-find (lambda (h)
                          (let ((r (hatty--hat-token-region h)))
                            (and (equal (buffer-substring-no-properties (car r) (cdr r)) word)
                                 (<= (car bounds) (car r)) (<= (cdr r) (cdr bounds))
                                 (tome-test--letter-word (hatty--hat-character h)))))
                        hatty--hats)))
    (should hat)
    (tome-test--spoken-target hat)))

(defun tome-test--say-on (word command &optional context)
  "Run COMMAND followed by the spoken hat of the token WORD.
With CONTEXT, use the WORD inside the first occurrence of that text."
  (incant-run-command (concat command " " (tome-test--hat-of word context))))

(defun tome-test--say-between (action word1 position word2)
  "Run ACTION on the hat of WORD1, then POSITION and the hat of WORD2."
  (incant-run-command (format "%s %s %s %s" action (tome-test--hat-of word1)
                               position (tome-test--hat-of word2))))

(defmacro tome-test-tutorial (opener from to &rest body)
  "Run BODY in the buffer OPENER shows, narrowed from line FROM to line TO."
  (declare (indent 3))
  `(save-window-excursion
     (with-current-buffer (window-buffer (progn (,opener) (selected-window)))
       (delete-other-windows)
       (buffer-enable-undo)
       (goto-char (point-min))
       (narrow-to-region (progn (re-search-forward ,from) (goto-char (line-beginning-position)))
                         (progn (re-search-forward ,to) (line-end-position)))
       (goto-char (point-min))
       (hatty-mode 1)
       (let ((tome-flash-duration 0)
             (incant-state 'awake)
             (incant--queue nil))
         (unwind-protect (progn ,@body)
           (cl-letf (((symbol-function 'incant--stop) #'ignore))
             (incant-mode -1))
           (kill-buffer))))))

(ert-deftest tome-tutorial-opens-a-private-copy-with-hats ()
  (cl-letf (((symbol-function 'incant--stop) #'ignore))
    (save-window-excursion
      (unwind-protect
          (progn
            (tome-tutorial)
            (should (equal (buffer-name) "*tome tutorial*"))
            (should-not buffer-file-name)
            (should (search-forward "* READ A HAT" nil t))
            (should incant-mode)
            (should hatty-mode))
        (incant-mode -1)
        (kill-buffer "*tome tutorial*")))))

(ert-deftest tome-tutorial-chuck-exercise ()
  (tome-test-tutorial tome-tutorial "This SURELY" "This SURELY"
    (dolist (w '("SURELY" "EXTRA" "IT"))
      (tome-test--say-on w "chuck"))
    (should (equal (buffer-string) "        This line has words in."))))

(ert-deftest tome-tutorial-bring-exercise ()
  (tome-test-tutorial tome-tutorial "My favorite color:" "red green blue"
    (end-of-line)
    (tome-test--say-on "green" "bring")
    (should (string-prefix-p "        My favorite color:green\n" (buffer-string)))))

(ert-deftest tome-tutorial-two-targets-exercise ()
  (tome-test-tutorial tome-tutorial "one three two" "apple banana"
    (tome-test--say-between "swap" "three" "with" "two")
    (tome-test--say-between "bring" "one" "after" "three")
    (tome-test--say-between "move" "apple" "after" "banana")
    (tome-test--say-on "apple" "clone")
    (should (equal (buffer-string) "        one two three one\n        banana apple apple"))
    (tome-test--say-on "banana" "pour")
    (should (string-prefix-p "        one two three one\n        banana apple apple\n" (buffer-string)))
    (should (= (line-number-at-pos) 3))
    (should (looking-at "[ \t]*\\'"))))

(ert-deftest tome-tutorial-ranges-and-lists-exercise ()
  (tome-test-tutorial tome-tutorial "apples pears" "one two three four"
    (transient-mark-mode 1)
    (tome-test--say-between "take" "pears" "past" "figs")
    (should (equal (tome-test-selections) '("pears plums figs")))
    (tome-test--say-between "chuck" "apples" "and" "dates")
    (tome-test--say-between "take" "one" "and" "three")
    (should (equal (tome-test-selections) '("one" "three")))
    (incant-run-command "chuck this")
    (tome-test--say-on "plums" "chuck head")
    (should (equal (buffer-string) "        figs\n        two four"))))

(ert-deftest tome-tutorial-front-post-change-exercise ()
  (tome-test-tutorial tome-tutorial "The weather" "The weather"
    (tome-test--say-on "cold" "post")
    (should (looking-back "cold" nil))
    (tome-test--say-on "weather" "front")
    (should (looking-at "weather"))
    (tome-test--say-on "cold" "change")
    (insert "warm")
    (should (equal (buffer-string) "        The weather is warm today."))))

(ert-deftest tome-tutorial-this-and-that-exercise ()
  (tome-test-tutorial tome-tutorial "Keep this" "Keep this"
    (transient-mark-mode 1)
    (search-forward "SO")
    (incant-run-command "chuck this")
    (tome-test--say-on "Keep" "take")
    (incant-run-command "post that")
    (should-not (region-active-p))
    (should (looking-back "Keep" nil))
    (incant-run-command "change that")
    (insert "Save")
    (should (equal (buffer-string) "        Save this line but drop words."))))

(ert-deftest tome-tutorial-dictate-exercise ()
  (tome-test-tutorial tome-tutorial "Dear team," "Dear team,"
    (transient-mark-mode 1)
    (end-of-line)
    (incant-run-command "say thanks for the quick reply")
    (should (equal (buffer-string) "        Dear team, thanks for the quick reply"))
    (incant-run-command "take that")
    (incant-run-command "sentence see you soon")
    (should (equal (buffer-string) "        Dear team, See you soon"))
    (incant-run-command "say all done over take that")
    (should (equal (buffer-string) "        Dear team, See you soon all done"))
    (should (equal (buffer-substring (region-beginning) (region-end)) "all done"))))

(ert-deftest tome-tutorial-dictation-mode-exercise ()
  (tome-test-tutorial tome-tutorial "Notes:" "Notes:"
    (let ((incant-speech-mode 'command)
          (incant-dictation-available t))
      (end-of-line)
      (mapc #'incant-run-command '("dictation mode" "the build is green period" "ship it"))
      (should (equal (buffer-string) "        Notes: the build is green. Ship it"))
      (mapc #'incant-run-command '("scratch that" "command mode" "ship it"))
      (should (equal (buffer-string) "        Notes: the build is green."))
      (should (eq incant-speech-mode 'command)))))

(ert-deftest tome-tutorial-numbers-exercise ()
  (tome-test-tutorial tome-tutorial "Order total" "Order total"
    (end-of-line)
    (incant-run-command "number forty two")
    (incant-run-command "twice")
    (should (equal (buffer-string) "        Order total: $4242"))
    (incant-run-command "scratch that")
    (incant-run-command "scratch that")
    (should (equal (buffer-string) "        Order total: $"))))

(ert-deftest tome-tutorial-undo-exercise ()
  (tome-test-tutorial tome-tutorial "Nothing here" "Nothing here"
    (let ((before (buffer-string)))
      (tome-test--say-on "worth" "chuck")
      (should-not (equal (buffer-string) before))
      (incant-run-command "scratch that")
      (should (equal (buffer-string) before))
      (incant-run-command "redo that")
      (should-not (equal (buffer-string) before))
      (incant-run-command "scratch that")
      (should (equal (buffer-string) before))
      (tome-test--say-on "worth" "chuck")
      (goto-char (point-max))
      (insert "x")
      (let ((typed (buffer-string)))
        (incant-run-command "scratch that")
        (should (equal (buffer-string) typed))))))

(ert-deftest tome-tutorial-code-exercises ()
  (skip-unless (and (fboundp 'treesit-language-available-p) (treesit-language-available-p 'python)))
  (tome-test-tutorial tome-tutorial-code "^def unused" "^third"
    (should (derived-mode-p 'prog-mode))
    (tome-test--say-on "debug" "chuck arg" "name, debug,")
    (should (string-search "def greet(name, greeting=\"Hello\"):" (buffer-string)))
    (tome-test--say-on "summary" "chuck funk" "return summary")
    (should-not (string-search "def unused" (buffer-string)))
    (tome-test--say-on "message" "take statement" "message = f")
    (should (equal (buffer-substring (region-beginning) (region-end))
                   "message = f\"{greeting}, {name}!\""))
    (deactivate-mark)
    (tome-test--say-on "second" "chuck block" "second = 2")
    (should-not (string-match-p "^\\(first\\|second\\|third\\) =" (buffer-string)))))

(ert-deftest tome-tutorial-every-exercise ()
  (skip-unless (and (fboundp 'treesit-language-available-p) (treesit-language-available-p 'python)))
  (tome-test-tutorial tome-tutorial-code "^def volume" "return width"
    (transient-mark-mode 1)
    (tome-test--say-on "height" "take every arg")
    (should (equal (tome-test-selections) '("width" "height" "depth")))))

(ert-deftest tome-tutorial-steps-by-voice-and-resumes ()
  (save-window-excursion
    (tome-tutorial)
    (unwind-protect
        (let ((incant-state 'awake) (incant-speech-mode 'command) (this-command nil))
          (tome-test-from-timer "tutorial next")
          (should (looking-at "\\* START LISTENING"))
          (tome-test-from-timer "tutorial next" "tutorial previous")
          (should (looking-at "\\* START LISTENING"))
          (tome-test-from-timer "tutorial next")
          (let ((step (buffer-substring (point) (line-end-position))))
            (kill-buffer "*tome tutorial*")
            (tome-test-from-timer "tutorial resume")
            (should (equal (buffer-name) "*tome tutorial*"))
            (should (equal (buffer-substring (point) (line-end-position)) step))))
      (when (get-buffer "*tome tutorial*") (kill-buffer "*tome tutorial*")))))

(ert-deftest tome-tutorial-lists-its-steps-and-goes-to-one ()
  (save-window-excursion
    (unwind-protect
        (let ((incant-state 'awake) (incant-speech-mode 'command) (this-command nil))
          (tome-test-from-timer "tutorial list")
          (with-current-buffer "*tome tutorial steps*"
            (should (string-match-p "^  3  Take$" (buffer-string))))
          (tome-test-from-timer "tutorial three")
          (should (equal (buffer-name) "*tome tutorial*"))
          (should (looking-at "\\* TAKE$"))
          (tome-test-from-timer "tutorial one")
          (should (looking-at "\\* START LISTENING$")))
      (when (get-buffer "*tome tutorial*") (kill-buffer "*tome tutorial*")))))

(ert-deftest tome-tutorial-needs-hats ()
  (let ((tome-hats nil))
    (should-error (tome-tutorial) :type 'user-error)
    (should-error (tome-tutorial-code) :type 'user-error)))

