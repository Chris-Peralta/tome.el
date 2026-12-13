;;; tome-commands.el --- Run Emacs commands by voice -*- lexical-binding: t -*-

;; SPDX-License-Identifier: AGPL-3.0-or-later

;;; Commentary:

;; "run save buffer" opens M-x with `save-buffer' filled in; "go ahead" presses
;; RET in the minibuffer and "cancel" presses C-g.  The spoken names come
;; from every interactive command Emacs knows, so newly loaded packages
;; add theirs.  Nothing runs without confirmation, since a misheard name
;; could be any command.

;;; Code:

(require 'incant-compat)
(require 'incant-grammar)
(require 'tome-words)
(require 'incant-loop)
(require 'incant-actions)

(defcustom tome-command-spellings '(("goto" . "go to"))
  "Alist of (PART . SPOKEN) for parts of command names said differently.
The default (\"goto\" . \"go to\") makes `goto-line' \"go to line\"."
  :type '(alist :key-type string :value-type string)
  :group 'incant
  :set (lambda (sym val)
         (set-default sym val)
         (when (fboundp 'tome-commands-refresh) (tome-commands-refresh))))

(defvar tome-commands--table nil
  "Hash table from spoken name to command symbol, or nil until built.")

(defun tome-commands--spoken (name)
  "What to say for the command NAME, or nil when it is not plain words.
Names with digits, punctuation or a \"--\" (internal) part are skipped."
  (let ((name (downcase name)))
    (when (string-match-p "\\`[a-z]+\\(-[a-z]+\\)*\\'" name)
      (incant-grammar-normalize
       (mapconcat (lambda (part) (alist-get part tome-command-spellings part nil #'equal))
                  (split-string name "-") " ")))))

(defvar tome-commands--words nil
  "The spoken command names, sorted, for the emacs slot.")

(defun tome-commands-refresh ()
  "Rebuild the spoken command names from the commands Emacs knows now."
  (tome-commands--build)
  (run-hooks 'incant-grammar-change-hook))

(defun tome-commands--build ()
  (let ((table (make-hash-table :test #'equal)))
    (mapatoms
     (lambda (sym)
       (when-let* (((commandp sym))
                   ((not (get sym 'byte-obsolete-info)))
                   (spoken (tome-commands--spoken (symbol-name sym))))
         (let ((prev (gethash spoken table)))
           (when (or (not prev) (string< (symbol-name sym) (symbol-name prev)))
             (puthash spoken sym table))))))
    (setq tome-commands--table table
          tome-commands--words (sort (hash-table-keys table) #'string<))))

(defun tome-commands-ensure ()
  (unless tome-commands--table (tome-commands--build)))

(defun tome-commands-lookup (spoken)
  (tome-commands-ensure)
  (gethash spoken tome-commands--table))

(defvar tome-commands--refresh-timer nil)

(defun tome-commands--after-load (_file)
  "Pick up commands from a newly loaded file once Emacs is idle."
  (when tome-commands--table
    (unless (timerp tome-commands--refresh-timer)
      (setq tome-commands--refresh-timer
            (run-with-idle-timer 1 nil (lambda ()
                                         (setq tome-commands--refresh-timer nil)
                                         (tome-commands-refresh)))))))

;;;; Keys

(defconst tome-commands--keys
  '(("enter" . ?\r) ("escape" . escape) ("tab" . ?\t) ("space" . ?\s) ("wipe" . ?\d) ("delete" . ?\d)
    ("forward delete" . delete) ("home" . home) ("end" . end) ("page up" . prior) ("page down" . next)
    ("insert" . insert) ("up" . up) ("down" . down) ("left" . left) ("right" . right))
  "Events of the key words that are not graphemes.")

(defconst tome-commands--modifiers
  '(("control" . control) ("shift" . shift) ("meta" . meta) ("super" . super)))

(defun tome-commands-key (words)
  "The event for a key press: WORDS are its modifier words, then its key
word.  Shift on a letter types the capital."
  (let* ((key (car (last words)))
         (base (or (tome-words-letter-char key)
                   (cdr (assoc key tome-commands--keys))
                   (and (string-prefix-p "f " key)
                        (intern (format "f%d" (alist-get (intern (substring key 2))
                                                         (incant-grammar--get 'numbers)))))))
         (mods (mapcar (lambda (w) (cdr (assoc w tome-commands--modifiers))) (butlast words))))
    (when (and (memq 'shift mods) (characterp base) (/= base (upcase base)))
      (setq base (upcase base) mods (delq 'shift mods)))
    (event-convert-list (append mods (list base)))))

(setq incant-command-spoken-function #'tome-commands--spoken)

(provide 'tome-commands)
;;; tome-commands.el ends here
