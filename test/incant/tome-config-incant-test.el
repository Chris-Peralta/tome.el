;;; tome-config-incant-test.el --- Config tests run through incant.el -*- lexical-binding: t -*-

(require 'tome-test-helpers)

(ert-deftest tome-example-config-loads-and-its-words-parse ()
  :tags '(incant)
  (let* ((said '("take path drum" "remove two paths" "take email drum" "remove line top"
                 "push down drum" "save all" "brief okay" "take alpha" "undo that"
                 "shout hello" "math spaceship" "put end" "import open struct"))
         (check `(with-temp-buffer
                   (setq incant-parse-program ,incant-parse-program)
                   (incant-mode 1)
                   (incant--update-slots)
                   (prin1 (seq-remove (lambda (s) (incant-parse s 'awake)) ',said))))
         (args (append '("-Q" "-batch")
                       (mapcan (lambda (dir) (list "-L" dir)) load-path)
                       (list "-l" "incant-mode" "-l" "tome" "-l" tome-test--example-config "--eval" (prin1-to-string check)))))
    (with-temp-buffer
      (let ((status (apply #'call-process (expand-file-name invocation-name invocation-directory) nil t nil args)))
        (should (equal (list status (car (last (split-string (buffer-string) "\n" t))))
                       (list 0 "nil")))))))

(provide 'tome-config-test-incant)
