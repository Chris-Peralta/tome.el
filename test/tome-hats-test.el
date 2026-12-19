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
             (tome-test-state 'awake)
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

(ert-deftest tome-typed-command-on-hatty-hats ()
  (tome-test-with-hatty "alpha beta gamma"
    (tome-test-say "chuck bomb")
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
                                     (tome-vocabulary-get 'letters)))))

(defun tome-test--spoken-target (hat)
  (let ((color (symbol-name (hatty--hat-color hat))))
    (concat (unless (equal color "default") (concat color " "))
            (tome-test--letter-word (hatty--hat-character hat)))))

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
              (tome-test-say (concat "chuck " (tome-test--spoken-target hat)))
              (should (equal (buffer-string) "alpha\n"))
              (should (= 1 (length (split-string (with-current-buffer other (buffer-string))))))))
        (kill-buffer other)))))
