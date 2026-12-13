;;; tome-dictate-test.el --- Dictation -*- lexical-binding: t -*-

(require 'tome-test-helpers)

(defun tome-test--dictated (before command)
  "Buffer text after saying COMMAND at the end of BEFORE."
  (tome-test-with-buffer before nil
    (tome-test-from-timer command)
    (buffer-string)))

(ert-deftest tome-dictate-formatters ()
  (should (equal (tome-test--dictated "" "say hello world") "hello world"))
  (should (equal (tome-test--dictated "" "sentence hello world") "Hello world"))
  (should (equal (tome-test--dictated "" "title the old man") "The Old Man"))
  (should (equal (tome-test--dictated "" "snake get user name") "get_user_name"))
  (should (equal (tome-test--dictated "" "dash get user name") "get-user-name"))
  (should (equal (tome-test--dictated "" "camel get user name") "getUserName"))
  (should (equal (tome-test--dictated "" "pascal get user name") "GetUserName"))
  (should (equal (tome-test--dictated "" "constant max size") "MAX_SIZE")))

(ert-deftest tome-dictate-spaces-from-neighboring-words ()
  (should (equal (tome-test--dictated "alpha" "say beta") "alpha beta"))
  (should (equal (tome-test--dictated "alpha " "say beta") "alpha beta"))
  (should (equal (tome-test--dictated "Done." "sentence next one") "Done. Next one"))
  (should (equal (tome-test--dictated "f(" "snake a b") "f(a_b"))
  (should (equal (tome-test--dictated "x." "snake a b") "x.a_b"))
  (tome-test-with-buffer "alpha gamma" nil
    (goto-char 7)
    (tome-test-from-timer "say beta")
    (should (equal (buffer-string) "alpha beta gamma"))))

(ert-deftest tome-dictate-replaces-the-selection ()
  (tome-test-with-buffer "alpha beta gamma" nil
    (transient-mark-mode 1)
    (goto-char 7)
    (set-mark 11)
    (activate-mark)
    (tome-test-from-timer "say delta")
    (should (equal (buffer-string) "alpha delta gamma"))))

(ert-deftest tome-dictate-is-one-voice-undo-step ()
  (tome-test-with-buffer "alpha" nil
    (tome-test-from-timer "say one two three" "scratch that")
    (should (equal (buffer-string) "alpha"))))

(ert-deftest tome-dictate-that-is-the-inserted-text ()
  (tome-test-with-buffer "alpha" nil
    (transient-mark-mode 1)
    (tome-test-from-timer "snake new name" "take that")
    (should (equal (buffer-substring (region-beginning) (region-end)) "new_name"))))

(ert-deftest tome-dictate-fills-as-typing-does ()
  (tome-test-with-buffer "" nil
    (auto-fill-mode 1)
    (setq-local fill-column 20)
    (tome-test-from-timer "say one two three four five six seven eight")
    (should (equal (buffer-string) "one two three four\nfive six seven eight"))
    (tome-test-from-timer "snake nine ten eleven twelve")
    (should (equal (cl-count ?\n (buffer-string)) 1)))
  (tome-test-with-buffer "" nil
    (auto-fill-mode 1)
    (setq-local fill-column 20)
    (tome-test-from-timer "dictation mode" "one two three four five six")
    (should (equal (buffer-string) "One two three four\nfive six"))))

(provide 'tome-dictate-test)
