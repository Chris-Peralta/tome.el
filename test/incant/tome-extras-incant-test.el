;;; tome-extras-incant-test.el --- Extras tests run through incant.el -*- lexical-binding: t -*-

(require 'tome-test-helpers)

(ert-deftest tome-macros-save-and-load ()
  (tome-test-at "x\n" "\n"
    (let ((tome--macros nil) (last-kbd-macro nil) (kmacro-ring nil)
          (tome-macros-file (make-temp-file "tome-macros")))
      (unwind-protect
          (progn
            (tome-test--live "macro record" "number five" "macro stop"
                                "macro save as twice over" "number one" "macro play twice over")
            (should (equal (buffer-string) "x515\n"))
            (should-not (tome-test-parse "macro play other" 'awake))
            (with-temp-file tome-macros-file
              (prin1 (cons '("older" "spell air") tome--macros) (current-buffer)))
            (setq tome--macros nil)
            (incant-grammar-set-runtime-slot "macro" nil)
            (tome-load-macros)
            (tome-test--live "macro play twice over" "macro play older")
            (should (equal (buffer-string) "x5155a\n")))
        (delete-file tome-macros-file)
        (incant-grammar-set-runtime-slot "macro" nil)))))

(provide 'tome-extras-test-incant)
