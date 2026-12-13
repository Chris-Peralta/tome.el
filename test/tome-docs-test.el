;;; tome-docs-test.el --- The docs agree with the definitions -*- lexical-binding: t -*-

;; tools/docs.sh rewrites the generated docs with `tome-test-docs-write'.

(require 'ert)
(require 'tome)

(defconst tome-test--docs
  (expand-file-name "../docs/" (file-name-directory (or load-file-name buffer-file-name))))

(defconst tome-test--generated-start "<!-- Generated from the definitions by tools/docs.sh. -->\n| | Cursorless / Talon | Tome |\n|---|---|---|\n")
(defconst tome-test--generated-end "<!-- End of generated rows. -->")

(defun tome-test--shipped (registry)
  "REGISTRY's entries in definition order, without those defined at runtime."
  (let ((custom (append (alist-get 'custom-actions incant--tables)
                        (mapcan (lambda (c) (copy-sequence (alist-get (car c) incant--tables)))
                                incant--command-conditions))))
    (seq-remove (lambda (e) (member (car e) custom)) (reverse registry))))

(defun tome-test--md (text)
  "TEXT as Markdown, with argument names such as COUNT in lower case."
  (let ((case-fold-search nil))
    (replace-regexp-in-string
     "\\<\\(COUNT\\|FORMATTER\\|KEYS\\|LANGUAGE\\|NAME\\|POSITION\\|TEXT\\)\\>" #'downcase
     (replace-regexp-in-string "|" "\\\\|" (replace-regexp-in-string "`\\([^`']+\\)'" "`\\1`" text))
     t)))

(defun tome-test--difference-rows ()
  (mapconcat (pcase-lambda (`(,name . ,props))
               (pcase-let ((`(,label ,theirs ,ours) (plist-get props :cursorless)))
                 (format "| %s | %s | %s |\n" (or label name) theirs ours)))
             (seq-filter (lambda (e) (plist-get (cdr e) :cursorless))
                         (append (tome-test--shipped incant--actions) (tome-test--shipped incant--commands)))
             ""))

(defun tome-test--cheat-sheet ()
  (let ((table (lambda (registry)
                 (let ((shipped (mapcar #'car (tome-test--shipped (symbol-value registry)))))
                   (concat "| Say | Does |\n|---|---|\n"
                           (mapconcat (pcase-lambda (`(,name ,sayings ,command))
                                        (when (member name shipped)
                                          (format "| %s | %s |\n" (mapconcat (lambda (s) (format "`%s`" s)) sayings ", ")
                                                  (tome-test--md (tome-help-summary command)))))
                                      (tome-help-entries registry) ""))))))
    (concat "# Actions and commands\n\n"
            "Generated from the definitions by tools/docs.sh; `M-x tome-help`\n"
            "lists the same with your spoken forms and custom rows. Words in\n"
            "`<angle brackets>` name a list or a rule, such as `<target>` for a hat\n"
            "or \"this\" and `<small>` for a number; [brackets] are optional. The\n"
            "last target can also be \"seek\" or \"seek back\" and its text: \"take\n"
            "seek total\" selects the next \"total\" after the cursor. Each is also an\n"
            "Emacs command, `tome-say-` and its words with hyphens: M-x runs an\n"
            "action on the selection or the cursor.\n\n"
            "## Actions\n\n"
            (funcall table 'incant--actions)
            "\n## Commands\n\n"
            (funcall table 'incant--commands))))

(defun tome-test--file (name)
  (with-temp-buffer
    (insert-file-contents (expand-file-name name tome-test--docs))
    (buffer-string)))

(defun tome-test--with-rows (text)
  "TEXT, the differences doc, with its generated rows made anew."
  (let ((start (+ (string-search tome-test--generated-start text) (length tome-test--generated-start)))
        (end (string-search tome-test--generated-end text)))
    (concat (substring text 0 start) (tome-test--difference-rows) (substring text end))))

(defun tome-test-docs-write ()
  (let ((write (lambda (name text)
                 (with-temp-file (expand-file-name name tome-test--docs) (insert text)))))
    (funcall write "differences.md" (tome-test--with-rows (tome-test--file "differences.md")))
    (funcall write "commands.md" (tome-test--cheat-sheet))))

(ert-deftest tome-docs-match-the-definitions ()
  (let ((differences (tome-test--file "differences.md")))
    (should (equal differences (tome-test--with-rows differences))))
  (should (equal (tome-test--file "commands.md") (tome-test--cheat-sheet))))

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

(ert-deftest tome-help-search-lists-the-sayings-with-the-words ()
  (tome-test-with-buffer "" nil
    (save-window-excursion
      (tome-test-from-timer "help search scratch")
      (with-current-buffer "*tome help*"
        (should (string-search "scratch that" (buffer-string)))
        (should-not (string-search "chuck <target>" (buffer-string)))))))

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

(ert-deftest tome-help-names-the-language-only-for-code-words ()
  (tome-test-with-buffer "x = 1\n" nil
    (python-mode)
    (save-window-excursion
      (tome-test-from-timer "help alphabet")
      (with-current-buffer "*tome help*"
        (should (string-match-p "^Alphabet$" (buffer-string))))
      (tome-test-from-timer "help operators")
      (with-current-buffer "*tome help*"
        (help-xref-go-back (current-buffer))
        (should (string-match-p "^Alphabet$" (buffer-string)))
        (help-xref-go-forward (current-buffer))
        (should (string-match-p "^Operators in python" (buffer-string)))
        (should (string-match-p "^  plus +\\+ ?$" (buffer-string)))))))

(ert-deftest tome-help-lists-code-words-with-what-they-type-here ()
  (tome-test-with-buffer "x = 1\n" nil
    (python-mode)
    (save-window-excursion
      (tome-test-from-timer "help operators")
      (with-current-buffer "*tome help*"
        (should (string-match-p "^Operators in python" (buffer-string)))
        (should (string-match-p "^  plus +\\+ ?$" (buffer-string))))
      (tome-test-from-timer "help reserved")
      (with-current-buffer "*tome help*"
        (should (string-match-p "^  return +return" (buffer-string)))
        (should (string-match-p "^  self dot +self\\.$" (buffer-string)))
        (should (string-match-p "^  value error +ValueError$" (buffer-string))))
      (tome-help-functions)
      (with-current-buffer "*tome help*"
        (should (string-match-p "^  length +len$" (buffer-string)))
        (should (string-match-p "^  jason +json$" (buffer-string))))
      (tome-test-from-timer "help pairs")
      (with-current-buffer "*tome help*"
        (should (string-match-p "^  curly +{}$" (buffer-string)))))))

(ert-deftest tome-run-command-completion-shows-what-each-does ()
  (let* ((table (tome--saying-table))
         (annotate (alist-get 'annotation-function (cdr (funcall table "" nil 'metadata)))))
    (should (member "scratch that" (all-completions "scratch" table)))
    (should (string-search "Undo" (funcall annotate "scratch that")))))

(ert-deftest tome-suggests-what-to-say-for-a-typed-command-once ()
  (let ((tome-suggest-sayings t)
        (tome-help--suggested nil)
        (messages nil))
    (cl-letf (((symbol-function 'message) (lambda (fmt &rest args) (push (apply #'format fmt args) messages))))
      (let ((this-command 'other-window)) (tome-help-suggest))
      (let ((this-command 'other-window)) (tome-help-suggest))
      (let ((this-command 'forward-char)) (tome-help-suggest)))
    (should (equal messages '("tome: say \"split next\" for other-window")))))

(defmacro tome-test-with-mode (&rest body)
  (declare (indent 0))
  `(progn (incant-mode 1)
          (unwind-protect (save-window-excursion ,@body) (incant-mode -1))))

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

(provide 'tome-docs-test)
