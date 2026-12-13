;;; tome-hats-test.el --- Hat resolution tests -*- lexical-binding: t -*-

(require 'tome-test-helpers)

(defmacro tome-test-with-hatty (text &rest body)
  "Run BODY in a selected buffer holding TEXT, with hatty hats allocated."
  (declare (indent 1))
  `(save-window-excursion
     (with-temp-buffer
       (switch-to-buffer (current-buffer))
       (buffer-enable-undo)
       (insert ,text)
       (goto-char (point-min))
       (hatty-mode 1)
       (hatty-reallocate)
       (let ((tome-flash-duration 0)
             (incant-state 'awake)
             (incant--queue nil)
             (incant--history nil)
             (tome--that nil))
         ,@body))))

(defun tome-test--resolved (color char)
  (cdr (tome-test-region (tome-hats-resolve color char))))

(ert-deftest tome-hats-resolve-uses-hatty ()
  (tome-test-with-hatty "alpha beta gamma\n"
    (should (equal (tome-test--resolved "default" ?b) '(7 . 11)))
    (should-not (tome-hats-resolve "pink" ?q))))

(ert-deftest tome-hats-every-hatty-hat-resolves-to-its-token ()
  (tome-test-with-hatty "(defun foo (bar baz) (+ bar baz quux))\n"
    (dolist (hat hatty--hats)
      (let ((region (hatty--hat-token-region hat)))
        (should (equal (tome-test--resolved (symbol-name (hatty--hat-color hat))
                                               (hatty--hat-character hat))
                       (cons (marker-position (car region)) (marker-position (cdr region)))))))))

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

(ert-deftest tome-typed-command-on-hatty-hats ()
  (tome-test-with-hatty "alpha beta gamma"
    (incant-run-command "chuck bomb")
    (should (equal (buffer-string) "alpha gamma"))))

(ert-deftest tome-hats-resolve-in-other-visible-windows ()
  (tome-test-with-hatty "alpha beta gamma"
    (let ((shown (current-buffer)))
      (with-temp-buffer
        (should (equal (tome-test-region (tome-hats-resolve "default" ?b))
                       (cons (buffer-name shown) '(7 . 11))))))))

(ert-deftest tome-hats-ignore-hidden-buffers ()
  (tome-test-with-hatty "alpha beta gamma"
    (switch-to-buffer (get-buffer-create " *tome-other*"))
    (unwind-protect
        (should-not (tome-hats-resolve "default" ?b))
      (kill-buffer " *tome-other*"))))

(ert-deftest tome-hats-pinned-hats-follow-edits ()
  (tome-test-with-buffer "one two three" '(("blue" ?t 5))
    (should (equal (tome-test--resolved "blue" ?t) '(5 . 8)))
    (goto-char 1)
    (insert "zero ")
    (should (equal (tome-test--resolved "blue" ?t) '(10 . 13)))
    (should-not (tome-hats-resolve "red" ?t))))

(ert-deftest tome-hats-pinned-map-accepts-line-and-column ()
  (tome-test-with-buffer "first line\nsecond line\n" '(("green" ?s (2 . 0)))
    (should (equal (tome-test--resolved "green" ?s) '(12 . 18)))))

(defun tome-test--letter-word (char)
  (car (rassoc (string char) (mapcar (lambda (l) (cons (symbol-name (car l)) (cdr l)))
                                     (incant-grammar--get 'letters)))))

(defun tome-test--spoken-target (hat)
  (let ((color (symbol-name (hatty--hat-color hat))))
    (concat (unless (equal color "default") (concat color " "))
            (tome-test--letter-word (hatty--hat-character hat)))))

(ert-deftest tome-typed-commands-on-a-real-source-file ()
  (save-window-excursion
    (with-temp-buffer
      (insert-file-contents (expand-file-name "incant-actions.el" incant-grammar--lisp-dir))
      (emacs-lisp-mode)
      (switch-to-buffer (current-buffer))
      (buffer-enable-undo)
      (goto-char (point-min))
      (search-forward "(defun incant--run")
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

(ert-deftest tome-typed-command-on-a-hatty-hat-in-another-window ()
  (tome-test-with-hatty "alpha\n"
    (let ((other (get-buffer-create "*tome-other*")))
      (unwind-protect
          (progn
            (with-current-buffer other (insert "quick zebra\n") (hatty-mode 1))
            (set-window-buffer (split-window) other)
            (hatty-reallocate)
            (let ((hat (seq-find (lambda (h) (memq (hatty--hat-character h) '(?q ?z)))
                                 (buffer-local-value 'hatty--hats other))))
              (incant-run-command (concat "chuck " (tome-test--spoken-target hat)))
              (should (equal (buffer-string) "alpha\n"))
              (should (= 1 (length (split-string (with-current-buffer other (buffer-string))))))))
        (kill-buffer other)))))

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
