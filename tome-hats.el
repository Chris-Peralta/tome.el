;;; tome-hats.el --- Hats via hatty.el -*- lexical-binding: t -*-

;; SPDX-License-Identifier: AGPL-3.0-or-later

;;; Commentary:

;; Hats are allocated and drawn by hatty.el.  This file chooses the
;; styles hatty draws, names them, as Cursorless's hat_color.csv and
;; hat_shape.csv do, resolves a hat from its spoken style and letter, and
;; adds a pinned hat map for tests, where window geometry is not
;; reliable.

;;; Code:

(require 'cl-lib)
(require 'hatty)
(require 'tome-compat-edit)
(require 'tome-words)
(require 'tome-registry)

(defgroup tome-hats nil "The hats Tome draws." :group 'tome)

(defface tome-hat-navy '((t :foreground "#3a3fa8")) "Navy hat color.")
(defface tome-hat-apricot '((t :foreground "#f2a66b")) "Apricot hat color.")
(defface tome-hat-user-color-three '((t :foreground "#6b8e23")) "Hat color \"user color three\".")
(defface tome-hat-user-color-four
  '((((background dark)) :foreground "#e0e0e0") (t :foreground "#8a6d3b"))
  "Hat color \"user color four\".")

(defvar tome-hats--saved nil
  "hatty's shapes and colors, as (SHAPES . COLORS), before Tome changed them.")

(defun tome-hats--set-style (symbol value)
  (set-default symbol value)
  (when (and tome-hats--saved (fboundp 'tome-hats-apply-styles))
    (tome-hats-apply-styles)))

(defcustom tome-hats t
  "Whether hats are drawn.  When nil, hatty does no work, the lines keep
their spacing, and commands name targets by scopes, positions and marks
only: \"take air\" is not a command."
  :type 'boolean
  :set #'tome-hats--set-style)

(defcustom tome-hat-shapes nil
  "Hat shapes drawn besides the plain one, as in Cursorless's hat shape
settings, which are off by default.  More shapes put hats on more tokens
but make commands longer: \"chuck blue fox air\"."
  :type '(set (const ex) (const fox) (const wing) (const hole) (const frame)
              (const curve) (const eye) (const play) (const cross) (const bolt))
  :set #'tome-hats--set-style)

(defcustom tome-hat-colors '(blue green red pink yellow)
  "Which of the five default hat colors are drawn, as Cursorless's hat
color settings.  Fewer colors make hats easier to tell apart but put
them on fewer tokens.  Uncolored hats are always drawn."
  :type '(set (const blue) (const green) (const red) (const pink) (const yellow))
  :set #'tome-hats--set-style)

(defcustom tome-hat-extra-colors nil
  "Hat colors drawn besides the default five, as Cursorless's user colors."
  :type '(set (const navy) (const apricot) (const user-color-three) (const user-color-four))
  :set #'tome-hats--set-style)

(defcustom tome-hat-color-names nil
  "Your names for hat colors, as Cursorless's hat_color.csv: an alist of
\(NAME . COLOR), COLOR a color of `hatty-colors' or of
`tome-hat-extra-colors'.  A NAME Tome has is given your COLOR, or
with COLOR nil is no longer said.  Tome's names are measured; yours are
not, so they may be heard less well.  Tome's names cover blue, green,
red, pink, yellow, navy, apricot, user-color-three and user-color-four."
  :type '(alist :key-type string :value-type (choice (const :tag "Not said" nil) symbol))
  :set #'tome-hats--set-style)

(defcustom tome-hat-shape-names nil
  "Your names for hat shapes, as Cursorless's hat_shape.csv: an alist of
\(NAME . SHAPE), SHAPE a shape of `hatty-shapes'.  A NAME Tome has is
given your SHAPE, or with SHAPE nil is no longer said.  Tome's names are
measured; yours are not.  Tome's names cover every shape hatty has."
  :type '(alist :key-type string :value-type (choice (const :tag "Not said" nil) symbol))
  :set #'tome-hats--set-style)

(defconst tome-hats--spoken-shapes '(("glim" . eye))
  "Tome's shape words that are not hatty's name for the shape.")

(defun tome-hats--names (slot own style-of)
  "Names of hat styles as an alist of (NAME . STYLE): the words of the
vocabulary's SLOT, each naming the style STYLE-OF gives for it, but those
OWN, the user's alist, renames or removes, then OWN's other names."
  (let ((own (mapcar (pcase-lambda (`(,name . ,style)) (cons (tome-normalize name) style)) own)))
    (append (seq-keep (lambda (word) (unless (assoc word own) (cons word (funcall style-of word))))
                      (tome-vocabulary-get 'slots slot))
            (seq-filter #'cdr own))))

(defun tome-hats-color-names ()
  "The hat colors' names as an alist of (NAME . COLOR): Tome's, with
`tome-hat-color-names'."
  (tome-hats--names 'color tome-hat-color-names (lambda (word) (intern (string-replace " " "-" word)))))

(defun tome-hats-shape-names ()
  "The hat shapes' names as an alist of (NAME . SHAPE): Tome's, with
`tome-hat-shape-names'."
  (tome-hats--names 'shape tome-hat-shape-names
                       (lambda (word) (or (cdr (assoc word tome-hats--spoken-shapes)) (intern word)))))

(defun tome-hats--color (word)
  "hatty's color symbol for the spoken color WORD, or nil."
  (if (equal word "default") 'default (cdr (assoc word (tome-hats-color-names)))))

(defun tome-hats--shape (word)
  "hatty's shape symbol for the spoken shape WORD, or nil."
  (cdr (assoc word (tome-hats-shape-names))))

(defun tome-hats-style-name (color &optional shape)
  "The spoken name of the hat style of hatty's COLOR and SHAPE, symbols:
each's first name, then the shape's unless it is plain."
  (cl-flet ((name (style names) (or (car (rassq style names)) (string-replace "-" " " (symbol-name style)))))
    (string-join (delq nil (list (if (eq color 'default) "default" (name color (tome-hats-color-names)))
                                 (unless (memq shape '(nil default)) (name shape (tome-hats-shape-names)))))
                 " ")))

(defun tome-hats-spoken-style (color &optional shape)
  "The name of the hat style said as COLOR and SHAPE, spoken words, as
`tome-hats-style-name' gives it, or nil when either names none."
  (when-let* ((c (tome-hats--color color))
              (s (if shape (tome-hats--shape shape) 'default)))
    (tome-hats-style-name c s)))

(defun tome-hats-apply-styles ()
  "Draw the plain shape and `tome-hat-shapes' in `tome-hat-colors'
and `tome-hat-extra-colors', those of them that have a name, and let
the grammar name only those, or none when `tome-hats' is nil."
  (unless tome-hats--saved
    (setq tome-hats--saved (cons hatty-shapes hatty-colors)))
  (pcase-let ((`(,shapes . ,colors) tome-hats--saved)
              (named (lambda (styles names)
                       (seq-filter (lambda (s) (or (eq (car s) 'default) (rassq (car s) names))) styles))))
    (setq hatty-shapes (funcall named (seq-filter (lambda (s) (memq (car s) (cons 'default tome-hat-shapes))) shapes)
                                (tome-hats-shape-names))
          hatty-colors (funcall named
                                (append (seq-remove (lambda (c) (and (memq (car c) '(blue green red pink yellow))
                                                                     (not (memq (car c) tome-hat-colors))))
                                                    colors)
                                        (mapcar (lambda (c) (cons c (intern (format "tome-hat-%s" c))))
                                                tome-hat-extra-colors))
                                (tome-hats-color-names))))
  (tome-words-changed)
  (global-hatty-mode -1)
  (when tome-hats
    (global-hatty-mode 1)))

(defun tome-hats-restore-styles ()
  "Give hatty back the shapes and colors it had before Tome."
  (when tome-hats--saved
    (setq hatty-shapes (car tome-hats--saved)
          hatty-colors (cdr tome-hats--saved)
          tome-hats--saved nil)
    (tome-words-changed)))

(defun tome-hats-enable ()
  "Apply Tome's hat styles and draw hats in every window, unless
`tome-hats' is nil."
  (tome-hats-apply-styles)
  ;; Before a voice front end stops.
  (add-hook 'kill-emacs-hook #'tome-hats-clear-screen -50))

(defun tome-hats-disable ()
  "Stop drawing hats and give hatty back its own styles."
  (global-hatty-mode -1)
  (remove-hook 'kill-emacs-hook #'tome-hats-clear-screen)
  (tome-hats-restore-styles))

(defun tome-hats-clear-screen ()
  "Take the hats off the screen before Emacs exits.
Quitting with a screen full of hat images, as in the tutorial, has frozen
the display."
  (when global-hatty-mode
    (global-hatty-mode -1)
    (when (fboundp 'clear-image-cache) (clear-image-cache t))
    (redisplay t)))

(defvar tome-hats-test-map nil
  "When non-nil, pins hats and bypasses hatty.
A list of (COLOR CHAR POS [BUFFER]), where COLOR is a color name or
\"default\", followed by a shape name for a shaped hat (\"blue fox\"), CHAR a character, POS a buffer position or (LINE . COLUMN)
at the start of the session, and BUFFER a buffer name, by default the
current buffer when the first hat resolves.  Pinned hats are markers,
so they move with edits like real ones and are never reallocated.")

(defvar tome-hats--pinned nil
  "(MAP . HATS): `tome-hats-test-map' and its hats as (COLOR CHAR MARKER).")

(defun tome-hats--position (pos)
  (if (consp pos)
      (save-excursion
        (goto-char (point-min))
        (forward-line (1- (car pos)))
        (+ (point) (cdr pos)))
    pos))

(defun tome-hats--pinned ()
  (unless (and (eq (car tome-hats--pinned) tome-hats-test-map)
               (seq-every-p (lambda (hat) (marker-buffer (nth 2 hat))) (cdr tome-hats--pinned)))
    (setq tome-hats--pinned
          (cons tome-hats-test-map
                (mapcar (pcase-lambda (`(,color ,char ,pos ,buffer))
                          (with-current-buffer (or buffer (current-buffer))
                            (list color char (copy-marker (tome-hats--position pos)))))
                        tome-hats-test-map))))
  (cdr tome-hats--pinned))

(defun tome-hats--token-at (marker)
  "Markers around the word or symbol at MARKER, or the single character there."
  (with-current-buffer (marker-buffer marker)
    (save-excursion
      (goto-char marker)
      (if (and (char-after) (memq (char-syntax (char-after)) '(?w ?_)))
          (cons (progn (skip-syntax-backward "w_") (point-marker))
                (progn (goto-char marker) (skip-syntax-forward "w_") (point-marker)))
        (cons (point-marker) (copy-marker (1+ marker)))))))

(defun tome-hats--matches-p (ch char)
  "Whether a hat on CH answers to CHAR, nil meaning any character without
a spoken word (\"special\")."
  (if char (eq ch char) (not (memq ch (tome-words-graphemes)))))

(defun tome-hats-resolve (color char &optional shape)
  "Markers (BEG . END) around the token under the COLOR hat of SHAPE (nil
for the plain one) on CHAR, or with CHAR nil on a character without a
spoken word.  The hat may be in any visible window.  Return nil when
there is none."
  (if tome-hats-test-map
      (when-let* ((style (tome-hats-spoken-style color shape))
                  (hat (seq-find (pcase-lambda (`(,c ,ch ,m))
                                   (and (equal c style) (tome-hats--matches-p ch char)
                                        (get-buffer-window (marker-buffer m) t)
                                        (< m (with-current-buffer (marker-buffer m) (point-max)))))
                                 (tome-hats--pinned))))
        (tome-hats--token-at (nth 2 hat)))
    (when-let* ((shape (if shape (tome-hats--shape shape) 'default))
                (color (tome-hats--color color))
                (region (if char (hatty-locate-token char color shape)
                          (tome-hats--special color shape))))
      (cons (copy-marker (car region)) (copy-marker (cdr region))))))

(defun tome-hats-snapshot ()
  "Every hat in a visible window, each (STYLE CHAR BEG . END): STYLE its
name, as `tome-hats-style-name' gives it, CHAR its character, and
markers around its token, which move with edits."
  (if tome-hats-test-map
      (cl-loop for (style char m) in (tome-hats--pinned)
               when (get-buffer-window (marker-buffer m) t)
               collect (cons style (cons char (tome-hats--token-at m))))
    (cl-loop for buffer in (delete-dups (mapcar #'window-buffer (window-list-1 nil nil 'visible)))
             nconc (mapcar (lambda (hat)
                             (let ((region (with-current-buffer buffer (tome-compat-hat-token-region hat))))
                               (cl-list* (tome-hats-style-name (tome-compat-hat-color hat)
                                                                  (tome-compat-hat-shape hat))
                                      (tome-compat-hat-character hat)
                                      (copy-marker (car region) t) (copy-marker (cdr region)))))
                           (tome-compat-hats buffer)))))

(defun tome-hats-in-snapshot (snapshot style char)
  "Markers (BEG . END) of the STYLE hat on CHAR in SNAPSHOT, as
`tome-hats-snapshot' gives it, or nil.  CHAR nil is a character
without a spoken word."
  (cddr (seq-find (pcase-lambda (`(,s ,ch . ,_)) (and (equal s style) (tome-hats--matches-p ch char)))
                  snapshot)))

(defun tome-hats--special (color shape)
  "Token region of the COLOR hat of SHAPE on a character without a spoken word."
  (when-let* ((hat (seq-find (lambda (hat) (and (eq (tome-compat-hat-color hat) color)
                                                (eq (tome-compat-hat-shape hat) shape)
                                                (tome-hats--matches-p (tome-compat-hat-character hat) nil)))
                             (mapcan #'tome-compat-hats
                                     (delete-dups (mapcar #'window-buffer (window-list-1 nil nil 'visible)))))))
    (tome-compat-hat-token-region hat)))

(defun tome--hat-map ()
  "Hats in the current buffer as (STYLE CHAR [LINE COLUMN]) lists, STYLE
being the color, then the shape unless plain."
  (mapcar (lambda (hat)
            (let ((pos (marker-position (tome-compat-hat-marker hat))))
              (list (tome-hats-style-name (tome-compat-hat-color hat) (tome-compat-hat-shape hat))
                    (string (tome-compat-hat-character hat))
                    (save-excursion (goto-char pos) (vector (line-number-at-pos) (current-column))))))
          (seq-filter (lambda (h) (eq (marker-buffer (tome-compat-hat-marker h)) (current-buffer)))
                      (tome-compat-hats))))

(defun tome-hats--record (dir)
  "Write the current buffer's hats to hats.json in DIR."
  (let ((json (json-serialize (vconcat (mapcar #'vconcat (tome--hat-map))))))
    (with-temp-file (expand-file-name "hats.json" dir) (insert json))))

(defun tome-hats--slot-words (slot words)
  "While Tome's styles are applied, what WORDS, a function, returns, or
nothing without hats; otherwise the vocabulary's words of SLOT."
  (if tome-hats--saved
      (and tome-hats (funcall words))
    (tome-vocabulary-get 'slots slot)))

(tome-define-slot "shape"
  :words (lambda () (tome-hats--slot-words
                     'shape (lambda () (seq-keep (pcase-lambda (`(,name . ,shape)) (and (assq shape hatty-shapes) name))
                                                 (tome-hats-shape-names))))))
(tome-define-slot "color"
  :words (lambda () (tome-hats--slot-words
                     'color (lambda () (seq-keep (pcase-lambda (`(,name . ,color)) (and (assq color hatty-colors) name))
                                                 (tome-hats-color-names))))))
(pcase-dolist (`(,copy . ,original) (tome-vocabulary-get 'copies))
  (tome-define-slot (symbol-name copy)
    :words (lambda () (tome-hats--slot-words (intern original)
                                             (lambda () (tome-vocabulary-get 'slots (intern original)))))))

(provide 'tome-hats)
;;; tome-hats.el ends here
