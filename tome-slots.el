;;; tome-slots.el --- The words of the slots filled at runtime -*- lexical-binding: t -*-

;; SPDX-License-Identifier: AGPL-3.0-or-later

;;; Commentary:

;; The vocabulary's slots whose words Emacs gives at runtime, each one
;; `incant-define-slot': Emacs's command names, the words of Lisp
;; tables, custom scopes and marks, and the rows and families heard.
;; Also the vocabulary a buffer of code is heard with.

;;; Code:

(require 'incant-grammar)
(require 'tome-words)
(require 'tome-act)
(require 'tome-commands)
(require 'tome-code)
(require 'tome-code-languages)
(require 'tome-dictate)
(require 'tome-scopes)
(require 'tome-languages)
(require 'tome-targets)

(incant-define-slot "emacs" :words (lambda () (tome-commands-ensure) tome-commands--words))

(defun tome--plurals-of (slot)
  "The plural words of the scopes in the vocabulary's SLOT."
  (let ((scopes (incant-grammar--get 'slots (intern slot))))
    (mapcan (pcase-lambda (`(,plural . ,scope)) (and (member scope scopes) (list plural)))
            tome-words-plurals)))

(defun tome--key-words (arrows)
  "The words of the keys that are not graphemes: the ARROWS, or the others."
  (mapcan (pcase-lambda (`(,word . ,key))
            (and (eq arrows (and (memq key '(up down left right)) t)) (list word)))
          tome-commands--keys))

(defconst tome--table-slots
  `(("symbol" . ,(lambda () (mapcar #'car tome-symbols)))
    ("typed" . ,(lambda () (mapcar #'car tome-typed)))
    ("formatter" . tome-dictate-formatters)
    ("operator" . ,(lambda () (tome-code-words :operators)))
    ("comparison" . ,(lambda () (tome-code-words :comparisons)))
    ("keyword" . ,(lambda () (tome-code-words :keywords)))
    ("codetype" . ,(lambda () (tome-code-words :types)))
    ("phrase" . ,(lambda () (tome-code-words :phrases)))
    ("codefunction" . ,(lambda () (tome-code-words :functions)))
    ("codemethod" . ,(lambda () (tome-code-words :methods)))
    ("library" . ,(lambda () (tome-code-words :libraries)))
    ("annotation" . ,(lambda () (tome-code-words :annotations)))
    ("exception" . ,(lambda () (tome-code-words :exceptions)))
    ("language" . ,(lambda () (mapcar #'car tome-language-names)))
    ("plural" . ,(lambda () (tome--plurals-of "scope")))
    ("codeplural" . ,(lambda () (tome--plurals-of "codescope")))
    ("arrow" . ,(lambda () (tome--key-words t)))
    ("specialkey" . ,(lambda () (tome--key-words nil)))
    ("modkey" . ,(lambda () (mapcar #'car tome-commands--modifiers)))
    ("pair" . ,(lambda ()
                 (mapcar #'car (append tome-scopes--delimiters tome-scopes--escaped-delimiters)))))
  "The slots whose words are the keys of a Lisp table, and the function
giving them.")

(pcase-dolist (`(,slot . ,words) tome--table-slots)
  (incant-define-slot slot :words words))

(incant-define-slot "customscope" :words #'tome-scopes-custom-words)
(incant-define-slot "customplural" :words #'tome-scopes-custom-plurals)
(incant-define-slot "custommark" :words #'tome-custom-marks)

(incant-define-slot "customcommand" :rows 'commands)
(incant-define-slot "customcount" :rows 'counts)
(incant-define-slot "customaction" :rows 'actions)

(defun tome--code-vocabulary ()
  "`code' in programming modes, wherever a tree-sitter parser for code
runs, under a forced language and in Org and Markdown buffers with code
blocks."
  (and (or (derived-mode-p 'prog-mode) (tome-scopes--treesit-p) (tome-languages-code-p)) 'code))

(add-hook 'incant-vocabulary-functions #'tome--code-vocabulary)
(add-to-list 'incant-mixed-vocabularies '(code . mixed-code))

(provide 'tome-slots)
;;; tome-slots.el ends here
