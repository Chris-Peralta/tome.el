;;; tome-config-test.el --- The example configuration -*- lexical-binding: t -*-

(require 'tome-test-helpers)

(defconst tome-test--example-config
  (expand-file-name "docs/example-config.el" tome-test-tome-dir))

(ert-deftest tome-example-config-loads-without-incant-or-leyline ()
  (let ((args (append '("-Q" "-batch")
                      (mapcan (lambda (dir) (list "-L" dir)) load-path)
                      (list "-l" "tome" "-l" tome-test--example-config
                            "--eval" "(prin1 (list (featurep 'incant-mode) (featurep 'leyline)))"))))
    (with-temp-buffer
      (let ((status (apply #'call-process (expand-file-name invocation-name invocation-directory) nil t nil args)))
        (should (equal (list status (car (last (split-string (buffer-string) "\n" t))))
                       (list 0 "(nil nil)")))))))

(provide 'tome-config-test)
