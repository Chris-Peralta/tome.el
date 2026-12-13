;;; tome-extras-test.el --- Formatters, abbreviations, macros, marks, literals -*- lexical-binding: t -*-

(require 'kmacro)
(require 'tome-test-helpers)

(ert-deftest tome-talon-formatters ()
  (tome-test-at "x\n" "\n"
    (tome-test-from-timer "all cap hello world")
    (should (equal (buffer-string) "x HELLO WORLD\n"))
    (erase-buffer)
    (tome-test-from-timer "dotted foo bar" "dub string hi there" "dunder a b" "slasher a b" "proud word")
    (should (equal (buffer-string) "foo.bar \"hi there\"a__b /a/b Word"))))

(ert-deftest tome-abbreviations ()
  (tome-test-at "x \n" "\n"
    (tome-test-from-timer "brief argument")
    (should (equal (buffer-string) "x arg\n"))
    (let ((saved tome-abbreviations))
      (unwind-protect
          (progn
            (customize-set-variable 'tome-abbreviations '(("thanks" . "thx") ("argument" . "argv")))
            (tome-test-from-timer "brief thanks" "brief argument")
            (should (equal (buffer-string) "x argthxargv\n")))
        (customize-set-variable 'tome-abbreviations saved)))))

(defun tome-test-exit ()
  (interactive)
  (exit-recursive-edit))

(define-key global-map [tome-test-exit] #'tome-test-exit)

(defun tome-test--live (&rest events)
  "Read EVENTS in a command loop of its own, which, unlike a keyboard
macro's, can record a keyboard macro.  A string is a phrase."
  (setq unread-command-events
        (append (mapcar (lambda (e) (if (stringp e) (list 'incant-say e) e)) events) '(tome-test-exit)))
  (recursive-edit))

(ert-deftest tome-date-and-timestamp-insert ()
  (tome-test-with-buffer "at " nil
    (goto-char (point-max))
    (tome-test-from-timer "date insert")
    (should (equal (buffer-string) (concat "at " (format-time-string "%F"))))
    (tome-test-from-timer "scratch that" "timestamp insert")
    (should (string-match-p "\\`at [0-9]\\{4\\}-[0-9][0-9]-[0-9][0-9] [0-9][0-9]:[0-9][0-9]:[0-9][0-9]\\'"
                            (buffer-string)))))

(ert-deftest tome-padding-and-pad ()
  (tome-test-with-buffer "x" nil
    (goto-char (point-max))
    (tome-test-from-timer "padding")
    (insert "y")
    (should (equal (buffer-string) "x y "))
    (tome-test-from-timer "pad plus")
    (should (equal (buffer-string) "x y +  "))))

(ert-deftest tome-formatter-paste-types-the-last-kill-formatted ()
  (tome-test-with-buffer "x = " nil
    (goto-char (point-max))
    (let ((kill-ring (list "helloWorld again")))
      (tome-test-from-timer "snake paste")
      (should (equal (buffer-string) "x = hello_world_again"))))
  (tome-test-with-buffer "" nil
    (let ((kill-ring (list "Don't call Bob, call Ann.")))
      (tome-test-from-timer "say paste")
      (should (equal (buffer-string) "Don't call Bob, call Ann.")))))

(ert-deftest tome-phones-swaps-each-homophone ()
  (tome-test-at "Their dog went to the sea\n" "dog"
    (tome-test-from-timer "phones line")
    (should (equal (buffer-string) "There dog went too the see\n"))
    (tome-test-from-timer "phones line")
    (should (equal (buffer-string) "They're dog went two the sea\n")))
  (tome-test-at "dog\n" "dog"
    (let (messages)
      (cl-letf (((symbol-function 'message)
                 (lambda (fmt &rest args) (when fmt (push (apply #'format fmt args) messages)))))
        (tome-test-from-timer "phones line"))
      (should (member "incant: No homophone in \"dog\"" messages))
      (should (equal (buffer-string) "dog\n")))))

(ert-deftest tome-macros-record-keys-and-phrases ()
  (tome-test-at "x\n" "\n"
    (let ((last-kbd-macro nil) (kmacro-ring nil))
      (tome-test--live "macro record" "number five" ?y "macro stop")
      (should (equal (buffer-string) "x5y\n"))
      (tome-test--live "macro play")
      (should (equal (buffer-string) "x5y5y\n"))
      (execute-kbd-macro (kbd "C-x e"))
      (should (equal (buffer-string) "x5y5y5y\n")))))

(ert-deftest tome-macros-record-the-words-heard ()
  "A macro holds what was said, not the helper's reading of it, so it
is said again where it is played, and saved as words."
  (tome-test-at "x\n" "\n"
    (let ((last-kbd-macro nil) (kmacro-ring nil))
      (tome-test--live "macro record"
                          (list 'incant-say "number five" (list :said (incant-parse-said "number five" 'awake)))
                          "macro stop")
      (should (equal (buffer-string) "x5\n"))
      (should (equal (seq-filter #'consp last-kbd-macro) '((incant-say "number five")))))))

(ert-deftest tome-macros-save-and-load ()
  (tome-test-at "x\n" "\n"
    (let ((tome--macros nil) (last-kbd-macro nil) (kmacro-ring nil)
          (tome-macros-file (make-temp-file "tome-macros")))
      (unwind-protect
          (progn
            (tome-test--live "macro record" "number five" "macro stop"
                                "macro save as twice over" "number one" "macro play twice over")
            (should (equal (buffer-string) "x515\n"))
            (should-not (incant-parse "macro play other" 'awake))
            (with-temp-file tome-macros-file
              (prin1 (cons '("older" "spell air") tome--macros) (current-buffer)))
            (setq tome--macros nil)
            (incant-grammar-set-runtime-slot "macro" nil)
            (tome-load-macros)
            (tome-test--live "macro play twice over" "macro play older")
            (should (equal (buffer-string) "x5155a\n")))
        (delete-file tome-macros-file)
        (incant-grammar-set-runtime-slot "macro" nil)))))

(ert-deftest tome-source-nothing-and-clip ()
  (tome-test-at "alpha bravo\n" "bravo"
    (tome-test-from-timer "bring air after blue bomb")
    (should (equal (buffer-string) "alpha bravo alpha\n"))
    (should (equal (tome-test-taken "take source") '("alpha")))
    (tome-test-from-timer "take source" "take nothing")
    (should-not (region-active-p))
    (let ((kill-ring nil))
      (tome-test-from-timer "bring blue bomb to clip")
      (should (equal (current-kill 0 t) "bravo"))
      (should (equal (buffer-string) "alpha bravo alpha\n"))
      (tome-test-from-timer "move air to clip")
      (should (equal (current-kill 0 t) "alpha"))
      (should (equal (buffer-string) "bravo alpha\n"))
      (tome-test-from-timer "bring clip after blue bomb")
      (should (equal (buffer-string) "bravo alpha alpha\n")))))

(ert-deftest tome-registers-hold-text-by-letter ()
  (tome-test-at "alpha bravo\n" "bravo"
    (let ((register-alist nil))
      (tome-test-from-timer "bring blue bomb to register cap")
      (should (equal (get-register ?c) "bravo"))
      (tome-test-from-timer "bring register cap after air")
      (should (equal (buffer-string) "alpha bravo bravo\n"))
      (tome-test-from-timer "bring register drum after air")
      (should (equal (buffer-string) "alpha bravo bravo\n")))))

(ert-deftest tome-rectangle-kill-cuts-the-selected-columns ()
  (tome-test-with-buffer "abc\ndef\n" nil
    (transient-mark-mode 1)
    (set-mark 2)
    (goto-char 7)
    (tome-test-from-timer "rectangle kill")
    (should (equal (buffer-string) "ac\ndf\n"))))

(ert-deftest tome-literal-targets ()
  (tome-test-at "alpha, bravo\n" "bravo"
    (tome-test-from-timer "bring car dot after blue bomb" "bring number forty two before air")
    (should (equal (buffer-string) "42 alpha, bravo .\n"))
    (goto-char (point-max))
    (should (equal (tome-test-taken "take car comma") '(",")))
    (should (equal (tome-test-taken "take token car dot") '(".")))
    (should (equal (tome-test-taken "take car seven") (list (point))))))

;;; tome-extras-test.el ends here
