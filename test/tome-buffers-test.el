;;; tome-buffers-test.el --- Targets in other windows -*- lexical-binding: t -*-

(require 'tome-test-helpers)

(defmacro tome-test-with-other-window (text other hats &rest body)
  "Like `tome-test-with-buffer' on TEXT, with OTHER shown in a second
window as buffer \"*tome-other*\".  HATS may name that buffer."
  (declare (indent 3))
  `(let ((other-buf (get-buffer-create "*tome-other*")))
     (unwind-protect
         (tome-test-with-buffer ,text ,hats
           (with-current-buffer other-buf
             (buffer-enable-undo)
             (insert ,other)
             (goto-char (point-min))
             (undo-boundary))
           (let ((here (selected-window)))
             (set-window-buffer (split-window) other-buf)
             (select-window here))
           ,@body)
       (kill-buffer other-buf))))

(defconst tome-test--other-hats
  '(("default" ?a 1) ("blue" ?b 7 "*tome-other*") ("green" ?d 1 "*tome-other*")))

(defun tome-test--other ()
  (with-current-buffer "*tome-other*" (buffer-string)))

(ert-deftest tome-edits-a-target-in-another-window-in-place ()
  (tome-test-with-other-window "alpha\n" "delta bravo echo\n" tome-test--other-hats
    (let ((window (selected-window)))
      (goto-char (point-max))
      (tome-test-from-timer "chuck blue bomb")
      (should (equal (tome-test--other) "delta echo\n"))
      (should (equal (buffer-string) "alpha\n"))
      (should (eq (selected-window) window))
      (should (= (point) (point-max))))))

(ert-deftest tome-brings-text-from-another-window-here ()
  (tome-test-with-other-window "alpha " "delta bravo echo\n" tome-test--other-hats
    (goto-char (point-max))
    (tome-test-from-timer "bring blue bomb")
    (should (equal (buffer-string) "alpha bravo"))
    (should (equal (tome-test--other) "delta bravo echo\n"))))

(ert-deftest tome-two-target-commands-cross-buffers ()
  (tome-test-with-other-window "alpha\n" "delta bravo echo\n" tome-test--other-hats
    (tome-test-from-timer "bring air to blue bomb")
    (should (equal (tome-test--other) "delta alpha echo\n"))
    (tome-test-from-timer "swap air with green drum")
    (should (equal (buffer-string) "delta\n"))
    (should (equal (tome-test--other) "alpha alpha echo\n"))))

(ert-deftest tome-take-in-another-window-selects-it ()
  (tome-test-with-other-window "alpha\n" "delta bravo echo\n" tome-test--other-hats
    (transient-mark-mode 1)
    (tome-test-from-timer "take blue bomb")
    (should (eq (window-buffer (selected-window)) (get-buffer "*tome-other*")))
    (with-current-buffer "*tome-other*"
      (should (region-active-p))
      (should (equal (buffer-substring (region-beginning) (region-end)) "bravo")))))

(ert-deftest tome-that-follows-a-target-into-another-buffer ()
  (tome-test-with-other-window "alpha\n" "delta bravo echo\n" tome-test--other-hats
    (tome-test-from-timer "clone blue bomb" "chuck that")
    (should (equal (tome-test--other) "delta bravo echo\n"))
    (should (equal (buffer-string) "alpha\n"))))

(ert-deftest tome-scratch-that-undoes-every-buffer-a-command-changed ()
  (tome-test-with-other-window "alpha\n" "delta bravo echo\n" tome-test--other-hats
    (let ((window (selected-window)))
      (goto-char (point-max))
      (tome-test-from-timer "move blue bomb" "take green drum")
      (should (equal (with-current-buffer buf (buffer-string)) "alpha\nbravo"))
      (should (equal (tome-test--other) "delta echo\n"))
      (tome-test-from-timer "scratch that")
      (should (eq (selected-window) window))
      (tome-test-from-timer "scratch that")
      (should (equal (buffer-string) "alpha\n"))
      (should (equal (tome-test--other) "delta bravo echo\n"))
      (should (= (point) (point-max))))))

(ert-deftest tome-scratch-that-refuses-when-any-changed-buffer-was-typed-in ()
  (tome-test-with-other-window "alpha\n" "delta bravo echo\n" tome-test--other-hats
    (goto-char (point-max))
    (tome-test-from-timer "move blue bomb")
    (with-current-buffer "*tome-other*" (goto-char (point-max)) (insert "typed"))
    (tome-test-from-timer "scratch that")
    (should (equal (buffer-string) "alpha\nbravo"))
    (should (equal (tome-test--other) "delta echo\ntyped"))))

(ert-deftest tome-cursors-cannot-span-buffers ()
  (tome-test-with-other-window "alpha\n" "delta bravo echo\n" tome-test--other-hats
    (let ((messages nil))
      (cl-letf (((symbol-function 'message)
                 (lambda (fmt &rest args) (push (apply #'format fmt args) messages))))
        (tome-test-from-timer "take air and blue bomb"))
      (should (member "incant: cursors can't span buffers" messages))
      (should-not (region-active-p)))
    (tome-test-from-timer "chuck air and blue bomb")
    (should (equal (buffer-string) ""))
    (should (equal (tome-test--other) "delta echo\n"))))

(ert-deftest tome-ranges-stay-in-one-buffer ()
  (tome-test-with-other-window "alpha\n" "delta bravo echo\n" tome-test--other-hats
    (tome-test-from-timer "chuck air past blue bomb")
    (should (equal (buffer-string) "alpha\n"))
    (should (equal (tome-test--other) "delta bravo echo\n"))))

;;; tome-buffers-test.el ends here
