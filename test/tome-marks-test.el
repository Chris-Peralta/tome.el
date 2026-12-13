;;; tome-marks-test.el --- this, that, front, post and change -*- lexical-binding: t -*-

(require 'tome-test-helpers)

(defconst tome-test--words "alpha beta gamma\n")
(defconst tome-test--word-hats '(("default" ?a 1) ("blue" ?b 7) ("default" ?g 12)))

(defmacro tome-test-with-words (&rest body)
  (declare (indent 0))
  `(tome-test-with-buffer tome-test--words tome-test--word-hats
     (transient-mark-mode 1)
     ,@body))

(defun tome-test--results (&rest commands)
  "Say COMMANDS and return their results, such as `executed' or `failed'."
  (let* ((results nil)
         (record (lambda (_text result) (push result results))))
    (add-hook 'incant-command-functions record)
    (unwind-protect (apply #'tome-test-from-timer commands)
      (remove-hook 'incant-command-functions record))
    (nreverse results)))

(defun tome-test--selection ()
  (and (region-active-p) (buffer-substring (region-beginning) (region-end))))

(ert-deftest tome-front-and-post-move-point-around-the-target ()
  (tome-test-with-words
    (tome-test-from-timer "front blue bomb")
    (should (= (point) 7))
    (tome-test-from-timer "post blue bomb")
    (should (= (point) 11))
    (should-not (region-active-p))
    (should (equal (buffer-string) tome-test--words))))

(ert-deftest tome-change-clears-the-target-for-typing ()
  (tome-test-with-words
    (tome-test-from-timer "change blue bomb")
    (insert "delta")
    (should (equal (buffer-string) "alpha delta gamma\n"))))

(ert-deftest tome-this-is-the-word-at-point ()
  (tome-test-with-words
    (goto-char 9)
    (tome-test-from-timer "chuck this")
    (should (equal (buffer-string) "alpha gamma\n")))
  (tome-test-with-words
    (goto-char 6)
    (tome-test-from-timer "take this")
    (should (equal (tome-test--selection) "alpha"))))

(ert-deftest tome-this-is-the-selection ()
  (tome-test-with-words
    (goto-char 1)
    (set-mark 11)
    (activate-mark)
    (tome-test-from-timer "change this")
    (insert "omega")
    (should (equal (buffer-string) "omega gamma\n"))))

(ert-deftest tome-this-between-words-is-only-a-position ()
  (tome-test-with-buffer "alpha   beta\n" nil
    (goto-char 7)
    (should (equal (tome-test--results "take this" "chuck this") '(failed failed)))
    (should (equal (buffer-string) "alpha   beta\n"))
    (tome-test-from-timer "change this")
    (insert "X")
    (should (equal (buffer-string) "alpha X  beta\n"))))

(ert-deftest tome-that-is-the-last-target ()
  (tome-test-with-words
    (tome-test-from-timer "post blue bomb" "chuck that")
    (should (equal (buffer-string) "alpha gamma\n"))))

(ert-deftest tome-that-after-bring-is-the-copy ()
  (tome-test-with-words
    (goto-char (point-max))
    (tome-test-from-timer "bring blue bomb" "take that")
    (should (equal (tome-test--selection) "beta"))
    (should (= (region-beginning) 18))))

(ert-deftest tome-that-before-any-command-fails ()
  (tome-test-with-words
    (should (equal (tome-test--results "chuck that") '(failed)))
    (should (equal (buffer-string) tome-test--words))))

(ert-deftest tome-scratch-that-undoes-change-and-restores-point ()
  (tome-test-with-words
    (goto-char 3)
    (tome-test-from-timer "change gust" "scratch that")
    (should (equal (buffer-string) tome-test--words))
    (should (= (point) 3))))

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

(ert-deftest tome-mark-is-the-emacs-mark ()
  (tome-test-with-words
    (goto-char 1)
    (set-mark 12)
    (deactivate-mark)
    (tome-test-from-timer "take this past mark")
    (should (equal (tome-test--selection) "alpha beta ")))
  (tome-test-with-buffer "alpha" nil
    (should (equal (tome-test--results "take mark") '(failed)))))

(ert-deftest tome-yank-is-the-nearest-yanked-text ()
  (tome-test-with-words
    (let ((kill-ring '("beta")) (kill-ring-yank-pointer nil))
      (setq kill-ring-yank-pointer kill-ring)
      (goto-char 1)
      (tome-test-from-timer "chuck yank")
      (should (equal (buffer-string) "alpha gamma\n")))))

(ert-deftest tome-match-is-the-nearest-match-of-the-last-search ()
  (tome-test-with-words
    (let ((search-ring '("gam")) (isearch-regexp nil))
      (tome-test-from-timer "take match")
      (should (equal (tome-test--selection) "gam")))
    (let ((regexp-search-ring '("b[a-z]+")) (isearch-regexp t))
      (goto-char (point-max))
      (tome-test-from-timer "take match")
      (should (equal (tome-test--selection) "beta")))))

(ert-deftest tome-seek-targets-the-next-match-after-the-cursor ()
  (tome-test-with-buffer "total = getUser(get_user)\nreturn total\n" nil
    (transient-mark-mode 1)
    (goto-char 1)
    (tome-test-from-timer "take seek get user")
    (should (equal (tome-test--selection) "getUser"))
    (tome-test-from-timer "take seek get user")
    (should (equal (tome-test--selection) "get_user"))
    (tome-test-from-timer "take seek get user")
    (should (equal (tome-test--selection) "getUser"))
    (tome-test-from-timer "chuck line seek back total")
    (should (equal (buffer-string) "return total\n"))))

(ert-deftest tome-seek-back-targets-the-match-before-the-cursor ()
  (tome-test-with-words
    (goto-char 13)
    (tome-test-from-timer "chuck seek back alpha")
    (should (equal (buffer-string) "beta gamma\n"))
    (goto-char 1)
    (tome-test-from-timer "bring seek back gamma")
    (should (equal (buffer-string) "gammabeta gamma\n"))))

(ert-deftest tome-seek-finds-the-match-around-the-cursor ()
  (tome-test-with-buffer "alpha total beta" nil
    (goto-char 9)
    (tome-test-from-timer "take seek total")
    (should (equal (tome-test--selection) "total"))
    (goto-char 9)
    (deactivate-mark)
    (tome-test-from-timer "take seek back total")
    (should (equal (tome-test--selection) "total"))))

(ert-deftest tome-seek-matches-whole-words ()
  (tome-test-with-buffer "subtotal = banana
total = a
" nil
    (goto-char 1)
    (tome-test-from-timer "chuck seek total")
    (should (equal (buffer-string) "subtotal = banana
= a
"))
    (tome-test-from-timer "chuck seek a")
    (should (equal (buffer-string) "subtotal = banana
=\n"))))

(ert-deftest tome-saying-seek-again-moves-on ()
  (tome-test-with-buffer "total one total two total" nil
    (transient-mark-mode -1)
    (goto-char 1)
    (tome-test-from-timer "front seek total" "front seek total")
    (should (= (point) 11))
    (goto-char (point-max))
    (tome-test-from-timer "take seek back total" "take seek back total")
    (should (= (point) 16))))

(ert-deftest tome-seek-refuses-text-not-in-the-buffer ()
  (tome-test-with-words
    (should (equal (tome-test--results "chuck seek delta") '(failed)))
    (should (equal (buffer-string) tome-test--words))))

(ert-deftest tome-problem-is-the-diagnostic-on-the-line ()
  (tome-test-with-words
    (setq-local flymake-diagnostic-functions
                (list (lambda (report &rest _)
                        (funcall report (list (flymake-make-diagnostic (current-buffer) 7 11 :error "bad"))))))
    (let ((trusted-content :all))
      (flymake-mode 1)
      (flymake-start nil t))
    (goto-char 1)
    (tome-test-from-timer "chuck problem")
    (should (equal (buffer-string) "alpha gamma\n"))
    (flymake-mode -1)
    (should (equal (tome-test--results "chuck problem") '(failed)))))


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

(provide 'tome-marks-test)
