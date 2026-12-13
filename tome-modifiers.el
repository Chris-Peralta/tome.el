;;; tome-modifiers.el --- Target modifier chains -*- lexical-binding: t -*-

;; SPDX-License-Identifier: AGPL-3.0-or-later

;;; Commentary:

;; A target's modifiers apply from the one nearest the mark outwards:
;; "inside round air" is the inside of the round around air.  Each step
;; maps every target to one or more targets.

;;; Code:

(require 'cl-lib)
(require 'seq)
(require 'cursorfree-core)
(require 'tome-scopes)
(require 'tome-words)

(defun tome-modifiers-apply (modifiers targets)
  "TARGETS changed by MODIFIERS, plists from `incant-parse-command'.
\"head\" and \"tail\" followed by more modifiers extend each target
through the start or end of what those modifiers make of it, as in
Cursorless: \"head funk air\" runs from the function's start to air."
  (pcase-let ((`(,first . ,rest) modifiers))
    (cond
     ((null modifiers) targets)
     ((and rest (member (plist-get first :type) '("head" "tail")))
      (mapcar (lambda (target)
                (let* ((extent (tome-scopes-region (car (tome-modifiers-apply rest (list target)))))
                       (r (tome-scopes-region target)))
                  (with-current-buffer (cursorfree-buffer target)
                    (tome-scopes-target (if (equal (plist-get first :type) "head")
                                               (cons (min (car extent) (car r)) (cdr r))
                                             (cons (car r) (max (cdr extent) (cdr r))))
                                           :explicit t))))
              targets))
     ((member (plist-get first :type) '("content" "empty"))
      (let ((empty (equal (plist-get first :type) "empty")))
        (or (seq-filter (lambda (target) (eq empty (tome-modifiers--blank-p target)))
                        (tome-modifiers-apply rest targets))
            (user-error (if empty "Nothing empty there" "Nothing but blanks there")))))
     (t (mapcan (lambda (target) (tome-modifiers--one first target))
                (tome-modifiers-apply rest targets))))))

(defun tome--range (kind start end)
  "Targets from START to END: one through both for \"past\", up to END
for \"until\", and between them for \"between\"; for \"slice\", one on
each line from START's to END's, in START's columns, with \"slice
until\" and \"slice between\" leaving out END's line or both ends'."
  (unless (eq (cursorfree-buffer start) (cursorfree-buffer end))
    (user-error "a range stays in one buffer"))
  (with-current-buffer (cursorfree-buffer start)
    (let ((a (tome-scopes-region start)) (b (tome-scopes-region end)))
      (when (> (car a) (car b)) (cl-rotatef a b))
      (pcase (split-string kind)
        (`("slice" . ,connective)
         (tome--slice (tome-scopes-region start) (tome-scopes-region end) (car connective)))
        ('("past") (let ((target (cursorfree-past start end)))
                     (setf (cursorfree-region-properties target) (list :explicit t))
                     (list target)))
        ('("until") (list (tome-scopes-target (cons (car a) (car b)) :explicit t)))
        ('("between") (list (tome-scopes-target (cons (cdr a) (max (cdr a) (car b))) :explicit t)))))))

(defun tome--slice (from to &optional connective)
  "Targets in FROM's columns on each line from FROM's to TO's, skipping
lines with nothing there, and TO's line for CONNECTIVE \"until\" and
both ends' for \"between\"."
  (save-excursion
    (let* ((cols (progn (goto-char (car from)) (cons (current-column) (progn (goto-char (cdr from)) (current-column)))))
           (first (line-number-at-pos (car from)))
           (last (line-number-at-pos (car to)))
           (step (if (<= first last) 1 -1))
           (lines (number-sequence (if (equal connective "between") (+ first step) first)
                                   (if (member connective '("until" "between")) (- last step) last)
                                   step))
           out)
      (dolist (line (sort lines #'<))
        (goto-char (point-min))
        (forward-line (1- line))
        (let* ((beg (progn (move-to-column (car cols)) (point)))
               (end (progn (move-to-column (cdr cols)) (point))))
          (when (< beg end) (push (tome-scopes-target (cons beg end) :explicit t) out))))
      (nreverse out))))

(defun tome-modifiers--one (modifier target)
  (let ((targets (tome-modifiers--one-1 modifier target)))
    (if (equal (plist-get modifier :scope) "tags")
        (mapcan #'tome-modifiers--both-tags targets)
      targets)))

(defun tome-modifiers--both-tags (element)
  "The start and end tag of ELEMENT, each removed without joining."
  (with-current-buffer (cursorfree-buffer element)
    (mapcar (lambda (r) (tome-scopes-target r :explicit t :just t))
            (tome-markup-tags (tome-scopes-region element)))))

(defun tome-modifiers--one-1 (modifier target)
  (let ((scope (plist-get modifier :scope))
        (tome-scopes-glyph (when-let* ((c (plist-get modifier :char))) (tome-words-letter-char c))))
    (with-current-buffer (cursorfree-buffer target)
      (pcase (plist-get modifier :type)
        ("containing" (list (tome-scopes-apply scope target)))
        ("every" (tome-scopes-every scope target))
        ("grand" (list (tome-scopes-grand scope target)))
        ("ordinal" (tome-scopes-ordinal scope target (plist-get modifier :index)
                                           (plist-get modifier :count) (plist-get modifier :every)))
        ("relative" (tome-scopes-relative scope target (plist-get modifier :offset)
                                             (plist-get modifier :count) (plist-get modifier :every)))
        ("range" (tome--range (plist-get modifier :range)
                                 (car (tome-scopes-ordinal scope target (plist-get modifier :index)))
                                 (car (tome-scopes-ordinal scope target (plist-get modifier :to)))))
        ("count" (tome-scopes-count scope target (plist-get modifier :count) (plist-get modifier :every)))
        ("head" (list (tome-modifiers--explicit (cursorfree-line-left target))))
        ("tail" (list (tome-modifiers--explicit (cursorfree-line-right target))))
        ("inside" (list (tome-scopes-target (tome-scopes-interior (tome-modifiers--pair target modifier))
                                               :explicit t)))
        ("outside" (list (tome-scopes-target (tome-modifiers--pair target modifier) :explicit t)))
        ("bounds" (let* ((pair (tome-modifiers--pair target))
                         (inside (tome-scopes-interior pair)))
                    (list (tome-scopes-target (cons (car pair) (car inside)) :explicit t :just t)
                          (tome-scopes-target (cons (cdr inside) (cdr pair)) :explicit t :just t))))
        ("leading" (list (tome-modifiers--delimiter target t)))
        ("trailing" (list (tome-modifiers--delimiter target nil)))
        ("trim" (list (tome-scopes-target (tome-scopes--trim (tome-scopes-region target)) :explicit t)))
        ("just" (list (tome-scopes-target (tome-scopes-region target) :explicit t :just t)))
        ("visible" (let ((window (or (get-buffer-window (current-buffer)) (selected-window))))
                     (list (tome-scopes-target (cons (window-start window) (window-end window t))
                                                  :explicit t))))
        ((or "start of" "end of")
         (let* ((r (tome-scopes-region target))
                (at (if (equal (plist-get modifier :type) "start of") (car r) (cdr r))))
           (list (tome-scopes-target (cons at at) :explicit t :position t))))
        (type (error "Unknown modifier %S" type))))))

(defun tome-modifiers--blank-p (target)
  (with-current-buffer (cursorfree-buffer target)
    (let ((r (tome-scopes-region target)))
      (and (string-blank-p (buffer-substring-no-properties (car r) (cdr r))) t))))

(defun tome-modifiers--explicit (target)
  (setf (cursorfree-region-properties target) (list :explicit t))
  target)

(defun tome-modifiers--pair (target &optional modifier)
  "The delimited region TARGET is, or the smallest pair around it, of the
character MODIFIER names when it names one."
  (let ((r (tome-scopes-region target))
        (scope (tome-scopes-prop target :scope)))
    (cond
     ((plist-get modifier :char)
      (or (and tome-scopes-glyph (tome-scopes-char-pair tome-scopes-glyph (car r) (cdr r)))
          (user-error "No %s pair around the target" (plist-get modifier :char))))
     ((tome-scopes-delimited-p scope) r)
     ((tome-scopes-containing "pair" (car r) (cdr r)))
     (t (user-error "No paired delimiters around the target")))))

(defun tome-modifiers--delimiter (target leading)
  "The whitespace, and for a list element the comma, before TARGET when
LEADING, else after it."
  (let* ((r (tome-scopes-region target))
         (listy (member (tome-scopes-prop target :scope) '("arg" "item")))
         (region (save-excursion
                   (if leading
                       (progn (goto-char (car r))
                              (skip-chars-backward " \t")
                              (when (and listy (eq (char-before) ?,)) (backward-char))
                              (cons (point) (car r)))
                     (goto-char (cdr r))
                     (when (and listy (looking-at "[ \t]*,")) (goto-char (match-end 0)))
                     (skip-chars-forward " \t")
                     (cons (cdr r) (point))))))
    (when (= (car region) (cdr region))
      (user-error "Nothing %s the target" (if leading "before" "after")))
    (tome-scopes-target region :explicit t :just t)))

(provide 'tome-modifiers)
;;; tome-modifiers.el ends here
