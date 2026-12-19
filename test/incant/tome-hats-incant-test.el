;;; tome-hats-incant-test.el --- Hats tests run through incant.el -*- lexical-binding: t -*-

(require 'tome-test-helpers)

(ert-deftest tome-mode-only-allocates-hats-a-command-can-name ()
  (cl-letf (((symbol-function 'incant--stop) #'ignore))
    (incant-mode 1)
    (unwind-protect
        (tome-test-with-hatty "a aa aaa aaaa aaaaa aaaaaa aaaaaaa aaaaaaaa\n"
          (should hatty--hats)
          (dolist (hat hatty--hats)
            (let ((region (hatty--hat-token-region hat)))
              (should (equal (tome-test--resolved (symbol-name (hatty--hat-color hat)) ?a)
                             (cons (marker-position (car region)) (marker-position (cdr region))))))))
      (incant-mode -1))))

(ert-deftest tome-typed-commands-on-a-real-source-file ()
  (save-window-excursion
    (with-temp-buffer
      (insert-file-contents (locate-library "tome-registry.el"))
      (emacs-lisp-mode)
      (switch-to-buffer (current-buffer))
      (buffer-enable-undo)
      (goto-char (point-min))
      (search-forward "(defun tome-run ")
      (hatty-mode 1)
      (hatty-reallocate)
      (let ((tome-flash-duration 0)
            (incant-state 'awake)
            (incant--queue nil)
            (hats (seq-filter (lambda (h) (tome-test--letter-word (hatty--hat-character h))) hatty--hats))
            (checked 0))
        (should (> (length hats) 20))
        (dolist (hat (seq-take hats 20))
          (let* ((region (hatty--hat-token-region hat))
                 (token (buffer-substring-no-properties (car region) (cdr region))))
            (incant-run-command (concat "take " (tome-test--spoken-target hat)))
            (should (equal (buffer-substring-no-properties (region-beginning) (region-end)) token))
            (deactivate-mark)
            (setq checked (1+ checked))))
        (should (= checked 20))
        (let* ((hat (car hats))
               (region (hatty--hat-token-region hat))
               (beg (marker-position (car region)))
               (token (buffer-substring-no-properties beg (cdr region))))
          (incant-run-command (concat "chuck " (tome-test--spoken-target hat)))
          (should-not (equal (buffer-substring-no-properties beg (min (point-max) (+ beg (length token)))) token))
          (incant-run-command "scratch that")
          (should (equal (buffer-substring-no-properties beg (+ beg (length token))) token)))))))

(ert-deftest tome-hats-can-be-turned-off ()
  (cl-letf (((symbol-function 'incant--stop) #'ignore))
    (let ((tome-hats tome-hats))
      (setopt tome-hats nil)
      (incant-mode 1)
      (unwind-protect
          (save-window-excursion
            (with-temp-buffer
              (switch-to-buffer (current-buffer))
              (insert "alpha beta gamma\n")
              (hatty-reallocate)
              (should-not (or hatty-mode hatty--hats))
              (setopt tome-hats t)
              (hatty-reallocate)
              (should (and hatty-mode hatty--hats))))
        (incant-mode -1)))))

(ert-deftest tome-hats-off-leaves-hat-targets-unsaid ()
  (cl-letf (((symbol-function 'incant--stop) #'ignore))
    (incant-mode 1)
    (unwind-protect
        (progn
          (setopt tome-hats nil)
          (tome-test-with-buffer "alpha abc\ngamma\n" '(("default" ?a 7))
            (goto-char (point-min))
            (should (equal (tome-test-buffer-after "chuck air") "alpha abc\ngamma\n"))
            (should (equal (tome-test-buffer-after "chuck glyph bomb") "alpha ac\ngamma\n"))
            (should (equal (tome-test-buffer-after "chuck row two") "alpha ac\n")))
          (setopt tome-hats t)
          (tome-test-with-buffer "alpha abc\ngamma\n" '(("default" ?a 7))
            (should (equal (tome-test-buffer-after "chuck air") "alpha\ngamma\n"))))
      (setopt tome-hats t)
      (incant-mode -1))))

(ert-deftest tome-hat-styles-left-without-a-name-are-not-drawn ()
  "A style the user takes every name from is not drawn, so no hat is
named by another style's name."
  (cl-letf (((symbol-function 'incant--stop) #'ignore))
    (let ((tome-hat-color-names '(("red" . blue) ("blue") ("navy")))
          (tome-hat-shape-names '(("fox")))
          (tome-hat-shapes '(fox))
          (tome-hat-extra-colors '(navy apricot)))
      (incant-mode 1)
      (unwind-protect
          (progn
            (should (assq 'blue hatty-colors))
            (should (assq 'apricot hatty-colors))
            (should-not (assq 'red hatty-colors))
            (should-not (assq 'navy hatty-colors))
            (should (equal (mapcar #'car hatty-shapes) '(default)))
            (tome-test-with-hatty "alpha beta gamma delta epsilon\n"
              (dolist (hat hatty--hats)
                (let ((region (hatty--hat-token-region hat)))
                  (should (equal (tome-test--resolved
                                  (or (car (rassq (hatty--hat-color hat) (tome-hats-color-names))) "default")
                                  (hatty--hat-character hat))
                                 (cons (marker-position (car region)) (marker-position (cdr region)))))))))
        (incant-mode -1)))))

(provide 'tome-hats-test-incant)
