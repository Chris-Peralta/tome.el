;;; tome-modes-incant-test.el --- Modes tests run through incant.el -*- lexical-binding: t -*-

(require 'tome-test-helpers)

(ert-deftest tome-dictation-needs-the-model ()
  (tome-test-with-buffer "" nil
    (setq incant-dictation-available nil)
    (tome-test-from-timer "dictation mode" "hello")
    (should (eq incant-speech-mode 'command))
    (should (equal (buffer-string) ""))))

(provide 'tome-modes-test-incant)
