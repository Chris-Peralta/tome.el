;;; tome-numbers-test.el --- Counts, line marks, numbers, repeat -*- lexical-binding: t -*-

(require 'tome-test-helpers)

(defconst tome-test--lines "one\ntwo\nthree alpha\nfour\nfive\n")

(ert-deftest tome-counted-scopes ()
  (tome-test-at tome-test--lines "three"
    (should (equal (tome-test-taken "take two lines") '("three alpha\nfour")))
    (should (equal (tome-test-taken "take three lines backward") '("one\ntwo\nthree alpha")))
    (should (equal (tome-test-taken "take every two lines") '("three alpha" "four")))
    (should (equal (tome-test-taken "take next two lines") '("four\nfive")))
    (should (equal (tome-test-taken "take previous two lines") '("one\ntwo")))
    (should (equal (tome-test-taken "take token backward") '("three")))
    (should (equal (tome-test-taken "take four lines backward") (list (point)))))
  (tome-test-at "a b c d e f g h\n" "a"
    (should (equal (tome-test-taken "take first two tokens") '("a b")))
    (should (equal (tome-test-taken "take last three tokens") '("f g h")))
    (should (equal (tome-test-taken "take second two tokens") '("b c")))
    (should (equal (tome-test-taken "take seventh token") '("g")))
    (should (equal (tome-test-taken "take every last two tokens") '("g" "h")))))

(ert-deftest tome-line-marks ()
  (tome-test-at tome-test--lines "three"
    (should (equal (tome-test-taken "take long row two") '("two")))
    (should (equal (tome-test-taken "take up one") '("two")))
    (should (equal (tome-test-taken "take down two") '("five")))
    (should (equal (tome-test-taken "take row four") '("four")))
    (should (equal (tome-test-taken "take long row two past four") '("two\nthree alpha\nfour")))
    (should (equal (tome-test-taken "take up two until down one") '("one\ntwo\nthree alpha\n")))
    (should (equal (tome-test-taken "take last token row three") '("alpha")))
    (should (equal (tome-test-taken "take long row nine") (list (point))))
    (should (equal (tome-test-buffer-after "chuck long row two") "one\nthree alpha\nfour\nfive\n"))))

(ert-deftest tome-number-and-repeat ()
  (tome-test-at "x\n" "\n"
    (tome-test-from-timer "number forty two")
    (should (equal (buffer-string) "x42\n"))
    (tome-test-from-timer "twice")
    (should (equal (buffer-string) "x4242\n"))
    (tome-test-from-timer "number zero" "three times")
    (should (equal (buffer-string) "x4242000\n"))
    (tome-test-from-timer "repeat that two times")
    (should (equal (buffer-string) "x424200000\n"))
    ;; Each run of a repeat is a step of its own.
    (tome-test-from-timer "scratch that")
    (should (equal (buffer-string) "x42420000\n"))
    (tome-test-from-timer "again")
    (should (equal (buffer-string) "x4242000\n"))))

(ert-deftest tome-repeat-zero-times-is-done ()
  (tome-test-at "x\n" "\n"
    (let ((last-repeatable-command 'forward-char)
          (finished 'not-yet))
      (tome-run '(:command "repeat that" :count 0) (lambda (err) (setq finished err)))
      (should-not finished))))

(ert-deftest tome-cancel-cancel-drops-the-command ()
  (tome-test-at "alpha bravo\n" "bravo"
    (tome-test-from-timer "chuck air cancel cancel")
    (should (equal (buffer-string) "alpha bravo\n"))
    (tome-test-from-timer "say hello cancel cancel")
    (should (equal (buffer-string) "alpha bravo\n"))))

;;; tome-numbers-test.el ends here
