;;; tome-snippets.el --- Snippets by voice -*- lexical-binding: t -*-

;; SPDX-License-Identifier: AGPL-3.0-or-later

;;; Commentary:

;; The snippets the "snip" actions name: the snippet slot holds the
;; snippets of the buffer, and `tome-snippet-functions' lists, inserts
;; and makes them, with yasnippet by default.  The languages' snippets
;; (`tome-define-language') fill in where it has none of that name.

;;; Code:

(require 'tome-act)
(require 'tome-code)

(defvar yas-minor-mode)
(defvar yas-selected-text)
(defvar yas-wrap-around-region)
(defvar yas-key-syntaxes)
(defvar yas-fallback-behavior)
(declare-function yas-active-keys "yasnippet")
(declare-function yas-expand "yasnippet")
(declare-function yas-new-snippet "yasnippet")
(declare-function yas-expand-snippet "yasnippet")
(defvar yas-indent-line)

(defun tome-snippets--yas-names ()
  "The keys of the yasnippet snippets of this buffer that are words."
  (when (bound-and-true-p yas-minor-mode)
    (seq-filter (lambda (k) (string-match-p "\\`[a-z]+\\'" k)) (yas-active-keys))))

(defun tome-snippets--yas-insert (name text)
  "Expand the yasnippet snippet NAME at point, around TEXT when non-nil,
whatever precedes point."
  (let* ((start (point))
         (yas-key-syntaxes (list (lambda (_) (goto-char start))))
         (yas-fallback-behavior 'return-nil)
         (mark-active nil)
         (yas-selected-text text)
         (yas-wrap-around-region (and text t)))
    (insert name)
    (unless (yas-expand)
      (delete-region start (point))
      (user-error "no snippet %s here" name))))

(defun tome-snippets--yas-make (text)
  "Start a new yasnippet snippet holding TEXT."
  (yas-new-snippet)
  (goto-char (point-max))
  (insert text))

(defcustom tome-snippet-functions
  '(:names tome-snippets--yas-names :insert tome-snippets--yas-insert :make tome-snippets--yas-make)
  "How Tome lists, inserts and makes snippets: :names returns the
snippet names of the current buffer, which are its words, :insert takes
a name and the text to wrap (or nil) and inserts the snippet at point,
and :make takes text and starts a new snippet holding it."
  :type '(plist :value-type function)
  :group 'tome)

(defun tome-snippets--call (key &rest args)
  (apply (plist-get tome-snippet-functions key) args))

(defun tome-snippets-own-p (name)
  "Whether NAME is a snippet of `tome-snippet-functions', not the language's."
  (member name (tome-snippets--call :names)))

(defun tome-snippets-insert (name text)
  "Insert the snippet NAME at point, around TEXT when non-nil: the one
`tome-snippet-functions' has, else the language's."
  (let ((template (tome-code-snippet name)))
    (cond ((tome-snippets-own-p name) (tome-snippets--call :insert name text))
          ((not template) (user-error "no snippet %s here" name))
          ((bound-and-true-p yas-minor-mode)
           (let ((yas-indent-line 'fixed)
                 (mark-active nil)
                 (yas-selected-text text)
                 (yas-wrap-around-region (and text t)))
             (yas-expand-snippet template)))
          (t (tome-code-expand template text)))))

(incant-define-slot "snippet"
  :words (lambda () (seq-union (tome-snippets--call :names) (tome-code-words :snippets))))

(provide 'tome-snippets)
;;; tome-snippets.el ends here
