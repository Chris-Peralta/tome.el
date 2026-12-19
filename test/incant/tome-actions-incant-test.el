;;; tome-actions-incant-test.el --- Actions tests run through incant.el -*- lexical-binding: t -*-

(require 'tome-test-helpers)

(ert-deftest tome-phrases-run-the-commands-the-helper-heard ()
  (tome-test-with-buffer tome-test--text tome-test--hats
    (let ((this-command 'query-replace))
      (incant-execute "chuck air" (incant-parse-said "chuck gust" 'awake))
      (should (equal (buffer-string) "alpha beta\n")))))

(ert-deftest tome-phrases-that-are-not-commands-run-no-command ()
  (tome-test-with-buffer tome-test--text tome-test--hats
    (let ((commands 0))
      (add-hook 'pre-command-hook (lambda () (when (eq this-command 'incant-voice-command) (cl-incf commands)))
                nil t)
      (tome-test-from-timer "hello there")
      (should (= commands 0))
      (tome-test-from-timer "chuck air")
      (should (= commands 1)))))

(provide 'tome-actions-test-incant)
