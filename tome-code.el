;;; tome-code.el --- Code in the language at point -*- lexical-binding: t -*-

;; SPDX-License-Identifier: AGPL-3.0-or-later

;;; Commentary:

;; "math plus", "is equal", "put return", "type integer", "returns
;; string", "funky get user", "funk print", "dot append", "import
;; jason", "self dot" and the shipped snippets type code in the
;; language at point: the buffer's, a code block's or the forced one.
;; Each language is a table of `tome-define-language', shipped in
;; tome-code-languages.el.  The words of every language are heard
;; everywhere, so a change of language changes no vocabulary, and a word
;; the language lacks refuses.

;;; Code:

(require 'cl-lib)
(require 'seq)
(require 'subr-x)
(require 'tome-dictate)
(require 'tome-languages)

(defvar tome-code-languages nil
  "Alist of (LANGUAGE . PROPERTIES), from `tome-define-language'.")

(defconst tome-code--word-properties
  '((:operators . "operator") (:comparisons . "comparison") (:keywords . "keyword") (:types . "type")
    (:snippets . "snippet") (:phrases . "phrase") (:functions . "function") (:methods . "method")
    (:libraries . "library") (:annotations . "annotation") (:exceptions . "exception"))
  "The properties that are alists from words, with what one word is called.")

(defvar tome-code--words nil
  "(LANGUAGES . ALIST) caching `tome-code-words' for LANGUAGES.")

(defun tome-define-language (language &rest properties)
  "Say how voice commands write code in LANGUAGE, a name as Org source
blocks use (\"python\").  PROPERTIES:
  :operators    alist from the words after \"math\" to what they type
  :comparisons  the same for \"is\"
  :keywords     the same for \"put\"
  :types        the same for \"type\" and \"returns\"
  :returns      a format typing a type after a function's parameters
  :function     (BEFORE . AFTER) for \"funky\", formats of the name
  :naming       the formatter word that writes function names
  :snippets     alist from snippet names to yasnippet templates
  :phrases      alist from words said alone to what they type
  :annotations  the same for \"anno\"
  :functions    alist from the words after \"funk\" to function names
  :call         (BEFORE . AFTER), formats calling a function name;
                (\"%s(\" . \")\") when not given
  :methods      alist from the words after \"dot\" to method names
  :method       the same as :call for a method; (\".%s(\" . \")\")
  :libraries    alist from the words after \"import\" to library names
  :import       a format typing an import of a library name
  :exceptions   alist from the words after \"raise\" and \"except\" to
                exception names
  :raise        a format raising an exception name, or (BEFORE . AFTER)
  :except       the same, catching one
  :hint         the same, typing a type after a name, for \"is type\"
  :cast         the same, converting to a type, for \"cast to\"
  :extends      a language whose properties this one has too, unless
                it gives its own
What a word types is a string, or (BEFORE . AFTER) with point left
between, and so is what a format makes.  Defining a language again
adds to it: its words join those it has, replacing any of the same name,
and other properties replace theirs.  The words reach their slots, so a
new word is heard at once."
  (setq tome-code--words nil)
  (setf (alist-get language tome-code-languages nil nil #'equal)
        (tome-code--merge (cdr (assoc language tome-code-languages)) properties)))

(defun tome-code--merge (props additions)
  "PROPS with the properties ADDITIONS gives: word alists joined, an
added word replacing one of the same name, and other properties
replaced."
  (let ((props (copy-sequence props)))
    (while additions
      (let ((key (pop additions)) (value (pop additions)))
        (setq props (plist-put props key
                               (if (assq key tome-code--word-properties)
                                   (append value (seq-remove (lambda (e) (assoc (car e) value))
                                                             (plist-get props key)))
                                 value)))))
    props))

(defun tome-code--properties (language)
  "The properties of LANGUAGE, with those of the languages it extends."
  (when-let* ((props (cdr (assoc language tome-code-languages))))
    (if-let* ((parent (plist-get props :extends)))
        (tome-code--merge (tome-code--properties parent) props)
      props)))

(defun tome-code-words (property)
  "The words of PROPERTY in every language, sorted."
  (unless (and tome-code--words (eq (car tome-code--words) tome-code-languages))
    (setq tome-code--words (list tome-code-languages)))
  (or (alist-get property (cdr tome-code--words))
      (setf (alist-get property (cdr tome-code--words))
            (sort (delete-dups (mapcan (lambda (l) (mapcar #'car (plist-get (cdr l) property)))
                                       tome-code-languages))
                  #'string<))))

(defun tome-code-language ()
  "The name and properties of the language at point, or refuse."
  (let ((name (tome-languages-name (point))))
    (if (assoc name tome-code-languages)
        (cons name (tome-code--properties name))
      (user-error "Tome writes no code in %s" (or name major-mode)))))

(defun tome-code-value (property word &optional language)
  "What WORD of PROPERTY types in LANGUAGE, (NAME . PROPERTIES), or the
language at point, or refuse."
  (pcase-let ((`(,name . ,props) (or language (tome-code-language))))
    (or (cdr (assoc word (plist-get props property)))
        (user-error "%s has no %s \"%s\"" name
                    (alist-get property tome-code--word-properties) word))))

(defun tome-code-insert (typed)
  "Insert TYPED, a string or (BEFORE . AFTER) with point left between,
replacing an active region.  Spaces are dropped where the text before
or after point already has one, and one is added between it and a word
on either side, and its lines after the first get the indentation of
point's.  Return markers around it."
  (tome-dictate-delete-selection)
  (pcase-let ((`(,before . ,after) (if (consp typed) typed (cons typed ""))))
    (let ((prev (char-before)))
      (cond ((or (bolp) (memq (char-syntax prev) '(?\s ?\()))
             (setq before (string-trim-left before " +")))
            ((and (memq (char-syntax prev) '(?w ?_)) (string-match-p "\\`[[:alnum:]_(]" before))
             (setq before (concat " " before)))))
    (when (and (string-empty-p after) (memq (char-after) '(?\s ?\t)))
      (setq before (string-trim-right before " +")))
    (when (and (char-after) (memq (char-syntax (char-after)) '(?w ?_))
               (string-match-p "[[:alnum:]_)]\\'" (if (string-empty-p after) before after)))
      (if (string-empty-p after) (setq before (concat before " ")) (setq after (concat after " "))))
    (let ((beg (point-marker))
          (indent (concat "\n" (buffer-substring-no-properties (line-beginning-position)
                                                 (save-excursion (back-to-indentation) (point))))))
      (insert (string-replace "\n" indent before))
      (cons beg (save-excursion (insert (string-replace "\n" indent after)) (point-marker))))))

(defun tome-code-function (text)
  "The (BEFORE . AFTER) starting a function named TEXT, spoken words."
  (pcase-let* ((`(,language . ,props) (tome-code-language))
               (`(,before . ,after) (or (plist-get props :function)
                                        (user-error "%s has no functions" language)))
               (name (tome-dictate-format (or (plist-get props :naming) "snake") text)))
    (cons (format before name) (format after name))))

(defconst tome-code--formats
  '((:returns "return types") (:call "function calls" "%s(" . ")") (:method "methods" ".%s(" . ")")
    (:import "imports") (:raise "raise") (:except "except") (:hint "type hints") (:cast "casts"))
  "The format properties: what a language without one lacks, and the
format it has then, if any.")

(defun tome-code-formatted (property words word)
  "What the format PROPERTY of the language at point types for WORD of
its alist WORDS, or refuse."
  (pcase-let* ((language (tome-code-language))
               (`(,name . ,props) language)
               (`(,lacks . ,default) (alist-get property tome-code--formats))
               (value (tome-code-value words word language)))
    (pcase (or (plist-get props property) default (user-error "%s has no %s" name lacks))
      (`(,before . ,after) (cons (format before value) (format after value)))
      (format (format format value)))))

;;;; Snippets

(defun tome-code-snippet (name)
  "The template of snippet NAME in the language at point, or nil."
  (cdr (assoc name (plist-get (tome-code--properties (tome-languages-name (point))) :snippets))))

(defun tome-code--blank (columns tabs)
  "Whitespace COLUMNS wide, in TABS when non-nil."
  (if tabs
      (concat (make-string (/ columns tab-width) ?\t) (make-string (% columns tab-width) ?\s))
    (make-string columns ?\s)))

(defun tome-code--indented (text shift tabs)
  "TEXT with the lines after the first indented SHIFT columns more, or
less down to none, in TABS when non-nil."
  (let ((lines (split-string text "\n")))
    (mapconcat #'identity
               (cons (car lines)
                     (mapcar (lambda (line)
                               (let ((width (string-width (progn (string-match "\\`[ \t]*" line)
                                                                 (match-string 0 line)))))
                                 (if (string-blank-p line)
                                     ""
                                   (concat (tome-code--blank (max 0 (+ width shift)) tabs)
                                           (substring line (match-end 0))))))
                             (cdr lines)))
               "\n")))

(defun tome-code-expand (template text)
  "Insert TEMPLATE, a yasnippet template, with TEXT at $0, or at the end
without one, and point at its first field.  Defaults and other fields
are left out.  The lines after the first are indented to point's column,
and TEXT's lines keep their place relative to its first, which was at
point.  Lines indent with tabs when TEMPLATE's do."
  (let* ((column (current-column))
         (tabs (string-search "\n\t" template))
         (indent (concat "\n" (tome-code--blank column tabs)))
         (from 0) fields text-end)
    (cl-flet ((put-text ()
                (push (cons most-positive-fixnum (point-marker)) fields)
                (insert (tome-code--indented (or text "") (- (current-column) column) tabs))
                (setq text-end (point-marker))))
      (while (string-match "\\$\\(?:\\([0-9]+\\)\\|{\\([0-9]+\\):[^}]*}\\)" template from)
        (let ((field (string-to-number (or (match-string 1 template) (match-string 2 template))))
              (start (match-beginning 0))
              (end (match-end 0)))
          (insert (string-replace "\n" indent (substring template from start)))
          (if (zerop field) (put-text) (push (cons field (point-marker)) fields))
          (setq from end)))
      (insert (string-replace "\n" indent (substring template from)))
      (unless (assq most-positive-fixnum fields) (put-text)))
    (let ((first (car (sort fields (lambda (a b) (< (car a) (car b)))))))
      (goto-char (cdr first))
      (when (and text (= (car first) most-positive-fixnum)) (goto-char text-end)))))

;;;; Snippet tables

(defun tome-code--blocks (indent &rest heads)
  "Snippets from HEADS, (NAME . HEAD), each HEAD followed by a block in
braces whose body is indented by INDENT."
  (mapcar (pcase-lambda (`(,name . ,head)) (cons name (format "%s {\n%s$0\n}" head indent))) heads))

(provide 'tome-code)
;;; tome-code.el ends here
