;;; tome-scopes-test.el --- Scope tests -*- lexical-binding: t -*-

(require 'tome-test-helpers)

(defconst tome-test--elisp "(defun one (a)\n  (list a 1))\n\n(defun two (b)\n  (+ b 2))\n")

(defmacro tome-test-with-code (text hats &rest body)
  (declare (indent 2))
  `(tome-test-with-buffer ,text ,hats
     (emacs-lisp-mode)
     ,@body))

(ert-deftest tome-scope-funk-without-tree-sitter-uses-defun ()
  (tome-test-with-code tome-test--elisp '(("blue" ?l (2 . 3)))
    (tome-test-from-timer "chuck funk blue lamp")
    (should (equal (buffer-string) "(defun two (b)\n  (+ b 2))\n"))))

(ert-deftest tome-scope-arg-without-tree-sitter-uses-sexp ()
  (tome-test-with-code tome-test--elisp '(("default" ?b (4 . 12)))
    (goto-char (point-max))
    (tome-test-from-timer "bring arg bomb")
    (should (string-suffix-p "2))\nb" (buffer-string)))))

(ert-deftest tome-scope-line-selects-the-line ()
  (tome-test-with-code tome-test--elisp '(("pink" ?l (2 . 3)))
    (transient-mark-mode 1)
    (tome-test-from-timer "take line pink lamp")
    (should (equal (buffer-substring (region-beginning) (region-end)) "(list a 1))"))))

(ert-deftest tome-scope-statement-without-tree-sitter-uses-the-line ()
  (tome-test-with-code tome-test--elisp '(("pink" ?l (2 . 3)))
    (transient-mark-mode 1)
    (tome-test-from-timer "take statement pink lamp")
    (should (equal (buffer-substring (region-beginning) (region-end)) "(list a 1))"))))

(ert-deftest tome-scope-is-one-undo-step-for-nope ()
  (tome-test-with-code tome-test--elisp '(("blue" ?l (2 . 3)))
    (tome-test-from-timer "chuck funk blue lamp" "scratch that")
    (should (equal (buffer-string) tome-test--elisp))))

(ert-deftest tome-scopes-work-in-programming-modes-by-default ()
  (tome-test-with-buffer tome-test--elisp '(("blue" ?l (2 . 3)))
    (emacs-lisp-mode)
    (tome-test-from-timer "chuck funk blue lamp")
    (should (equal (buffer-string) "(defun two (b)\n  (+ b 2))\n"))))

(ert-deftest tome-scopes-are-not-in-the-default-vocabulary ()
  (tome-test-with-buffer tome-test--elisp '(("blue" ?l (2 . 3)))
    (tome-test-from-timer "chuck funk blue lamp")
    (should (equal (buffer-string) tome-test--elisp))))

(ert-deftest tome-clone-line-keeps-indentation ()
  (tome-test-with-code tome-test--elisp '(("pink" ?l (2 . 3)))
    (tome-test-from-timer "clone line pink lamp")
    (should (string-prefix-p "(defun one (a)\n  (list a 1))\n  (list a 1))\n" (buffer-string)))))

(ert-deftest tome-bring-funk-after-funk-leaves-a-blank-line ()
  (tome-test-with-code tome-test--elisp '(("blue" ?l (2 . 3)) ("red" ?p (5 . 3)))
    (tome-test-from-timer "bring funk blue lamp after funk red pit")
    (should (equal (buffer-string)
                   (concat tome-test--elisp "\n(defun one (a)\n  (list a 1))\n")))))

(defmacro tome-test-with-python (text hats &rest body)
  (declare (indent 2))
  `(progn
     (skip-unless (and (fboundp 'treesit-language-available-p) (treesit-language-available-p 'python)))
     (tome-test-with-buffer ,text ,hats
       (python-ts-mode)
       (transient-mark-mode 1)
       ,@body)))

(ert-deftest tome-every-arg-around-point ()
  (tome-test-with-python "f(alpha, g(beta), gamma)\n" '(("blue" ?b (1 . 11)))
    (goto-char 4)
    (tome-test-from-timer "take every arg")
    (should (equal (tome-test-selections) '("alpha" "g(beta)" "gamma")))
    (tome-test-from-timer "chuck every arg blue bomb")
    (should (equal (buffer-string) "f(alpha, g(), gamma)\n"))
    (tome-test-from-timer "chuck every arg")
    (should (equal (buffer-string) "f()\n"))))

(ert-deftest tome-every-statement-in-a-block ()
  (tome-test-with-python "def one(a):\n    x = a + 1\n    return x\n" '(("blue" ?a (2 . 8)))
    (tome-test-from-timer "take every statement blue air")
    (should (equal (tome-test-selections) '("x = a + 1" "return x")))))

(ert-deftest tome-scope-node-types-per-language ()
  (tome-test-with-python "@cache\ndef one(a):\n    return a\n" '(("blue" ?r (3 . 4)))
    (let ((tome-scopes-node-types '((python ("unit" . "\\`decorator\\'")))))
      (tome-test-from-timer "take every unit")
      (should (equal (tome-test-selections) '("@cache"))))
    (let ((tome-scopes-node-types '((python ("class" . defun)))))
      (tome-test-from-timer "take class blue ram")
      (should (equal (tome-test-selections) '("def one(a):\n    return a")))
      (tome-test-from-timer "take every funk")
      (should (equal (tome-test-selections) '("def one(a):\n    return a"))))))

(ert-deftest tome-scope-node-types-apply-to-take-and-every ()
  (tome-test-with-python "x = f(a, k=1, j=2)\n" '(("blue" ?f (1 . 4)) ("green" ?k (1 . 9)))
    (let ((tome-scopes-node-types '((python ("name" . "\\`call\\'")))))
      (tome-test-from-timer "take name blue fine")
      (should (equal (tome-test-selections) '("f(a, k=1, j=2)"))))
    (let ((tome-scopes-node-types '((python ("arg" . "\\`keyword_argument\\'")))))
      (tome-test-from-timer "take every arg green crunch")
      (should (equal (tome-test-selections) '("k=1" "j=2"))))))

(ert-deftest tome-every-funk-in-the-buffer ()
  (tome-test-with-code tome-test--elisp nil
    (transient-mark-mode 1)
    (tome-test-from-timer "take every funk")
    (should (equal (tome-test-selections)
                   '("(defun one (a)\n  (list a 1))" "(defun two (b)\n  (+ b 2))")))))

(ert-deftest tome-every-line-in-a-paragraph-or-a-scope ()
  (tome-test-with-code tome-test--elisp '(("blue" ?l (2 . 3)))
    (goto-char 1)
    (tome-test-from-timer "front every line")
    (should (equal (tome-test-selections) '(1 18)))
    (tome-test-from-timer "chuck every line funk blue lamp")
    (should (equal (buffer-string) "(defun two (b)\n  (+ b 2))\n"))))

(ert-deftest tome-every-arg-without-tree-sitter-uses-sexps ()
  (tome-test-with-code tome-test--elisp '(("blue" ?l (2 . 3)))
    (transient-mark-mode 1)
    (tome-test-from-timer "take every arg blue lamp")
    (should (equal (tome-test-selections) '("list" "a" "1")))))

(ert-deftest tome-custom-scopes-match-within-lines-and-skip-empty-matches ()
  (tome-test-with-buffer "a,b\nc,d\n" nil
    (transient-mark-mode 1)
    (unwind-protect
        (progn
          (customize-set-variable 'tome-custom-scopes '(("field" "[^,]+") ("num" "[0-9]*")))
          (tome-test-from-timer "take every field")
          (should (equal (tome-test-selections) '("a" "b" "c" "d")))
          (should (equal (tome-test--results "take every num") '(failed))))
      (customize-set-variable 'tome-custom-scopes nil))))

(defun tome-test--said-in (setup text hats command)
  "Buffer text, with point shown as |, after COMMAND in TEXT set up by SETUP."
  (tome-test-with-buffer text hats
    (funcall setup)
    (goto-char (point-min))
    (tome-test-from-timer command)
    (insert "|")
    (buffer-string)))

(defun tome-test--python (&rest args)
  (unless (and (fboundp 'treesit-language-available-p) (treesit-language-available-p 'python))
    (ert-skip "no Python grammar"))
  (apply #'tome-test--said-in #'python-ts-mode args))

(ert-deftest tome-pour-and-drink-start-a-new-instance-of-the-scope ()
  (pcase-dolist (`(,text ,hats ,said ,after)
                 '(("f(a)\n" (("blue" ?a 3)) "pour arg blue air" "f(a, |)\n")
                   ("f(a)\n" (("blue" ?a 3)) "drink arg blue air" "f(|, a)\n")
                   ("f(a, b)\n" (("blue" ?a 3)) "pour arg blue air" "f(a, |, b)\n")
                   ("f(\n    a,\n    b\n)\n" (("blue" ?a 8)) "pour arg blue air" "f(\n    a,\n    |,\n    b\n)\n")
                   ("f(\n    a,\n    b\n)\n" (("blue" ?b 15)) "drink arg blue bomb" "f(\n    a,\n    |,\n    b\n)\n")
                   ("f(\n    a,\n    b,\n)\n" (("blue" ?b 15)) "pour arg blue bomb" "f(\n    a,\n    b,\n    |,\n)\n")
                   ("x = [a, b]\n" (("blue" ?b 9)) "pour item blue bomb" "x = [a, b, |]\n")
                   ("x = [\n    a,\n    b,\n]\n" (("blue" ?a 11)) "pour item blue air" "x = [\n    a,\n    |,\n    b,\n]\n")
                   ("def a():\n    pass\n" (("blue" ?a 5)) "pour funk blue air" "def a():\n    pass\n\n|\n")
                   ("class C:\n    def a(self):\n        pass\n" (("blue" ?a 18)) "pour funk blue air"
                    "class C:\n    def a(self):\n        pass\n\n    |\n")
                   ("foo bar\n" (("blue" ?f 1)) "pour token blue fine" "foo | bar\n")
                   ("foo bar\n" (("blue" ?b 5)) "drink token blue bomb" "foo | bar\n")
                   ("def a():\n    pass\n" (("blue" ?a 5)) "pour blue air" "def a():\n    |\n    pass\n")
                   ("def a():\n    pass\n" (("blue" ?a 5)) "pour line blue air" "def a():\n    |\n    pass\n")))
    (should (equal (list said (tome-test--python text hats said)) (list said after)))))

(ert-deftest tome-pour-block-adds-a-paragraph ()
  (should (equal (tome-test--said-in #'text-mode "one\n\ntwo\n" '(("blue" ?o 1)) "pour block blue ox")
                 "one\n\n|\n\ntwo\n")))

(ert-deftest tome-pour-arg-in-lisp-separates-with-a-space-or-a-line ()
  (should (equal (tome-test--said-in #'emacs-lisp-mode "(foo a b)\n" '(("blue" ?a 6)) "pour arg blue air")
                 "(foo a | b)\n"))
  (should (equal (tome-test--said-in #'emacs-lisp-mode "(foo a\n     b)\n" '(("blue" ?a 6)) "pour arg blue air")
                 "(foo a\n     |\n     b)\n")))

(ert-deftest tome-pour-follows-each-target-s-scope ()
  (should (equal (tome-test--said-in #'emacs-lisp-mode "(foo a b)\n\n(bar c)\n" '(("blue" ?a 6) ("blue" ?c 17))
                                        "pour arg blue air and line blue cap")
                 "(foo a  b)\n\n(bar c)\n|\n")))

(ert-deftest tome-pour-arg-in-a-lisp-code-block ()
  (should (equal (tome-test--said-in #'org-mode "#+begin_src emacs-lisp\n(foo a b)\n#+end_src\n" '(("blue" ?a 29))
                                        "pour arg blue air")
                 "#+begin_src emacs-lisp\n(foo a | b)\n#+end_src\n")))

(ert-deftest tome-prose-paragraphs-keep-their-own-indentation ()
  (should (equal (tome-test--said-in #'text-mode "  one\n\ntwo\n" '(("blue" ?o 3) ("blue" ?t 8))
                                        "bring block blue trap after block blue ox")
                 "|  one\n\ntwo\n\ntwo\n"))
  (should (equal (tome-test--said-in #'text-mode "  one\n\ntwo\n" '(("blue" ?o 3)) "pour block blue ox")
                 "  one\n\n|\n\ntwo\n")))

(ert-deftest tome-bring-after-arg-in-a-call-spanning-lines ()
  (should (equal (tome-test--python "f(\n    a,\n    b\n)\nc\n" '(("blue" ?a 8) ("blue" ?c 19))
                                       "bring blue cap after arg blue air")
                 "|f(\n    a,\n    c,\n    b\n)\nc\n")))

(ert-deftest tome-pour-arg-is-one-undo-step ()
  (unless (and (fboundp 'treesit-language-available-p) (treesit-language-available-p 'python))
    (ert-skip "no Python grammar"))
  (tome-test-with-python "f(a)\n" '(("blue" ?a 3))
    (tome-test-from-timer "pour arg blue air" "say b")
    (should (equal (buffer-string) "f(a, b)\n"))
    (tome-test-from-timer "scratch that" "scratch that")
    (should (equal (buffer-string) "f(a)\n"))))
