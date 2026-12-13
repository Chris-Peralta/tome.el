;;; tome-snippets-test.el --- Snippets by voice -*- lexical-binding: t -*-

(require 'tome-test-helpers)

(defmacro tome-test-with-snippets (&rest body)
  "Run BODY with the snippets \"loop\" and \"guard\", which insert their
name around any wrapped text, and with what \"snip make\" got in `made'."
  (declare (indent 0))
  `(let* ((made nil)
          (tome-snippet-functions
           (list :names (lambda () '("loop" "guard"))
                 :insert (lambda (name text) (insert name "(" (or text "") ")"))
                 :make (lambda (text) (setq made text)))))
     ,@body))

(ert-deftest tome-snip-inserts-and-wraps-a-snippet ()
  (tome-test-with-snippets
    (tome-test-at "one two\n" "two"
      (tome-test-from-timer "snip loop")
      (should (equal (buffer-string) "one loop()two\n"))
      (tome-test-from-timer "scratch that")
      (should (equal (buffer-string) "one two\n"))
      (tome-test-from-timer "guard wrap line")
      (should (equal (buffer-string) "guard(one two)\n"))
      (tome-test-from-timer "snip loop after line")
      (should (equal (buffer-string) "guard(one two)loop()\n")))))

(ert-deftest tome-snip-make-takes-the-target-text ()
  (tome-test-with-snippets
    (tome-test-at "one two\n" "two"
      (tome-test-from-timer "snip make line")
      (should (equal made "one two")))))

(ert-deftest tome-snippets-are-heard-only-when-the-buffer-has-them ()
  (tome-test-at "one\n" "one"
    (let ((tome-snippet-functions (list :names #'ignore)))
      (tome-test-from-timer "snip loop")
      (should (equal (buffer-string) "one\n")))))

(ert-deftest tome-help-snip-shows-the-language-snippets-it-would-insert ()
  (tome-test-with-buffer "x = 1\n" nil
    (python-mode)
    (let ((tome-snippet-functions (list :names (lambda () (and (derived-mode-p 'python-mode) '("while"))))))
      (save-window-excursion
        (tome-test-from-timer "help snip")
        (with-current-buffer "*tome help*"
          (should (string-match-p "^  for +for \\${1:item} in" (buffer-string)))
          (should (string-match-p "^  while *$" (buffer-string))))))))
