;;; tome-help.el --- What to say, from the definitions -*- lexical-binding: t -*-

;; SPDX-License-Identifier: AGPL-3.0-or-later

;;; Commentary:

;; `tome-help' lists every action and command, custom ones included,
;; with how to say it after `incant-spoken-forms' and the first
;; sentence of its documentation.

;;; Code:

(require 'help-mode)
(require 'tome-act)
(require 'tome-dictate)
(require 'tome-snippets)
(require 'tome-words)

(defun tome-help-summary (command)
  "The first sentence of COMMAND's documentation, on one line."
  (let ((doc (string-replace "\n" " " (car (split-string (or (documentation command t) "") "\n\n")))))
    (if (string-match "\\`.*?\\.\\( \\|\\'\\)" doc) (string-trim (match-string 0 doc)) doc)))

(defun tome-help-entries (registry)
  "REGISTRY's entries in definition order, as (NAME SAYINGS COMMAND)."
  (mapcar (pcase-lambda (`(,name . ,props))
            (list name (or (incant-grammar-sayings name) (list name)) (plist-get props :command)))
          (reverse (symbol-value registry))))

(defun tome-help--section (title registry &optional filter)
  "Insert REGISTRY's entries under TITLE, only those with a saying
containing FILTER when it is non-nil."
  (insert (propertize title 'face 'help-for-help-header) "\n\n")
  (pcase-dolist (`(,_ ,sayings ,command) (tome-help-entries registry))
    (when (or (not filter) (seq-some (lambda (s) (string-search filter s)) sayings))
      (dolist (saying sayings)
        (insert "  " saying "\n"))
      (insert "      ")
      (insert-text-button (symbol-name command) 'type 'help-function 'help-args (list command))
      (insert "  " (tome-help-summary command) "\n"))))

(defun tome-help-sayings (function &optional no-run)
  "What to say to call FUNCTION: the actions and commands that are it or
call it, and \"run\" for a command unless NO-RUN."
  (append
   (mapcan (pcase-lambda (`(,name . ,props))
             (when (memq function (list (plist-get props :command) (plist-get props :calls)))
               (copy-sequence (or (incant-grammar-sayings name) (list name)))))
           (append (reverse incant--actions) (reverse incant--commands)))
   (when-let* (((not no-run))
               ((commandp function))
               (spoken (tome-commands--spoken (symbol-name function)))
               ((eq (tome-commands-lookup spoken) function)))
     (list (concat (incant-grammar--spoken "run") " " spoken)))))

(defcustom tome-suggest-sayings nil
  "Non-nil to show, the first time a command is typed, what to say for it,
when an action or command calls it."
  :type 'boolean
  :group 'tome)

(defvar tome-help--suggested nil
  "The commands whose saying was shown.")

(defun tome-help-suggest ()
  "Show what to say for the command just typed, once per command; for
`post-command-hook'."
  (let ((called incant-loop--called))
    (setq incant-loop--called nil)
    (when-let* ((tome-suggest-sayings)
                (command this-command)
                ((symbolp command))
                ((not (eq command called)))
                ((not (get command 'incant-name)))
                ((not (memq command tome-help--suggested)))
                ((not (memq command '(self-insert-command incant-voice-command incant-loop--call
                                                          incant-loop--read)))))
      (push command tome-help--suggested)
      (when-let* ((sayings (tome-help-sayings command t)))
        (message "tome: say %s for %s"
                 (mapconcat (lambda (s) (format "\"%s\"" s)) sayings " or ") command)))))

(defun tome-help-describe-function (function)
  "Say how to call FUNCTION by voice, for `describe-function'."
  (when-let* ((sayings (tome-help-sayings function)))
    (insert "\n  Say: " (mapconcat (lambda (s) (format "\"%s\"" s)) sayings ", ") "\n")))

(defun tome-help--setup-xref (item interactive-p)
  "`help-setup-xref' for *tome help*, which it would leave for *Help*,
so its back and forward buttons work."
  (with-current-buffer (get-buffer-create "*tome help*")
    (unless (derived-mode-p 'help-mode) (help-mode))
    (let ((help-xref-following t))
      (help-setup-xref item interactive-p))))

;;;###autoload
(defun tome-help (&optional filter)
  "List what to say for every action and command, or with FILTER, a
string, those whose sayings contain it."
  (interactive)
  (tome-help--setup-xref (list #'tome-help filter) (called-interactively-p 'interactive))
  (with-help-window "*tome help*"
    (with-current-buffer standard-output
      (insert "Words in <angle brackets> name a list or a rule, such as <target>\n"
              "for a hat or \"this\" and <small> for a number; [brackets] are optional.\n"
              "The last target can also be \"seek\" or \"seek back\" and its text:\n"
              "\"take seek total\".\n"
              "The lists: M-x tome-help-list.\n\n")
      (tome-help--section "Actions" 'incant--actions filter)
      (insert "\n")
      (tome-help--section "Commands" 'incant--commands filter))))

(defun tome-help-search (text)
  "List what to say for the actions and commands said with TEXT."
  (interactive (list (read-string "Search what to say: ")))
  (tome-help (incant-grammar-normalize text)))

(defconst tome-help--code-slots
  '(("operator" . :operators) ("comparison" . :comparisons) ("keyword" . :keywords)
    ("codetype" . :types) ("snippet" . :snippets) ("phrase" . :phrases) ("annotation" . :annotations)
    ("exception" . :exceptions) ("codefunction" . :functions) ("codemethod" . :methods)
    ("library" . :libraries))
  "The slots whose words type code, and their language property.")

(defun tome-help--value (slot word language own)
  "What WORD of SLOT stands for, for the lists, or nil.  Code words stand
for what they type in LANGUAGE, (NAME . PROPERTIES), when non-nil, but
the snippets named in OWN, which `tome-snippet-functions' inserts."
  (pcase slot
    ((or "letter" "symbol")
     (let ((char (tome-words-letter-char word))) (and char (string char))))
    ("formatter" (tome-dictate-format word "hello world"))
    ("pair" (let ((d (tome-scopes-delimiters word))) (concat (car d) (cdr d))))
    ((guard (and language (assoc slot tome-help--code-slots)))
     (let ((typed (cdr (assoc word (plist-get (cdr language)
                                              (cdr (assoc slot tome-help--code-slots)))))))
       (cond ((equal slot "snippet")
              (and typed (not (member word own)) (car (split-string typed "\n"))))
             ((consp typed) (concat (car typed) "|" (cdr typed)))
             (t typed))))))

(defconst tome-help--lists
  '(("alphabet" "letter") ("symbols" "symbol") ("formatters" "formatter")
    ("scopes" "scope" "codescope" "customscope") ("modifiers" "modifier" "range" "slice" "relative" "every" "grand" "last")
    ("marks" "mark" "custommark" "register" "row" "longrow") ("colors" "color") ("shapes" "shape")
    ("pairs" "pair") ("keys" "modkey" "arrow" "specialkey" "fkey")
    ("operators" "operator" "comparison") ("keywords" "keyword" "codetype" "phrase" "annotation" "exception")
    ("functions" "codefunction" "codemethod" "library") ("snippets" "snippet"))
  "The lists `tome-help-list' shows: (NAME SLOT...).")

(defun tome-help-list (name &optional language)
  "List the words of the list NAME, a key of `tome-help--lists', as said
now, with what each stands for; code words with what they type in
LANGUAGE, (NAME . PROPERTIES), or the language at point."
  (interactive (list (completing-read "List: " (mapcar #'car tome-help--lists) nil t)))
  (let* ((slots (cdr (assoc name tome-help--lists)))
         (language (and (seq-some (lambda (slot) (assoc slot tome-help--code-slots)) slots)
                        (or language (ignore-errors (tome-code-language)))))
         (own (and (member "snippet" slots) (tome-snippets--call :names))))
    (tome-help--setup-xref (list #'tome-help-list name language) (called-interactively-p 'interactive))
    (with-help-window "*tome help*"
      (with-current-buffer standard-output
        (insert (propertize (capitalize name) 'face 'help-for-help-header)
                (if language (format " in %s" (car language)) "") "\n\n")
        (dolist (slot slots)
          (dolist (word (cdr (assoc slot (incant-grammar-slots))))
            (let ((value (tome-help--value slot word language own)))
              (insert (format "  %-20s%s\n" (incant-grammar--spoken word) (or value ""))))))))))

(defun tome-help-alphabet ()
  "List the letter words."
  (interactive)
  (tome-help-list "alphabet"))

(defun tome-help-symbols ()
  "List the symbol words."
  (interactive)
  (tome-help-list "symbols"))

(defun tome-help-formatters ()
  "List the formatters, each formatting \"hello world\"."
  (interactive)
  (tome-help-list "formatters"))

(defun tome-help-scopes ()
  "List the scope words."
  (interactive)
  (tome-help-list "scopes"))

(defun tome-help-keys ()
  "List the key words."
  (interactive)
  (tome-help-list "keys"))

(defun tome-help-pairs ()
  "List the paired delimiters."
  (interactive)
  (tome-help-list "pairs"))

(defun tome-help-operators ()
  "List the operators and comparisons, with what each types here."
  (interactive)
  (tome-help-list "operators"))

(defun tome-help-keywords ()
  "List the keywords, types, phrases, annotations and exceptions, with what
each types here."
  (interactive)
  (tome-help-list "keywords"))

(defun tome-help-functions ()
  "List the common functions, methods and libraries, with what each
names here."
  (interactive)
  (tome-help-list "functions"))

(defun tome-help-snippets ()
  "List the snippets, with the first line of each the language here defines."
  (interactive)
  (tome-help-list "snippets"))

(provide 'tome-help)
;;; tome-help.el ends here
