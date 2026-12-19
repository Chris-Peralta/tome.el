;;; tome-edits-incant-test.el --- Edits tests run through incant.el -*- lexical-binding: t -*-

(require 'tome-test-helpers)

(ert-deftest tome-actions-for-a-mode-are-heard-only-while-it-is-on ()
  (tome-test-at "one two\n" "two"
    (unwind-protect
        (progn
          (tome-define-actions 'tome-test '(("shout here" upcase-region :edits t)) :when 'tome-test-hunks-mode)
          (should-not (tome-test-parse "shout here line" 'awake))
          (tome-test-hunks-mode 1)
          (tome-test-from-timer "shout here line")
          (should (equal (buffer-string) "ONE TWO\n"))
          (tome-test-from-timer "scratch that")
          (should (equal (buffer-string) "one two\n")))
      (tome-define-actions 'tome-test nil))))

(provide 'tome-edits-test-incant)
