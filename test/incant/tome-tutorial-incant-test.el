;;; tome-tutorial-incant-test.el --- Tutorial tests run through incant.el -*- lexical-binding: t -*-

(require 'tome-test-helpers)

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

(provide 'tome-tutorial-test-incant)
