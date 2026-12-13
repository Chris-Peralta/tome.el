;;; tome-dictate.el --- Dictation formatters -*- lexical-binding: t -*-

;; SPDX-License-Identifier: AGPL-3.0-or-later

;;; Commentary:

;; "say hello world" inserts "hello world"; "snake get user" inserts
;; "get_user".  The first word names the formatter.  In dictation mode,
;; prose is typed as Talon types it: spoken punctuation, a space between
;; phrases and a capital at the start of a sentence.

;;; Code:

(require 'subr-x)
(require 'incant-grammar)
(require 'incant-actions)

(defvar tome-dictate--formatters nil
  "Alist of (WORD FUNCTION . PROPERTIES), from `tome-define-formatter'.")

(defun tome-define-formatter (word function &rest properties)
  "Make the formatter WORD write dictated text with FUNCTION, which takes
the list of words said and returns the text.  With :prose t in
PROPERTIES, the text is prose: punctuation before it is followed by a
space.  The word is heard at once, in \"WORD <text>\" and \"format WORD
at <target>\"."
  (setq tome-dictate--formatters
        (append (assoc-delete-all word tome-dictate--formatters)
                (list (cons word (cons function properties))))))

(defun tome-dictate-formatters ()
  "The formatter words."
  (mapcar #'car tome-dictate--formatters))

(defun tome-dictate--initial (word)
  (if (string-empty-p word) word (concat (upcase (substring word 0 1)) (substring word 1))))

(defun tome-dictate-format (formatter text)
  "TEXT, words separated by spaces, written the way FORMATTER says."
  (funcall (car (or (cdr (assoc formatter tome-dictate--formatters))
                    (error "Unknown formatter %S" formatter)))
           (split-string text)))

(defun tome-dictate--prose-p (formatter)
  (plist-get (cddr (assoc formatter tome-dictate--formatters)) :prose))

(defun tome-dictate--joiner (separator &optional each)
  "A formatter joining the words with SEPARATOR, each changed by EACH."
  (lambda (words) (mapconcat (or each #'identity) words separator)))

(pcase-dolist (`(,word ,function . ,properties)
               `(("say" ,(tome-dictate--joiner " ") :prose t)
                 ("sentence" ,(lambda (w) (tome-dictate--initial (string-join w " "))) :prose t)
                 ("title" ,(tome-dictate--joiner " " #'tome-dictate--initial) :prose t)
                 ("snake" ,(tome-dictate--joiner "_"))
                 ("dash" ,(tome-dictate--joiner "-"))
                 ("constant" ,(tome-dictate--joiner "_" #'upcase))
                 ("camel" ,(lambda (w) (concat (car w) (mapconcat #'tome-dictate--initial (cdr w) ""))))
                 ("pascal" ,(tome-dictate--joiner "" #'tome-dictate--initial))
                 ("all cap" ,(tome-dictate--joiner " " #'upcase))
                 ("all down" ,(tome-dictate--joiner " " #'downcase))
                 ("dotted" ,(tome-dictate--joiner "."))
                 ("dub string" ,(lambda (w) (format "\"%s\"" (string-join w " "))))
                 ("string" ,(lambda (w) (format "'%s'" (string-join w " "))))
                 ("dunder" ,(tome-dictate--joiner "__"))
                 ("packed" ,(tome-dictate--joiner "::"))
                 ("padded" ,(lambda (w) (format " %s " (string-join w " "))))
                 ("slasher" ,(lambda (w) (concat "/" (string-join w "/"))))
                 ("conga" ,(tome-dictate--joiner "/"))
                 ("smash" ,(tome-dictate--joiner ""))
                 ("trot" ,(lambda (w) (concat (string-join w " ") " ")) :prose t)
                 ("proud" ,(lambda (w) (tome-dictate--initial (string-join w " "))) :prose t)
                 ("leap" ,(lambda (w) (concat (tome-dictate--initial (string-join w " ")) " ")) :prose t)))
  (apply #'tome-define-formatter word function properties))

(defun tome-dictate-delete-selection ()
  "Delete the active region, which typed text replaces."
  (when (use-region-p)
    (delete-region (region-beginning) (region-end))
    (deactivate-mark)))

(defun tome-dictate--joins-p (char prose)
  "Whether CHAR needs a space between it and inserted text."
  (and char
       (or (memq (char-syntax char) '(?w ?_))
           (and prose (memq char '(?. ?, ?\; ?: ?! ??))))))

(defun tome-dictate-insert (formatter text)
  "Insert TEXT formatted by FORMATTER at point, replacing an active region.
Add a space where it would run into a neighboring word.  Return markers
around the inserted text."
  (tome-dictate-delete-selection)
  (let ((prose (tome-dictate--prose-p formatter)))
    (when (tome-dictate--joins-p (char-before) prose) (insert " "))
    (let ((beg (point-marker)))
      (insert (tome-dictate-format formatter text))
      (when prose (tome-dictate--fill))
      (prog1 (cons beg (point-marker))
        (when (tome-dictate--joins-p (char-after) nil)
          (save-excursion (insert " ")))))))

;;;; Saved data

(defun tome-read-saved (file)
  "The Lisp value saved in FILE, or nil when it is missing or empty."
  (when (file-readable-p file)
    (with-temp-buffer
      (insert-file-contents file)
      (unless (zerop (buffer-size)) (read (current-buffer))))))

(defun tome-write-saved (file value)
  "Save VALUE in FILE, readable by `tome-read-saved'."
  (with-temp-file file
    (let ((print-length nil) (print-level nil))
      (prin1 value (current-buffer)))))

;;;; Prose

(defcustom tome-replacements-file (locate-user-emacs-file "tome-replacements.eld")
  "File holding the words dictation replaces, as (SPOKEN . WRITTEN)."
  :type 'file
  :group 'tome)

(defvar tome-dictate--replacements 'unread
  "Replacements read from `tome-replacements-file'.")

(defun tome-dictate-replacements ()
  (when (eq tome-dictate--replacements 'unread)
    (setq tome-dictate--replacements (tome-read-saved tome-replacements-file)))
  tome-dictate--replacements)

(defun tome-dictate-add-replacement (spoken written)
  "Type WRITTEN wherever dictation hears SPOKEN, from now on."
  (let ((all (tome-dictate-replacements)))
    (setf (alist-get (incant-grammar-normalize spoken) all nil nil #'equal) written)
    (setq tome-dictate--replacements all)
    (tome-write-saved tome-replacements-file all)))

(defun tome-dictate--replace (text)
  "TEXT, spoken words, with the replacements applied, longest first."
  (dolist (r (sort (copy-sequence (tome-dictate-replacements))
                   (lambda (a b) (> (length (car a)) (length (car b)))))
             text)
    (setq text (replace-regexp-in-string (concat "\\b" (regexp-quote (car r)) "\\b")
                                         (cdr r) text t t))))

(defconst tome-dictate--no-space-before "\n .,!?;:-/%)]}"
  "Characters that join the text before them, as in Talon.")

(defconst tome-dictate--no-space-after "\n -/#@([{"
  "Characters that join the text after them.")

(defvar tome-dictate-next nil
  "How the next phrase starts: \"cap\", \"no cap\" or \"no space\", as said
alone before it.")

(defun tome-dictate--forget-next ()
  (setq tome-dictate-next nil))

(add-hook 'incant-speech-mode-change-hook #'tome-dictate--forget-next)

(defcustom tome-punctuation
  '(("comma" . ",") ("period" . ".") ("full stop" . ".") ("question mark" . "?")
    ("exclamation mark" . "!") ("exclamation point" . "!") ("colon" . ":") ("semicolon" . ";")
    ("new line" . "\n") ("new paragraph" . "\n\n"))
  "Words dictation types as punctuation."
  :type '(alist :key-type string :value-type string)
  :group 'tome)

(defun tome-dictate--tokens (text)
  "TEXT's words as pieces to type: words, punctuation, and the symbols
`cap', `no-cap' and `no-space' for the piece after them."
  (let ((words (split-string text))
        (punctuation tome-punctuation)
        out)
    (while words
      (let* ((two (when (cdr words) (concat (car words) " " (cadr words))))
             (hit2 (and two (or (cdr (assoc two punctuation))
                                (cdr (assoc two '(("no cap" . no-cap) ("no space" . no-space)))))))
             (hit1 (or (cdr (assoc (car words) punctuation))
                       (and (equal (car words) "capital") 'cap))))
        (cond (hit2 (push hit2 out) (setq words (cddr words)))
              (hit1 (push hit1 out) (setq words (cdr words)))
              (t (push (car words) out) (setq words (cdr words))))))
    (nreverse out)))

(defun tome-dictate--sentence-start-p (before)
  "Whether text after BEFORE starts a sentence."
  (let ((trimmed (string-trim-right before)))
    (or (string-empty-p trimmed)
        (memq (aref trimmed (1- (length trimmed))) '(?. ?! ??))
        (string-search "\n\n" (substring before (length trimmed))))))

(defun tome-dictate--capitalize (word)
  (if (string-empty-p word) word (concat (upcase (substring word 0 1)) (substring word 1))))

(defun tome-dictate-prose-string (text before &optional raw)
  "TEXT, spoken prose, as it is typed after BEFORE, the text before point.
With RAW, TEXT is typed as it is, spaced but not changed."
  (let ((pieces (if raw (list text) (tome-dictate--tokens (tome-dictate--replace text))))
        (flags (pcase tome-dictate-next ("cap" '(cap)) ("no cap" '(no-cap)) ("no space" '(no-space))))
        (out ""))
    (dolist (p pieces)
      (if (symbolp p)
          (push p flags)
        (let* ((sofar (concat before out))
               (prev (unless (string-empty-p sofar) (aref sofar (1- (length sofar)))))
               (word (cond (raw p)
                           ((member p '("i" "i'm" "i'll" "i've" "i'd")) (tome-dictate--capitalize p))
                           (t p))))
          (unless raw
            (cond ((memq 'cap flags) (setq word (tome-dictate--capitalize word)))
                  ((memq 'no-cap flags))
                  ((tome-dictate--sentence-start-p sofar) (setq word (tome-dictate--capitalize word)))))
          (when (and prev (not (memq 'no-space flags))
                     (not (string-search (string prev) tome-dictate--no-space-after))
                     (not (string-search (substring word 0 1) tome-dictate--no-space-before)))
            (setq out (concat out " ")))
          (setq out (concat out word) flags nil))))
    out))

(defun tome-dictate-prose (text &optional raw)
  "Insert TEXT, spoken prose, at point, replacing an active region, the
way `tome-dictate-prose-string' types it.  Return markers around it,
without the space before it."
  (tome-dictate-delete-selection)
  (let* ((typed (tome-dictate-prose-string
                 text (buffer-substring-no-properties (max (point-min) (- (point) 200)) (point)) raw))
         (start (+ (point) (if (string-prefix-p " " typed) 1 0))))
    (setq tome-dictate-next nil)
    (insert typed)
    (prog1 (cons (copy-marker start) (point-marker))
      (tome-dictate--fill))))

(defun tome-dictate--fill ()
  "Break the line as typing a space at point would."
  (when auto-fill-function (funcall auto-fill-function)))

(defun tome-dictate-unformat (text)
  "TEXT split back into lower-case words: \"getUserName\" and
\"get_user-name\" are \"get user name\"."
  (let ((case-fold-search nil))
    (downcase (string-join (split-string (replace-regexp-in-string "\\([[:lower:][:digit:]]\\)\\([[:upper:]]\\)" "\\1 \\2" text)
                                         "[^[:alnum:]']+" t)
                           " "))))

(provide 'tome-dictate)
;;; tome-dictate.el ends here
