;;; tome-marks-incant-test.el --- Marks tests run through incant.el -*- lexical-binding: t -*-

(require 'tome-test-helpers)

(ert-deftest tome-scope-alone-means-around-point ()
  (tome-test-with-buffer "(defun one (a)\n  (list a 1))\n\n(defun two (b)\n  (+ b 2))\n" nil
    (emacs-lisp-mode)
    (setq-local incant-vocabulary 'code)
    (goto-char 20)
    (tome-test-from-timer "chuck line")
    (should (equal (buffer-string) "(defun one (a)\n\n(defun two (b)\n  (+ b 2))\n"))
    (search-forward "+ b")
    (tome-test-from-timer "take funk this")
    (should (equal (tome-test--selection) "(defun two (b)\n  (+ b 2))"))))

(ert-deftest tome-a-defined-mark-is-said-by-its-name ()
  (tome-test-with-words
    (unwind-protect
        (progn
          (tome-define-mark "anchor" :regions (lambda (_) (list (cons (copy-marker 7) (copy-marker 11)))))
          (tome-test-from-timer "chuck anchor")
          (should (equal (buffer-string) "alpha gamma\n"))
          (save-window-excursion
            (tome-help-list "marks")
            (with-current-buffer "*tome help*"
              (should (string-match-p "^  anchor *$" (buffer-string))))))
      (setq tome--marks (assoc-delete-all "anchor" tome--marks)))
    (should-not (incant--parse "chuck anchor"))
    (should-error (tome-define-mark "blue" :regions #'ignore) :type 'user-error)))

(provide 'tome-marks-test-incant)
