;;; tome-modifiers-incant-test.el --- Modifiers tests run through incant.el -*- lexical-binding: t -*-

(require 'tome-test-helpers)

(ert-deftest tome-code-vocabulary-follows-the-parser ()
  (skip-unless (and (fboundp 'treesit-language-available-p) (treesit-language-available-p 'python)))
  (tome-test-with-buffer "x = [1, 2]\n" nil
    (text-mode)
    (treesit-parser-create 'python)
    (should (eq (incant-buffer-vocabulary) 'code))))

;;; tome-modifiers-test.el ends here

(provide 'tome-modifiers-test-incant)
