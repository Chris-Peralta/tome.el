;;; tome-scopes-incant-test.el --- Scopes tests run through incant.el -*- lexical-binding: t -*-

(require 'tome-test-helpers)

(ert-deftest tome-scope-funk-with-tree-sitter ()
  (skip-unless (and (fboundp 'treesit-language-available-p) (treesit-language-available-p 'python)))
  (tome-test-with-buffer "def one(a, b):\n    return a\n\ndef two():\n    pass\n" '(("blue" ?r (2 . 4)) ("green" ?b (1 . 11)))
    (python-ts-mode)
    (setq-local incant-vocabulary 'code)
    (tome-test-from-timer "chuck arg green bomb")
    (should (string-prefix-p "def one(a):" (buffer-string)))
    (tome-test-from-timer "chuck funk blue ram")
    (should (string-match-p "\\`\n*def two" (buffer-string)))))

(ert-deftest tome-scope-chuck-first-arg-takes-its-comma ()
  (skip-unless (and (fboundp 'treesit-language-available-p) (treesit-language-available-p 'python)))
  (tome-test-with-buffer "f(alpha, beta)\n" '(("blue" ?a (1 . 2)))
    (python-ts-mode)
    (setq-local incant-vocabulary 'code)
    (tome-test-from-timer "take arg blue air")
    (should (equal (buffer-substring (region-beginning) (region-end)) "alpha"))
    (tome-test-from-timer "chuck arg blue air")
    (should (equal (buffer-string) "f(beta)\n"))))

(ert-deftest tome-scope-statement-with-tree-sitter ()
  (skip-unless (and (fboundp 'treesit-language-available-p) (treesit-language-available-p 'python)))
  (tome-test-with-buffer "def one(a):\n    x = a + 1\n    return x\n" '(("blue" ?a (2 . 8)))
    (python-ts-mode)
    (setq-local incant-vocabulary 'code)
    (tome-test-from-timer "chuck statement blue air")
    (should (string-match-p "\\`def one(a):\n *\n? *return x\n\\'" (buffer-string)))))

(ert-deftest tome-custom-scopes-are-regexp-matches-with-their-own-words ()
  (tome-test-with-buffer "x = foo.bar + a.b\n" '(("blue" ?b 9))
    (transient-mark-mode 1)
    (unwind-protect
        (progn
          (customize-set-variable 'tome-custom-scopes '(("member" "[[:alnum:]]+\\.[[:alnum:].]+" "members")))
          (tome-test-from-timer "take member blue bomb")
          (should (equal (tome-test-selections) '("foo.bar")))
          (tome-test-from-timer "chuck two members")
          (should (equal (buffer-string) "x =\n"))
          (tome-test-from-timer "scratch that" "take every member")
          (should (equal (tome-test-selections) '("foo.bar" "a.b")))
          (save-window-excursion
            (tome-test-from-timer "help scopes")
            (with-current-buffer "*tome help*"
              (should (string-match-p "^  member *$" (buffer-string)))))
          (customize-set-variable 'tome-custom-scopes '(("dot word" "\\.[[:alnum:]]+")))
          (incant--update-slots)
          (should-not (tome-test-parse "take member this" 'awake))
          (should (tome-test-parse "take dot word this" 'code)))
      (customize-set-variable 'tome-custom-scopes nil))
    (should-not (incant--parse "take dot word this"))))

(ert-deftest tome-custom-scopes-keep-the-words-that-mean-something ()
  (tome-test-with-buffer "one\n" nil
    (unwind-protect
        (progn
          (should-error (customize-set-variable 'tome-custom-scopes '(("line" "x"))) :type 'user-error)
          (should-error (customize-set-variable 'tome-custom-scopes '(("person" "@\\w+" "names")))
                        :type 'user-error)
          (customize-set-variable 'tome-custom-scopes '(("person" "@\\w+" "people")))
          (customize-set-variable 'tome-custom-scopes '(("person" "@\\w+" "folks")))
          (incant--update-slots)
          (should-not (tome-test-parse "take two people" 'awake))
          (should (tome-test-parse "take two folks" 'awake)))
      (customize-set-variable 'tome-custom-scopes nil))
    (goto-char 1)
    (tome-test-from-timer "take line")
    (should (equal (tome-test--selection) "one"))))

(provide 'tome-scopes-test-incant)
