;;; tome-markup-incant-test.el --- Markup tests run through incant.el -*- lexical-binding: t -*-

(require 'tome-test-helpers)

(ert-deftest tome-elements-and-tags ()
  (tome-test-in-mode #'html-mode tome-test--html "alpha"
    (should (eq (incant-awake-vocabulary) 'awake))
    (should (equal (tome-test-taken "take element") '("<li class=\"x\">alpha</li>")))
    (should (equal (tome-test-taken "take start tag") '("<li class=\"x\">")))
    (should (equal (tome-test-taken "take end tag") '("</li>")))
    (should (equal (tome-test-taken "take every element") '("<li class=\"x\">alpha</li>" "<li>bravo<br/></li>")))
    (should (string-prefix-p "<ul>" (car (tome-test-taken "take grand element"))))
    (should (equal (tome-test-buffer-after "chuck tags")
                   "<ul>\n  alpha\n  <li>bravo<br/></li>\n</ul>\n"))))

;;;; Cells, paint, trim

(ert-deftest tome-org-source-blocks-use-their-language ()
  (skip-unless (treesit-language-available-p 'python))
  (tome-test-in-mode #'org-mode "* Notes\nalpha\n#+begin_src python\ndef put(item):\n    return item\n#+end_src\n" "return"
    (should (eq (incant-awake-vocabulary) 'code))
    (should (equal (tome-test-taken "take funk") '("def put(item):\n    return item")))
    (should (equal (tome-test-taken "take funk name") '("put")))
    (should (equal (tome-test-taken "take every identifier") '("put" "item" "item")))
    (goto-char (point-min))
    (should (equal (tome-test-taken "take funk") (list (point))))))

(ert-deftest tome-force-language ()
  (tome-test-at "def put(item):\n    return item\n" "return"
    (should (eq (incant-awake-vocabulary) 'awake))
    (tome-test-from-timer "force python")
    (should (eq (incant-awake-vocabulary) 'code))
    (should (equal (tome-test-taken "take funk") '("def put(item):\n    return item")))
    (tome-test-from-timer "clear language mode")
    (should (eq (incant-awake-vocabulary) 'awake))))

(ert-deftest tome-code-vocabulary-when-any-window-shows-code ()
  (tome-test-at "plain text\n" "text"
    (let ((code (generate-new-buffer "*tome-code-test*")))
      (unwind-protect
          (progn
            (with-current-buffer code (emacs-lisp-mode))
            (should (eq (incant-awake-vocabulary) 'awake))
            (set-window-buffer (split-window) code)
            (should (eq (incant-awake-vocabulary) 'code))
            (should (equal (tome-test-parse "take funk" (incant-awake-vocabulary))
                           '(:action "take" :modifiers ((:type "containing" :scope "funk")) :mark "this"))))
        (kill-buffer code)))))

(ert-deftest tome-another-windows-own-vocabulary-stays-its-own ()
  (tome-test-at "plain text\n" "text"
    (let ((side (generate-new-buffer "*tome-dictation-test*")))
      (unwind-protect
          (progn
            (with-current-buffer side (setq-local incant-vocabulary 'dictation))
            (set-window-buffer (split-window) side)
            (should (eq (incant-awake-vocabulary) 'awake)))
        (kill-buffer side)))))

(ert-deftest tome-markdown-prose-is-not-code ()
  (skip-unless (tome-test-markdown-p))
  (tome-test-in-mode #'markdown-ts-mode "# Notes\n\nSome \"quoted\" text.\n" "quoted"
    (should (eq (incant-awake-vocabulary) 'awake))
    (should (equal (tome-test-taken "take string") '("\"quoted\"")))))

(ert-deftest tome-markdown-sections-and-code-blocks ()
  (skip-unless (and (tome-test-markdown-p) (treesit-language-available-p 'python)))
  (tome-test-in-mode #'markdown-ts-mode tome-test--markdown "return"
    (font-lock-ensure)
    (should (eq (incant-awake-vocabulary) 'code))
    (should (equal (tome-test-taken "take funk") '("def put(item):\n    return item")))
    (should (equal (tome-test-taken "take funk name") '("put")))
    (should (string-prefix-p "# One" (car (tome-test-taken "take section")))))
  (tome-test-in-mode #'markdown-ts-mode tome-test--markdown "quoted"
    (font-lock-ensure)
    (should (equal (tome-test-taken "take string") '("\"quoted\"")))
    (should (equal (tome-test-taken "take every section") (list (string-trim-right tome-test--markdown))))
    (goto-char (point-max))
    (should (equal (tome-test-taken "take section") '("## Sub\n\nmore")))))

;;; tome-markup-test.el ends here

(provide 'tome-markup-test-incant)
