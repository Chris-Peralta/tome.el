;;; tome-targets.el --- What voice commands act on -*- lexical-binding: t -*-

;; SPDX-License-Identifier: AGPL-3.0-or-later

;;; Commentary:

;; Resolves parsed targets (hats, marks, ranges, lists, modifiers) into
;; cursorfree targets.  Targets may be in any visible window.  Errors
;; are `user-error's saying why there is nothing to act on.

;;; Code:

(require 'cl-lib)
(require 'cursorfree-core)
(require 'multiple-cursors)
(require 'tome-compat-edit)
(require 'incant-grammar)
(require 'incant-actions)
(require 'tome-words)
(require 'tome-hats)
(require 'tome-scopes)
(require 'tome-modifiers)

(defun tome--yanked (string)
  "STRING as yanking would insert it: through its yank handler and
`yank-transform-functions', without `yank-excluded-properties'."
  (with-temp-buffer
    (insert-for-yank string)
    (buffer-string)))

(defvar tome--marks nil
  "Alist of (NAME . PROPERTIES), what `tome-define-mark' defined.")

(defun tome-define-mark (name &rest properties)
  "Define the mark NAME by PROPERTIES:
  :regions FN       FN, called with BARE as `tome--mark-regions' is,
                    returns marker pairs (BEG . END)
  :read, :write FN  for text outside any buffer: READ, called with the
                    target, returns it and WRITE, called with the text
                    and the target, replaces it
NAME is said as it is, \"chuck NAME\", unless the vocabulary has it; a
name that is a word, but not a mark's, is refused unless :unspoken."
  (let ((slots (incant-grammar-word-slots name)))
    (when (and slots (not (memq 'mark slots)) (not (plist-get properties :unspoken)))
      (user-error "\"%s\" already means something else" name)))
  (setf (alist-get name tome--marks nil nil #'equal) properties))

(defun tome-custom-marks ()
  "The defined marks the vocabulary has no word for."
  (sort (seq-keep (pcase-lambda (`(,name . ,props))
                    (unless (or (plist-get props :unspoken) (incant-grammar-word-slots name)) name))
                  tome--marks)
        #'string<))

(defun tome--store (spec)
  "The properties of SPEC's mark when it holds text outside any buffer."
  (let ((props (alist-get (plist-get spec :mark) tome--marks nil nil #'equal)))
    (and (plist-get props :read) props)))

(defun tome--text-of (spec)
  "The text SPEC stands for when it is not in a buffer: a store, as
yanking it would insert it, or a literal; nil with modifiers."
  (unless (or (plist-get spec :modifiers) (plist-get spec :items) (plist-get spec :end))
    (if-let* ((store (tome--store spec)))
        (tome--yanked (funcall (plist-get store :read) spec))
      (plist-get spec :literal))))

(defun tome--without (spec keys)
  "SPEC without the properties KEYS."
  (cl-loop for (k v) on spec by #'cddr unless (memq k keys) append (list k v)))

(defun tome--infer-its (spec)
  "SPEC with each \"its\" replaced by the mark of the target before it,
in spoken order, as Cursorless infers it: \"bring air after line its\"."
  (let (previous)
    (cl-labels ((primitive (p)
                  (let ((mods (plist-get p :modifiers)))
                    (if (not (seq-find (lambda (m) (equal (plist-get m :type) "its")) mods))
                        (progn (setq previous (tome--mark-of p)) p)
                      (unless previous (user-error "\"its\" needs a target before it"))
                      (append (list :modifiers (seq-remove (lambda (m) (equal (plist-get m :type) "its")) mods))
                              previous
                              (tome--without p '(:modifiers :color :shape :letter :mark :number :literal :search :backward :window))))))
                (span (p)
                  (let ((start (primitive p)))
                    (if-let* ((end (plist-get p :end)))
                        (plist-put (copy-sequence start) :end (primitive end))
                      start)))
                (target (p)
                  (if-let* ((items (plist-get p :items)))
                      (plist-put (copy-sequence p) :items (mapcar #'span items))
                    (span p))))
      (let ((main (target (tome--without spec '(:destination :position)))))
        (if-let* ((dest (plist-get spec :destination)))
            (append main (list :position (plist-get spec :position) :destination (target dest)))
          main)))))

(defun tome--mark-of (spec)
  (cond ((plist-get spec :letter)
         (append (list :color (plist-get spec :color) :letter (plist-get spec :letter))
                 (when-let* ((shape (plist-get spec :shape))) (list :shape shape))))
        ((plist-get spec :literal) (list :literal (plist-get spec :literal)))
        ((plist-get spec :search) (list :search (plist-get spec :search) :backward (plist-get spec :backward)))
        ((plist-get spec :number) (list :mark (plist-get spec :mark) :number (plist-get spec :number)))
        (t (list :mark (plist-get spec :mark)))))

(defun tome--pieces (spec)
  "Cursorfree targets for the regions SPEC names."
  (mapcan #'tome--span (or (plist-get spec :items) (list spec))))

(defun tome--span (spec)
  "Targets SPEC names: one per region of its start, through its :end.
A leading \"every\" applies to the whole range, and an end without
modifiers takes the start's scopes, as in Cursorless."
  (let ((end (plist-get spec :end))
        (mods (plist-get spec :modifiers)))
    (if (not end)
        (tome--primitive spec)
      (let* ((every (when (equal (plist-get (car mods) :type) "every") (car mods)))
             (mods (if every (cdr mods) mods))
             (starts (tome--primitive (plist-put (copy-sequence spec) :modifiers mods)))
             (ends (tome--primitive
                    (if (plist-get end :modifiers) end
                      (plist-put (copy-sequence end) :modifiers
                                 (seq-filter (lambda (m) (equal (plist-get m :type) "containing")) mods))))))
        (when (cdr ends) (user-error "a range ends at one place"))
        (let ((ranges (mapcan (lambda (start) (tome--range (plist-get spec :range) start (car ends)))
                              starts)))
          (if every (tome-modifiers-apply (list every) ranges) ranges))))))

(declare-function winum-get-window-by-number "winum")
(declare-function flymake-diagnostics "flymake")
(declare-function flymake-diagnostic-beg "flymake")
(declare-function flymake-diagnostic-end "flymake")

(defun tome-window (n)
  "Window number N: winum's when `winum-mode' is on, otherwise counting
from the frame's top left window, as winum does by default."
  (or (if (bound-and-true-p winum-mode)
          (winum-get-window-by-number n)
        (nth (1- n) (window-list nil 'no-mini (frame-first-window))))
      (user-error "No window %d" n)))

(defun tome--primitive (spec)
  "Targets for one end of SPEC: a hat or mark, changed by its modifiers,
in window :window when SPEC numbers one."
  (if-let* ((n (plist-get spec :window)))
      (with-selected-window (tome-window n)
        (tome--primitive (plist-put (copy-sequence spec) :window nil)))
    (tome--primitive-here spec)))

(defun tome--primitive-here (spec)
  (tome-modifiers-apply
   (plist-get spec :modifiers)
   (if (plist-get spec :number)
       (list (tome-scopes-apply "line" (cursorfree-make-target (tome--line-mark spec))))
     (mapcar (lambda (region) (cursorfree-make-target region))
             (tome--mark-regions (tome--mark-of spec) (plist-get spec :modifiers))))))

(defun tome--line-mark (spec)
  "Markers at the start of the line SPEC's line mark names: \"row\" a
visible line by its number modulo 100, \"long row\" by its number, and
\"up\" and \"down\" counting from the cursor's."
  (let* ((n (plist-get spec :number))
         (line (pcase (plist-get spec :mark)
                 ("row" (let* ((first (line-number-at-pos (window-start)))
                               (guess (+ (- first (% first 100)) n)))
                          (when (< guess first) (setq guess (+ guess 100)))
                          (if (<= guess (line-number-at-pos (window-end nil t))) guess
                            (user-error "No visible row %d" n))))
                 ("long row" n)
                 ("up" (- (line-number-at-pos) n))
                 ("down" (+ (line-number-at-pos) n)))))
    (save-excursion
      (goto-char (point-min))
      (unless (and (> line 0) (zerop (forward-line (1- line))))
        (user-error "No line %d" line))
      (cons (point-marker) (point-marker)))))

(defvar tome--that nil
  "Marker pairs (BEG . END) around what the last voice command acted on.")

(defvar tome--source nil
  "Marker pairs (BEG . END) around the sources of the last bring, move,
swap or clone.")

(defun tome--mark-regions (mark &optional bare)
  "Marker pairs (BEG . END) for the regions MARK names.
With BARE, \"this\" without a selection is the cursor itself, for a
modifier to widen, rather than the symbol there."
  (pcase mark
    (`(:color ,color :letter ,letter . ,shape)
     (let ((name (string-join (delq nil (list color (plist-get shape :shape))) " ")))
       ;; A chain's snapshot is `tome--snapshot-hats''s, an utterance's
       ;; `tome-hats-snapshot''s.
       (list (if-let* ((heard (or (cdr (assoc (list color letter (plist-get shape :shape)) incant-chain-snapshot))
                                  (and incant-run-snapshot
                                       (tome-hats-in-snapshot incant-run-snapshot
                                                                 (tome-hats-spoken-style color (plist-get shape :shape))
                                                                 (tome-words-letter-char letter))))))
                 ;; Where the hat was when the chain was heard.
                 (if (and (marker-buffer (car heard))
                          (get-buffer-window (marker-buffer (car heard)) 'visible)
                          (< (car heard) (cdr heard)))
                     (cons (copy-marker (car heard)) (copy-marker (cdr heard)))
                   (user-error "the %s hat on %s is gone" name letter))
               (or (tome-hats-resolve color (tome-words-letter-char letter) (plist-get shape :shape))
                   (user-error "no %s hat on %s" name letter))))))
    (`(:mark ,name . ,_)
     (funcall (or (plist-get (alist-get name tome--marks nil nil #'equal) :regions)
                  (user-error "%s is not in a buffer" name))
              bare))
    (`(:literal ,literal) (list (tome--nearest literal)))
    (`(:search ,text :backward ,backward) (list (tome--found text backward)))))

(tome-define-mark "this"
  :regions (lambda (bare)
             (mapcar (lambda (r) (cons (copy-marker (car r)) (copy-marker (cdr r)))) (tome--this-regions bare))))
(tome-define-mark "that" :regions (lambda (_) (tome--live tome--that "that")))
(tome-define-mark "source" :regions (lambda (_) (tome--live tome--source "source")))
(tome-define-mark "nothing" :regions #'ignore)
(tome-define-mark "clip"
  :read (lambda (_) (or (ignore-errors (current-kill 0 t)) (user-error "The kill ring is empty")))
  :write (lambda (text _) (kill-new text)))
(tome-define-mark "primary"
  :read (lambda (_) (or (ignore-errors (gui-get-primary-selection)) (user-error "No primary selection")))
  :write (lambda (text _) (gui-set-selection 'PRIMARY text)))
(tome-define-mark "register"
  :unspoken t
  :read (lambda (spec)
          (let ((register (tome-words-letter-char (plist-get spec :letter))))
            (pcase (get-register register)
              ((and (pred stringp) text) text)
              ('nil (user-error "Register %c is empty" register))
              (_ (user-error "Register %c holds no text" register)))))
  :write (lambda (text spec) (set-register (tome-words-letter-char (plist-get spec :letter)) text)))
(tome-define-mark "mark"
  :regions (lambda (_) (let ((m (or (mark t) (user-error "No mark set")))) (list (cons (copy-marker m) (copy-marker m))))))
(tome-define-mark "yank"
  :regions (lambda (_) (list (tome--nearest (or (ignore-errors (current-kill 0 t)) (user-error "Nothing yanked yet"))))))
(tome-define-mark "match"
  :regions (lambda (_) (list (tome--nearest (or (car (if isearch-regexp regexp-search-ring search-ring))
                                                  (user-error "Nothing searched yet"))
                                              isearch-regexp))))
(tome-define-mark "problem" :regions (lambda (_) (list (tome--diagnostic))))

(defun tome--diagnostic ()
  "Markers around Flymake's diagnostic at point, or on the cursor's line."
  (let ((diag (and (bound-and-true-p flymake-mode)
                   (or (car (flymake-diagnostics (point)))
                       (car (flymake-diagnostics (line-beginning-position) (line-end-position)))))))
    (unless diag (user-error "No error here"))
    (cons (copy-marker (flymake-diagnostic-beg diag)) (copy-marker (flymake-diagnostic-end diag)))))

(defun tome--live (regions name)
  "Copies of REGIONS whose buffers are live, or an error naming NAME."
  (or (mapcan (lambda (m) (when (marker-buffer (car m)) (list (cons (copy-marker (car m)) (copy-marker (cdr m))))))
              regions)
      (user-error "nothing to call %s yet" name)))

(defun tome--nearest (string &optional regexp)
  "Markers around the occurrence of STRING nearest point, a REGEXP when
that is non-nil."
  (save-excursion
    (let* ((pt (point))
           (found (lambda (search)
                    (and (funcall search string nil t) (< (match-beginning 0) (match-end 0))
                         (cons (match-beginning 0) (match-end 0)))))
           (after (funcall found (if regexp #'re-search-forward #'search-forward)))
           (before (progn (goto-char (if regexp pt (min (point-max) (+ pt (length string)))))
                          (funcall found (if regexp #'re-search-backward #'search-backward))))
           (at (cond ((not (and after before)) (or after before))
                     ((<= (- (car after) pt) (- pt (car before))) after)
                     (t before))))
      (unless at (user-error "no %S here" string))
      (cons (copy-marker (car at)) (copy-marker (cdr at))))))

(defvar tome--last-found nil
  "Markers around the last match \"seek\" named, which saying it again
moves past.")

(defun tome--word-edge-p (pos)
  "Whether a word starts or ends at POS: no letter or digit on one side,
or a lower-case letter before an upper-case one, as in getUser."
  (let ((before (char-before pos))
        (after (char-after pos))
        (alnum (lambda (c) (and c (memq (get-char-code-property c 'general-category) '(Lu Ll Lt Lm Lo Nd))))))
    (or (not (funcall alnum before)) (not (funcall alnum after))
        (and (/= before (upcase before)) (/= after (downcase after))))))

(defun tome--matches (regexp)
  "Each (BEG . END) in the buffer that REGEXP matches whole words of."
  (save-excursion
    (goto-char (point-min))
    (let (matches)
      (while (re-search-forward regexp nil t)
        (let ((m (cons (match-beginning 0) (match-end 0))))
          (when (and (tome--word-edge-p (car m)) (tome--word-edge-p (cdr m)))
            (push m matches))
          (goto-char (1+ (car m)))))
      (nreverse matches))))

(defun tome--found (text backward)
  "Markers around the next match of TEXT's words after the cursor, or
the one before it when BACKWARD, wrapping around.  Words match whole, in
any case and with anything but a new line between them, so \"get user\"
finds get_user and getUser.  The match \"seek\" named last is skipped,
so saying it again moves on."
  (let* ((words (or (split-string text "[^[:alnum:]]+" t) (user-error "Nothing to find")))
         (case-fold-search t)
         (matches (or (tome--matches (mapconcat #'regexp-quote words "[^[:alnum:]\n]*"))
                      (user-error "No %S in this buffer" text)))
         (from (if (use-region-p) (if backward (region-beginning) (region-end)) (point)))
         (last tome--last-found)
         (fresh (lambda (m) (not (and last (eq (marker-buffer (car last)) (current-buffer))
                                      (= (car m) (car last)) (= (cdr m) (cdr last))))))
         (at (if backward
                 (or (seq-find (lambda (m) (and (<= (cdr m) from) (funcall fresh m))) (reverse matches))
                     (car (last matches)))
               (or (seq-find (lambda (m) (and (>= (car m) from) (funcall fresh m))) matches)
                   (car matches)))))
    (when last (set-marker (car last) nil) (set-marker (cdr last) nil))
    (setq tome--last-found (cons (copy-marker (car at)) (copy-marker (cdr at))))
    (cons (copy-marker (car at)) (copy-marker (cdr at)))))

(defun tome--this-regions (&optional bare)
  "\"This\" at each cursor: its region, else the symbol there unless
BARE, else point."
  (let ((at (lambda (pt mk active)
              (if (and active (/= pt mk))
                  (cons (min pt mk) (max pt mk))
                (save-excursion
                  (goto-char pt)
                  (or (unless bare (bounds-of-thing-at-point 'symbol)) (cons pt pt)))))))
    (sort (cons (funcall at (point) (mark t) (use-region-p))
                (when (bound-and-true-p multiple-cursors-mode)
                  (mapcar (lambda (c) (apply at c)) (tome-compat-fake-cursors))))
          #'car-less-than-car)))

(defun tome--region (target)
  (let ((r (cursorfree-region-content-region target)))
    (cons (copy-marker (car r)) (copy-marker (cdr r)))))

(defun tome--here ()
  "Targets at each cursor, for bringing text to."
  (let ((this (cursorfree-this)))
    (or (tome-compat-parallel-targets this) (list this))))

(defun tome--joined (targets)
  "Text of TARGETS, separated as the first one separates its neighbors."
  (mapconcat #'cursorfree-get targets
             (cursorfree-region-post-insertion-string (car targets))))

(defun tome--parallel (targets)
  "One cursorfree target for TARGETS, parallel when there are several."
  (if (cdr targets) (tome-compat-parallel targets) (car targets)))

(provide 'tome-targets)
;;; tome-targets.el ends here
