;;; tome-markup-test.el --- Markup scopes, embedded code, forced languages -*- lexical-binding: t -*-

(require 'tome-test-helpers)

(defmacro tome-test-in-mode (mode text pos &rest body)
  "As `tome-test-at', in major MODE."
  (declare (indent 3))
  `(tome-test-at ,text ,pos
     (let ((pt (point))) (delay-mode-hooks (funcall ,mode)) (goto-char pt))
     ,@body))

;;;; Sections

(defconst tome-test--org "* One\nintro\n** Sub\nbravo here\n* Two\nend\n")

(ert-deftest tome-org-sections ()
  (tome-test-in-mode #'org-mode tome-test--org "bravo"
    (should (equal (tome-test-taken "take section") '("** Sub\nbravo here")))
    (should (equal (tome-test-taken "take grand section") '("* One\nintro\n** Sub\nbravo here")))
    (should (equal (tome-test-taken "take every section") '("** Sub\nbravo here"))))
  (tome-test-in-mode #'org-mode tome-test--org "intro"
    (should (equal (tome-test-taken "take every section") '("* One\nintro\n** Sub\nbravo here" "* Two\nend")))
    (should (equal (tome-test-taken "take next section") '("* Two\nend"))))
  (tome-test-in-mode #'org-mode "* One\nintro\n\n* Two\nend\n" "\n* Two"
    (should (equal (tome-test-taken "take section") '("* One\nintro")))
    (goto-char (point-max))
    (should (equal (tome-test-taken "take section") '("* Two\nend")))))

(defconst tome-test--latex
  "\\documentclass{article}
\\begin{document}
\\section{One}
alpha \\emph{word} here
\\subsection{Sub}
\\begin{itemize}
\\item bravo
\\end{itemize}
\\section{Two}
end
\\end{document}
")

(ert-deftest tome-latex-scopes ()
  (tome-test-in-mode #'latex-mode tome-test--latex "bravo"
    (should (equal (tome-test-taken "take sub section")
                   '("\\subsection{Sub}\n\\begin{itemize}\n\\item bravo\n\\end{itemize}")))
    (should (equal (tome-test-taken "take section")
                   '("\\section{One}\nalpha \\emph{word} here\n\\subsection{Sub}\n\\begin{itemize}\n\\item bravo\n\\end{itemize}")))
    (should (equal (tome-test-taken "take environment") '("\\begin{itemize}\n\\item bravo\n\\end{itemize}")))
    (should (string-prefix-p "\\begin{document}" (car (tome-test-taken "take grand environment"))))
    (should (equal (tome-test-taken "take chapter") (list (point)))))
  (tome-test-in-mode #'latex-mode tome-test--latex "word"
    (should (equal (tome-test-taken "take command") '("\\emph{word}")))
    (should (equal (length (tome-test-taken "take every section")) 2))
    (should (equal (cadr (tome-test-taken "take every section")) "\\section{Two}\nend"))))

;;;; Elements and tags

(defconst tome-test--html "<ul>\n  <li class=\"x\">alpha</li>\n  <li>bravo<br/></li>\n</ul>\n")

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

(ert-deftest tome-notebook-cells ()
  (tome-test-in-mode #'python-mode "x = 1\n# %%\nalpha = 2\n\n# %% second\nbravo = 3\n" "alpha"
    (should (equal (tome-test-taken "take code cell") '("# %%\nalpha = 2")))
    (should (equal (tome-test-taken "take every code cell") '("x = 1" "# %%\nalpha = 2" "# %% second\nbravo = 3")))))

(ert-deftest tome-left-and-right-paint-and-trim ()
  (tome-test-at "one foo.bar-baz ( alpha ) two\n" "-baz"
    (should (equal (tome-test-taken "take left paint") '("foo.bar")))
    (should (equal (tome-test-taken "take right paint") '("-baz")))
    (should (equal (tome-test-taken "take trim inside round air") '("alpha")))))

;;;; Place

(ert-deftest tome-place-sets-where-instances-are-found ()
  (tome-test-at "alpha one alpha (bravo two alpha) alpha\n" "one"
    (tome-test-from-timer "place round blue bomb")
    (should (equal (tome-test-taken "take every instance air") '("alpha")))
    (should (equal (length (tome-test-taken "take every instance air")) 4))
    (tome-test-from-timer "place blue bomb" "take next instance air")
    (should (equal (region-beginning) (1+ (string-search "alpha)" (buffer-string)))))
    (tome-test-from-timer "take next instance air")
    (should (equal (region-beginning) (1+ (string-search "alpha (" (buffer-string)))))))

;;;; Code in another language

(ert-deftest tome-org-source-blocks-use-their-language ()
  (skip-unless (treesit-language-available-p 'python))
  (tome-test-in-mode #'org-mode "* Notes\nalpha\n#+begin_src python\ndef put(item):\n    return item\n#+end_src\n" "return"
    (should (eq (incant-awake-vocabulary) 'code))
    (should (equal (tome-test-taken "take funk") '("def put(item):\n    return item")))
    (should (equal (tome-test-taken "take funk name") '("put")))
    (should (equal (tome-test-taken "take every identifier") '("put" "item" "item")))
    (goto-char (point-min))
    (should (equal (tome-test-taken "take funk") (list (point))))))

(ert-deftest tome-org-source-blocks-follow-org-src-lang-modes ()
  (skip-unless (treesit-language-available-p 'python))
  (let ((org-src-lang-modes '(("snake" . python) ("lispy" . emacs-lisp))))
    (tome-test-in-mode #'org-mode "#+begin_src snake\ndef put(item):\n    return item\n#+end_src\n" "return"
      (should (equal (tome-test-taken "take funk name") '("put"))))
    (tome-test-in-mode #'org-mode "#+begin_src lispy\n(defun put (item) item)\n#+end_src\n" "item)"
      (should (equal (tome-test-taken "take funk") '("(defun put (item) item)"))))))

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
            (should (equal (incant-parse "take funk" (incant-awake-vocabulary))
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

(ert-deftest tome-attribute-with-tree-sitter ()
  (tome-test-python "x = obj.attr + 1\n" "attr"
    (should (equal (tome-test-taken "take attribute") '("obj.attr")))))

;;;; Markdown, with markdown-ts-mode

(defun tome-test-markdown-p ()
  (and (require 'markdown-ts-mode nil t)
       (treesit-language-available-p 'markdown)
       (treesit-language-available-p 'markdown-inline)))

(defconst tome-test--markdown
  "# One\n\nSome \"quoted\" text.\n\n```python\n# not a heading\ndef put(item):\n    return item\n```\n\n## Sub\n\nmore\n")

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
