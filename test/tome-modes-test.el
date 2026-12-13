;;; tome-modes-test.el --- Dictation and mixed modes -*- lexical-binding: t -*-

(require 'tome-test-helpers)

(defun tome-test--dictate (before &rest commands)
  "Buffer text after saying COMMANDS in dictation mode at the end of BEFORE."
  (tome-test-with-buffer before nil
    (apply #'tome-test-from-timer "dictation mode" commands)
    (buffer-string)))

(ert-deftest tome-dictation-types-prose-like-talon ()
  (should (equal (tome-test--dictate "" "the meeting moved comma i think period" "see you then")
                 "The meeting moved, I think. See you then"))
  (should (equal (tome-test--dictate "Done" "and more question mark") "Done and more?"))
  (should (equal (tome-test--dictate "(" "aside") "(aside"))
  (should (equal (tome-test--dictate "one" "new paragraph two") "one\n\nTwo")))

(ert-deftest tome-dictation-takes-commands-only-alone ()
  (should (equal (tome-test--dictate "" "chuck air" "say hello") "Chuck air say hello"))
  (should (equal (tome-test--dictate "" "escape command mode") "Command mode"))
  (tome-test-with-buffer "" nil
    (tome-test-from-timer "dictation mode" "first" "command mode" "second")
    (should (equal (buffer-string) "First"))
    (should (eq incant-speech-mode 'command))))

(ert-deftest tome-dictation-scratch-that-removes-the-last-phrase ()
  (should (equal (tome-test--dictate "" "one two" "three four" "scratch that") "One two")))

(ert-deftest tome-dictation-cap-and-space-for-the-next-word ()
  (should (equal (tome-test--dictate "straw" "no space" "berry") "strawberry"))
  (should (equal (tome-test--dictate "say" "capital" "hello") "say Hello"))
  (should (equal (tome-test--dictate "" "no cap" "hello") "hello"))
  (should (equal (tome-test--dictate "" "hello capital world no space wide") "Hello Worldwide")))

(ert-deftest tome-dictation-reformats-the-last-phrase ()
  (should (equal (tome-test--dictate "say" "hello there" "capital that") "say Hello there"))
  (should (equal (tome-test--dictate "" "hello there" "no cap that") "hello there"))
  (should (equal (tome-test--dictate "straw" "berry" "no space that") "strawberry")))

(ert-deftest tome-dictation-moves-selects-and-clears ()
  (tome-test-with-buffer "one two three\nfour five six" nil
    (transient-mark-mode 1)
    (tome-test-from-timer "dictation mode" "go left two words")
    (should (equal (buffer-substring (point) (point-max)) "five six"))
    (tome-test-from-timer "go up one line")
    (should (equal (buffer-substring (point) (line-end-position)) "wo three"))
    (tome-test-from-timer "go line end" "select left one word")
    (should (equal (buffer-substring (region-beginning) (region-end)) "three"))
    (tome-test-from-timer "clear left four characters")
    (should (equal (buffer-string) "one \nfour five six"))
    (tome-test-from-timer "go line start" "go right two characters")
    (should (= (point) 3))
    (tome-test-from-timer "go down one line" "select right two characters" "scratch selection")
    (should (equal (buffer-string) "one \nfo five six"))))

(ert-deftest tome-dictation-moves-before-the-last-phrase ()
  (tome-test-with-buffer "say " nil
    (goto-char (point-max))
    (tome-test-from-timer "dictation mode" "hello there" "before that")
    (should (equal (buffer-substring (point) (point-max)) "hello there"))))

(ert-deftest tome-dictation-formats-and-spells ()
  (tome-test-with-buffer "x = getUserName" nil
    (transient-mark-mode 1)
    (tome-test-from-timer "dictation mode" "select left one word" "format selection snake")
    (should (equal (buffer-string) "x = get_user_name")))
  (should (equal (tome-test--dictate "call" "spell that air bomb") "call ab"))
  (should (equal (tome-test--dictate "call" "spell that all cap air bomb") "call AB"))
  (should (equal (tome-test--dictate "x =" "formatted snake max size") "x = max_size")))

(ert-deftest tome-dictation-recent-phrases ()
  (tome-test-with-buffer "" nil
    (let ((kill-ring nil))
      (tome-test-from-timer "dictation mode" "first one period" "second one period"
                               "recent repeat two" "recent copy one")
      (should (equal (buffer-string) "First one. Second one. First one."))
      (should (equal (current-kill 0) "First one.")))))

(ert-deftest tome-dictation-learns-replacements ()
  (let* ((tome-replacements-file (make-temp-file "tome-replacements"))
         (tome-dictate--replacements 'unread))
    (unwind-protect
        (tome-test-with-buffer "use Kubernetes and" nil
          (transient-mark-mode 1)
          (tome-test-from-timer "dictation mode" "go left two words" "select right one word"
                                   "copy to vocabulary" "copy to replacements as cooper netties"
                                   "go line end" "kubernetes or cooper netties")
          (should (equal (buffer-string) "use Kubernetes and Kubernetes or Kubernetes"))
          (setq tome-dictate--replacements 'unread)
          (should (equal (tome-dictate-replacements)
                         '(("cooper netties" . "Kubernetes") ("kubernetes" . "Kubernetes")))))
      (delete-file tome-replacements-file))))

(ert-deftest tome-dictation-survives-sleep ()
  (tome-test-with-buffer "" nil
    (tome-test-from-timer "dictation mode" "sleep now" "hello" "wake up" "hello")
    (should (equal (buffer-string) "Hello"))))

(ert-deftest tome-dictation-needs-the-model ()
  (tome-test-with-buffer "" nil
    (setq incant-dictation-available nil)
    (tome-test-from-timer "dictation mode" "hello")
    (should (eq incant-speech-mode 'command))
    (should (equal (buffer-string) ""))))

(ert-deftest tome-mixed-mode-runs-commands-and-types-the-rest ()
  (tome-test-with-buffer "alpha beta" '(("default" ?a 1))
    (transient-mark-mode 1)
    (tome-test-from-timer "mixed mode" "chuck air" "hello there")
    (should (equal (buffer-string) "beta hello there"))
    (tome-test-from-timer "take that")
    (should (equal (buffer-substring (region-beginning) (region-end)) "hello there"))
    (tome-test-from-timer "dictation mode" "chuck air")
    (should (equal (buffer-string) "beta chuck air"))))

(ert-deftest tome-mixed-mode-can-type-names-in-code ()
  (tome-test-with-buffer "" nil
    (python-mode)
    (insert "total = ")
    (tome-test-from-timer "mixed mode" "get user name")
    (should (equal (buffer-string) "total = get user name"))
    (erase-buffer)
    (let ((tome-mixed-code-names t))
      (insert "total = ")
      (tome-test-from-timer "Get user name.")
      (should (equal (buffer-string) "total = get_user_name"))
      (erase-buffer)
      (insert "total = ")
      (tome-test-from-timer "capital" "don't stop")
      (insert "  # ")
      (tome-test-from-timer "add the tax")
      (should (equal (buffer-string) "total = dont_stop  # add the tax"))
      (insert "  # ")
      (tome-test-from-timer "add the tax")
      (should (string-suffix-p "# add the tax" (buffer-string)))
      (erase-buffer)
      (insert "print(\"")
      (tome-test-from-timer "hello there")
      (should (string-suffix-p "hello there" (buffer-string)))
      (erase-buffer)
      (js-mode)
      (insert "let total = ")
      (tome-test-from-timer "get user name")
      (should (equal (buffer-string) "let total = getUserName"))
      (erase-buffer)
      (text-mode)
      (tome-test-from-timer "get user name")
      (should (equal (buffer-string) "Get user name"))
      (erase-buffer)
      (setq tome-language "markdown")
      (tome-test-from-timer "get user name")
      (should (equal (buffer-string) "Get user name")))))

(provide 'tome-modes-test)
