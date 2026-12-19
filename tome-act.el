;;; tome-act.el --- Tome's actions on targets -*- lexical-binding: t -*-

;; SPDX-License-Identifier: AGPL-3.0-or-later

;;; Commentary:

;; Actions (`tome-define-action') act on targets, which this resolves
;; and runs as one voice command each.  Targets may be in any visible
;; window: edits happen there without moving focus, while actions that
;; place the cursor select the target's window.  Also the functions a
;; user's phony rule acts on a `tome-target' with, as Cursorless's
;; public Talon API.

;;; Code:

(require 'cl-lib)
(require 'pulse)
(require 'cursorfree-core)
(require 'multiple-cursors)
(require 'tome-registry)
(require 'tome-words)
(require 'tome-reader)
(require 'tome-dictate)
(require 'tome-scopes)
(require 'tome-hats)
(require 'tome-targets)

(defcustom tome-flash-duration 0.15
  "Seconds to highlight a target before a destructive action; 0 disables."
  :type 'number
  :group 'tome)

(defface tome-flash '((t :inherit pulse-highlight-start-face)) "Target flash.")

(defcustom tome-changed-duration 0.6
  "Seconds to highlight what a voice command changed; 0 disables.  Text
typed at the cursor is not highlighted."
  :type 'number
  :group 'tome)

(defface tome-changed '((t :inherit highlight)) "What a voice command changed.")

(defmacro tome-define-action (name arglist docstring &rest body)
  "Define the action NAME, a word the vocabulary's action slots bind, and
the command `tome-say-NAME', which acts on the selection or the
cursor.  BODY takes the targets, as cursorfree
targets, then the keywords ARGLIST names from :position, :dests (the
destinations), :name, :snippet, :formatter and :here.  Afterwards \"that\" names
the targets, or what the body passed to `tome-that'.
BODY may start with:
  :cursor t          leave cursors on the targets, in their window
  :needs-content t   refuse an empty target
  :flash t           highlight the targets first
  :source t          remember the targets for the \"source\" mark
  :here t            pass the cursors before the action as :here
  :check FN          FN of the targets gives a reason to refuse, or nil
  :prepare FN        FN of the targets gives (TARGETS . FLASH) to act on
  :spec FN           FN rewrites the parsed target before resolving it
  :redirect FN       FN of the parsed command gives (ACTION . COMMAND)
                     to run instead
  :default-dests FN  FN gives the destinations when none was said
  :on-nothing FN     run FN when there are no targets, instead of failing
  :direct t          run outside the undo history, changing no text
  :accepts-text t    a store or literal target is put at the destinations
  :after-store NAME  with a store destination, run action NAME on the
                     targets after storing them
  :cursorless (LABEL THEIRS OURS)  how it differs from Cursorless or
                     Talon, a row of the documentation's table under
                     LABEL, or NAME when LABEL is nil"
  (declare (indent 2) (doc-string 3))
  (tome--definition 'tome--actions name arglist docstring body))

(defun tome--hats-of (command)
  "The hats COMMAND names, each (COLOR LETTER SHAPE)."
  (let (hats)
    (named-let walk ((x command))
      (when (consp x)
        (when (and (keywordp (car x)) (plist-get x :letter) (plist-member x :color))
          (push (list (plist-get x :color) (plist-get x :letter) (plist-get x :shape)) hats))
        (while (consp x)
          (walk (car x))
          (setq x (cdr x)))))
    hats))

(defun tome--snapshot-hats (commands)
  "(HAT . MARKERS) for each hat COMMANDS name that is on the screen now."
  (delq nil (mapcar (lambda (hat)
                      (when-let* ((region (tome-hats-resolve (nth 0 hat) (tome-words-letter-char (nth 1 hat))
                                                                (nth 2 hat))))
                        ;; Text inserted at either edge stays outside.
                        (cons hat (cons (copy-marker (car region) t) (copy-marker (cdr region))))))
                    (delete-dups (mapcan (lambda (command)
                                           (tome--hats-of (ignore-errors (funcall tome-read-function command))))
                                         commands)))))

(defun tome--edit (fn &optional buffers flash)
  "Call FN as one voice command, undone as one step in the current buffer
and BUFFERS.  FN returns marker pairs (BEG . END) around what \"that\"
names afterwards.  FLASH, marker pairs about to be removed, are
highlighted first when this runs as the command loop's voice command;
one run at once, as one answering a prompt is, edits at once."
  (when (and flash tome--from-command-loop (> tome-flash-duration 0))
    (let ((overlays (tome--highlight flash 'tome-flash)))
      (unwind-protect (progn (redisplay) (sleep-for tome-flash-duration))
        (mapc #'delete-overlay overlays))))
  (let* ((buffers (delete-dups (cons (current-buffer) buffers)))
         (ticks (mapcar #'buffer-chars-modified-tick buffers))
         (cursor (if (use-region-p) (region-beginning) (point))))
    (tome-edit buffers (lambda () (setq tome--that (funcall fn))))
    (tome--show-changes cursor (seq-filter (lambda (r)
                                         (let* ((b (marker-buffer (car r)))
                                                (i (seq-position buffers b)))
                                           (and b (or (null i) (/= (buffer-chars-modified-tick b) (nth i ticks))))))
                                       tome--that)))
  nil)

(defun tome--highlight (regions face)
  "Overlays with FACE on REGIONS, marker pairs."
  (mapcar (lambda (r)
            (let ((ov (make-overlay (car r) (cdr r) (marker-buffer (car r)))))
              (overlay-put ov 'face face)
              ov))
          regions))

(defun tome--shown-p (pos buffer)
  "Whether a window shows POS in BUFFER, or will once it follows point."
  (with-current-buffer buffer
    (seq-some (lambda (w)
                (or (= pos (window-point w))
                    (and (>= pos (window-start w))
                         (< pos (save-excursion
                                  (goto-char (window-start w))
                                  (vertical-motion (window-body-height w) w)
                                  (point))))))
              (get-buffer-window-list buffer nil 'visible))))

(defun tome--show-changes (cursor regions)
  "Highlight REGIONS, marker pairs around changed text, other than text
typed at CURSOR, and say where the first is when no window shows it."
  (let ((typed (lambda (r) (and (eq (marker-buffer (car r)) (current-buffer))
                                (= (car r) cursor) (= (cdr r) (point))))))
    (when (> tome-changed-duration 0)
      (when-let* ((overlays (tome--highlight (seq-remove (lambda (r) (or (= (car r) (cdr r)) (funcall typed r))) regions)
                                                'tome-changed)))
        (run-with-timer tome-changed-duration nil #'mapc #'delete-overlay overlays)))
    (when-let* ((hidden (seq-find (lambda (r) (not (tome--shown-p (car r) (marker-buffer (car r))))) regions)))
      (let ((buffer (marker-buffer (car hidden))))
        (message "tome: changed line %d%s"
                 (with-current-buffer buffer (line-number-at-pos (car hidden)))
                 (if (eq buffer (window-buffer)) "" (format " of %s" (buffer-name buffer))))))))

(defun tome--type (string)
  "Insert STRING at point, replacing an active region.  Return markers
around it."
  (tome-dictate-delete-selection)
  (let ((beg (point-marker)))
    (insert string)
    (cons beg (point-marker))))

(defun tome--type-command (string)
  "Type STRING as one voice command."
  (tome--edit (lambda () (list (tome--type string)))))

;;;; Running actions

(defun tome--act (action spec)
  "Run ACTION on the targets SPEC, a parsed action plist, names, or on
the selection or the cursor when SPEC is nil."
  (tome--run-action action (or spec '(:modifiers nil :mark "this"))))

(setq tome-action-function #'tome--act)

(defun tome--run-action (action spec)
  "Resolve the targets in SPEC, a parsed action plist, and run ACTION."
  (let ((props (or (tome--action action) (user-error "no action %s" action)))
        (dest-spec (plist-get spec :destination)))
    (cond
     ((plist-get props :redirect)
      (pcase-let ((`(,redirected . ,command) (funcall (plist-get props :redirect) spec)))
        (tome--run-action redirected command)))
     ((and (plist-get props :accepts-text) (tome--text-of spec))
      (let ((content (tome--text-of spec))
            (dests (if dest-spec (tome--pieces dest-spec) (tome--here))))
        (tome--edit (lambda () (tome--put content (plist-get spec :position) dests))
                       (mapcar #'cursorfree-buffer dests))))
     ((tome--store dest-spec)
      (funcall (plist-get (tome--store dest-spec) :write) (tome--joined (tome--pieces spec)) dest-spec)
      (when-let* ((after (plist-get props :after-store)))
        (tome--run-action after (tome--without spec '(:destination :position)))))
     ((or (tome--store spec) (tome--store dest-spec))
      (user-error "%s is not in a buffer" (plist-get (if (tome--store spec) spec dest-spec) :mark)))
     (t (tome--run-targets action props spec)))))

(defun tome--run-targets (action props spec)
  (let* ((spec (tome--infer-its (funcall (or (plist-get props :spec) #'identity) spec)))
         (targets (tome--pieces spec))
         (dest-spec (plist-get spec :destination))
         (dest (and dest-spec (tome--pieces dest-spec))))
    (cond
     ((and (null targets) (plist-get props :on-nothing))
      (funcall (plist-get props :on-nothing))
      nil)
     ((or (null targets) (and dest-spec (null dest)))
      (user-error "nothing to %s" action))
     ((and (plist-get props :needs-content)
           (seq-some (lambda (tg) (and (not (tome-scopes-prop tg :position))
                                       (not (tome-scopes-line-p (tome-scopes-prop tg :scope)))
                                       (let ((r (tome--region tg))) (= (car r) (cdr r)))))
                     targets))
      (user-error "nothing to %s here" action))
     ((and (plist-get props :cursor) (cdr (delete-dups (mapcar #'cursorfree-buffer targets))))
      (user-error "%s" "cursors can't span buffers"))
     ((when-let* ((check (plist-get props :check)))
        (when-let* ((why (funcall check targets))) (user-error "%s" why))))
     ((plist-get props :direct)
      (funcall (plist-get props :function) targets)
      nil)
     (t
      (pcase-let* ((`(,targets . ,flash)
                    (if-let* ((prepare (plist-get props :prepare)))
                        (funcall prepare targets)
                      (cons targets (and (plist-get props :flash) (mapcar #'tome--region targets)))))
                   (context (list :position (plist-get spec :position)
                                  :dests (or dest (when-let* ((f (plist-get props :default-dests))) (funcall f)))
                                  :name (plist-get spec :name)
                                  :snippet (plist-get spec :snippet)
                                  :formatter (plist-get spec :formatter))))
        (tome--edit (lambda () (tome--act-on props targets context))
                       (mapcar #'cursorfree-buffer (append targets (plist-get context :dests)))
                       flash))))))

(defun tome--markers (region)
  "Markers around REGION that grow with text inserted at its end."
  (cons (copy-marker (car region)) (copy-marker (cdr region) t)))

(defvar tome--named nil
  "What the running action passed to `tome-that'.")

(defun tome-that (regions)
  "Have \"that\" name REGIONS, marker pairs, after the running action
instead of its targets.  Return REGIONS."
  (setq tome--named regions))

(defun tome--act-on (props sources context)
  "Call the action with PROPS on SOURCES with CONTEXT, the plist of its
keywords.  Return markers around each region \"that\" names afterwards."
  (let ((that (mapcar (lambda (s) (tome--markers (tome--region s))) sources))
        (context (if (plist-get props :here) (append (list :here (tome--here)) context) context)))
    (when (plist-get props :cursor)
      (push-mark nil t)
      (when (bound-and-true-p multiple-cursors-mode) (multiple-cursors-mode 0))
      (tome--focus (cursorfree-buffer (car sources)))
      (when (bound-and-true-p multiple-cursors-mode) (multiple-cursors-mode 0)))
    (when (plist-get props :source)
      (setq tome--source (mapcar (lambda (s) (tome--markers (tome--region s))) sources)))
    (let ((tome--named nil))
      (apply (plist-get props :function) sources context)
      (or tome--named that))))

(defun tome--focus (buffer)
  "Select a window showing BUFFER and make it current."
  (unless (eq buffer (window-buffer))
    (if-let* ((window (get-buffer-window buffer)))
        (select-window window)
      (switch-to-buffer buffer)))
  (set-buffer buffer))

(defun tome--put (content position dests)
  "Put CONTENT at each of DESTS, replacing it or POSITION \"after\" or
\"before\" it.  Return markers around each copy."
  (mapcar
   (lambda (dest)
     (let* ((dest (tome-scopes-with-separator dest))
            (dest-region (cursorfree-content-region dest))
            (at (copy-marker (if (equal position "after") (cdr dest-region) (car dest-region))))
            (end (copy-marker at t)))
       (pcase position
         ("after" (cursorfree-put-after dest content))
         ("before" (cursorfree-put-before dest content))
         (_ (cursorfree-put dest content)))
       (with-current-buffer (marker-buffer at)
         (if (equal position "after")
             (cons (copy-marker (- end (length content))) end)
           (cons at (copy-marker (+ at (length content)) t))))))
   dests))

;;;; For the user's phony rules

;; As Cursorless's public Talon API: the phony interfaces
;; `tome-target' and `tome-destination' say targets, and these
;; functions act on their values.  A user's own provider of either
;; replaces Tome's, `tome-target/default' and
;; `tome-destination/default'; a target's value is a target plist, as
;; `tome-reader-target-p' checks.  All a user's command does is one
;; voice command.

(phony-define-interface tome-destination
  "Where `tome-insert' puts text: \"to\" a target, replacing it, or
\"before\" or \"after\" it, as (:position POSITION :target TARGET)."
  :module tome :default tome-destination/default)

(phony-defun tome-destination/default ((position tome-position) (target tome-target))
  "Tome's `tome-destination': a position and a target."
  :module tome :interactive nil
  (list :position position :target target))

(defun tome--user-pieces (target)
  "The pieces the `tome-target' value TARGET names, or refuse."
  (let ((spec (tome--infer-its target)))
    (when (tome--store spec) (user-error "%s is not in a buffer" (plist-get spec :mark)))
    (or (tome--pieces spec) (user-error "nothing there"))))

(defun tome-regions (target)
  "The regions TARGET, a `tome-target' value, names: a list of (BEG
. END), one per target, so \"air and bomb\" is two."
  (mapcar #'tome--region (tome--user-pieces target)))

(defun tome-get-text-list (target)
  "The text of each target TARGET, a `tome-target' value, names."
  (mapcar #'cursorfree-get (tome--user-pieces target)))

(defun tome-get-text (target)
  "The text TARGET, a `tome-target' value, names, several targets
joined as \"copy\" joins them."
  (tome--joined (tome--user-pieces target)))

(defun tome-command (action target)
  "Run the Tome ACTION, named as `tome-define-action' names it
\(\"chuck\"), on TARGET, a `tome-target' value."
  (tome--run-action action target))

(defun tome-insert (destination text)
  "Put TEXT at DESTINATION, a `tome-destination' value."
  (let ((dests (tome--user-pieces (plist-get destination :target))))
    (tome--edit (lambda () (tome--put text (plist-get destination :position) dests))
                   (mapcar #'cursorfree-buffer dests))))

(defun tome-reformat (target formatter)
  "Reformat what TARGET, a `tome-target' value, names with FORMATTER,
a word of the formatter slot (\"snake\")."
  (tome--run-action "format" (append target (list :formatter formatter))))

(provide 'tome-act)
;;; tome-act.el ends here
