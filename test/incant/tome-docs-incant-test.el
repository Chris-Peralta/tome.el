;;; tome-docs-incant-test.el --- Docs tests run through incant.el -*- lexical-binding: t -*-

(require 'tome-test-helpers)

(defmacro tome-test-with-mode (&rest body)
  (declare (indent 0))
  `(progn (incant-mode 1)
          (unwind-protect (save-window-excursion ,@body) (incant-mode -1))))


(ert-deftest tome-help-lists-what-to-say-as-renamed ()
  (let ((incant-spoken-forms '(("chuck" . "remove"))))
    (unwind-protect
        (progn
          (customize-set-variable 'tome-custom-commands '(("shout here" vc-next-action)))
          (save-window-excursion (tome-help))
          (with-current-buffer "*tome help*"
            (should (string-search "remove <target>" (buffer-string)))
            (should-not (string-search "chuck <target>" (buffer-string)))
            (should (string-search "shout here\n      tome-say-shout-here  Call `vc-next-action'." (buffer-string)))))
      (customize-set-variable 'tome-custom-commands nil))))

(ert-deftest tome-help-lists-say-each-word-and-what-it-stands-for ()
  (let ((incant-spoken-forms '(("air" . "alpha"))))
    (tome-test-with-buffer "" nil
      (save-window-excursion
        (tome-test-from-timer "help alphabet")
        (with-current-buffer "*tome help*"
          (should (string-match-p "^  alpha +a$" (buffer-string))))
        (tome-test-from-timer "help formatters")
        (with-current-buffer "*tome help*"
          (should (string-match-p "^  snake +hello_world$" (buffer-string))))))))

(ert-deftest tome-describe-function-says-how-to-call-it ()
  (let ((incant-spoken-forms '(("run" . "launch"))))
    (unwind-protect
        (tome-test-with-mode
          (customize-set-variable 'tome-custom-commands '(("shout here" vc-next-action)))
          (describe-function 'vc-next-action)
          (with-current-buffer (help-buffer)
            (should (string-search "Say: \"shout here\", \"launch vc next action\"" (buffer-string))))
          (describe-function 'tome-say-chuck)
          (with-current-buffer (help-buffer)
            (should (string-search "Say: \"chuck <target>\"" (buffer-string))))
          (describe-function 'car)
          (with-current-buffer (help-buffer)
            (should-not (string-search "Say:" (buffer-string)))))
      (customize-set-variable 'tome-custom-commands nil))))

(ert-deftest tome-state-shows-without-minor-mode-lighters ()
  (let ((shown (lambda () (string-search "incant-mode" (format "%S" mode-line-misc-info)))))
    (tome-test-with-mode
      (should (funcall shown))
      (should-not (cadr (assq (quote incant-mode) minor-mode-alist))))
    (should-not (funcall shown))))

(ert-deftest tome-run-command-completes-what-can-be-said ()
  (let* ((offered nil)
         (completing-read-function (lambda (_prompt table &rest _) (setq offered (all-completions "" table)) "")))
    (cl-letf (((symbol-function 'incant--say-later) #'ignore))
      (call-interactively #'incant-run-command))
    (should (member "chuck <target>" offered))
    (should (member "split right" offered))))

(provide 'tome-docs-test-incant)
