;;; tome-edits.el --- The actions voice commands name -*- lexical-binding: t -*-

;; SPDX-License-Identifier: AGPL-3.0-or-later

;;; Commentary:

;; Every action a command can name, each defined once with
;; `tome-define-action', and the helpers they share.

;;; Code:

(require 'cl-lib)
(require 'cursorfree-core)
(require 'multiple-cursors)
(require 'tome-compat-edit)
(require 'tome-act)
(require 'tome-commands)
(require 'tome-dictate)
(require 'tome-scopes)
(require 'tome-snippets)

(declare-function eglot-code-action-extract "eglot")
(declare-function eglot-managed-p "eglot")
(declare-function eglot-code-action-quickfix "eglot")
(declare-function eglot-find-typeDefinition "eglot")
(declare-function eglot-rename "eglot")
(declare-function ffap-file-at-point "ffap")
(declare-function org-open-at-point "org")

;;;; Selecting and placing cursors

(tome-define-action "take" (sources)
  "Select the targets, or put a cursor at each position."
  :cursor t :needs-content t :on-nothing #'deactivate-mark
  (let ((target (tome--parallel sources)))
    (if (seq-every-p (lambda (s) (tome-scopes-prop s :position)) sources)
        (progn (deactivate-mark)
               (cursorfree-on-content-region-cursor-effect target (lambda (r) (goto-char (car r)))))
      (cursorfree-select target)
      (activate-mark)
      (setq deactivate-mark nil))))

(defun tome--cursor-at (sources side)
  "Put a cursor at the start or, with SIDE `end', the end of each of SOURCES."
  (deactivate-mark)
  (cursorfree-on-content-region-cursor-effect (tome--parallel sources)
    (lambda (r) (goto-char (if (eq side 'end) (cdr r) (car r))))))

(tome-define-action "front" (sources)
  "Put a cursor before each target."
  :cursor t
  (tome--cursor-at sources 'start))

(tome-define-action "post" (sources)
  "Put a cursor after each target."
  :cursor t
  (tome--cursor-at sources 'end))

(tome-define-action "change" (sources)
  "Delete the targets, leaving a cursor in each place."
  :cursor t :flash t
  (deactivate-mark)
  (cursorfree-change (tome--parallel sources)))

(defun tome--open-line-at (region above)
  (funcall (if above #'cursorfree-drink #'cursorfree-pour) (cursorfree-make-target region))
  (when (derived-mode-p 'prog-mode) (indent-according-to-mode)))

(defun tome--new-instance (sources before)
  "Start an instance of each source's scope BEFORE or after it, with a
cursor where it goes, or open a line for a source with no scope or a
line."
  (deactivate-mark)
  (let ((separators
         (mapcar (lambda (s)
                   (let ((r (tome--region s))
                         (scope (tome-scopes-prop s :scope)))
                     (cons (car r)
                           (unless (or (not scope) (tome-scopes-line-p scope))
                             (with-current-buffer (marker-buffer (car r))
                               (tome-scopes-separator scope r))))))
                 sources)))
    (cursorfree-on-content-region-cursor-effect (tome--parallel sources)
      (lambda (r)
        (let ((separator (cdr (seq-find (lambda (e) (and (eq (marker-buffer (car e)) (current-buffer))
                                                         (= (car e) (car r))))
                                        separators))))
          (cond ((not separator) (tome--open-line-at r before))
                (before (goto-char (car r)) (save-excursion (insert separator)))
                (t (goto-char (cdr r)) (insert separator)))))))
  (tome-that (list (tome--markers (cons (point) (point))))))

(tome-define-action "drink" (sources)
  "Start a new instance of each target's scope before it, or open a line
above a target with no scope."
  :cursor t
  (tome--new-instance sources t))

(tome-define-action "pour" (sources)
  "Start a new instance of each target's scope after it, or open a line
below a target with no scope."
  :cursor t
  (tome--new-instance sources nil))

(defun tome--extend (sources here side)
  "Select HERE, the cursors before, and SOURCES, or with SIDE `start' or
`end' a cursor there."
  (let ((new (mapcar (lambda (s)
                       (let ((r (tome--region s)))
                         (pcase side
                           ('start (cons (car r) (car r)))
                           ('end (cons (cdr r) (cdr r)))
                           (_ r))))
                     sources)))
    (cursorfree-select (tome--parallel
                        (mapcar #'cursorfree-make-target
                                (sort (append (mapcar #'tome--region here) new) #'car-less-than-car))))
    (activate-mark)
    (setq deactivate-mark nil)))

(defun tome--same-buffer (targets)
  (unless (eq (cursorfree-buffer (car targets)) (current-buffer))
    "cursors can't span buffers"))

(tome-define-action "extend" (sources &key here)
  "Select the targets too (Cursorless \"append\")."
  :cursor t :here t :check #'tome--same-buffer
  (tome--extend sources here nil))

(tome-define-action "extend front" (sources &key here)
  "Add a cursor before each target."
  :cursor t :here t :check #'tome--same-buffer
  (tome--extend sources here 'start))

(tome-define-action "extend post" (sources &key here)
  "Add a cursor after each target."
  :cursor t :here t :check #'tome--same-buffer
  (tome--extend sources here 'end))

(tome-define-action "place" (sources)
  "Limit the next \"every instance\" to the targets, or start \"next
instance\" after them (Cursorless \"from\")."
  :direct t
  (setq tome-scopes-instance-reference (mapcar #'tome--region sources)))

;;;; Removing, copying and moving

(defun tome--chuck-targets (targets)
  "TARGETS as what deleting them removes, and the regions to flash."
  (let* ((just (seq-filter #'tome--exact-removal-p targets))
         (regions (tome--merge
                   (mapcar (lambda (tg) (tome-scopes-removal (tome-scopes-prop tg :scope) (tome--region tg)))
                           (seq-remove #'tome--exact-removal-p targets))))
         (exact (mapcar (lambda (tg) (tome-scopes-removal (tome-scopes-prop tg :scope) (tome--region tg)))
                        just)))
    (cons (append (mapcar #'cursorfree-make-target regions)
                  (mapcar (lambda (r) (cursorfree-make-target r :deletion-region r)) exact))
          (append regions exact))))

(tome-define-action "chuck" (sources)
  "Delete the targets and the space around them."
  :needs-content t :prepare #'tome--chuck-targets
  (save-excursion (cursorfree-delete (tome--parallel sources))))

(tome-define-action "bring" (sources &key position dests)
  "Copy the targets to the cursor, or POSITION the destinations."
  :needs-content t :source t :accepts-text t
  (tome-that (tome--put (tome--joined sources) position (or dests (tome--here)))))

(tome-define-action "move" (sources &key position dests)
  "Bring the targets, then delete them."
  :needs-content t :source t :flash t :accepts-text t :after-store "chuck"
  (tome-that (tome--put (tome--joined sources) position (or dests (tome--here))))
  (save-excursion (cursorfree-delete (tome--parallel sources))))

(tome-define-action "swap" (sources &key dests)
  "Exchange the targets with the destination."
  :needs-content t :source t
  (tome-that (list (tome--markers (tome--region (car dests)))))
  (cursorfree-swap (tome--parallel sources) (car dests)))

(tome-define-action "clone" (sources)
  "Copy each target after itself."
  :needs-content t :source t
  (tome-that (mapcan (lambda (s) (tome--put (cursorfree-get s) "after" (list s))) sources)))

(tome-define-action "clone up" (sources)
  "Copy each target before itself."
  (tome-that (mapcan (lambda (s) (tome--put (cursorfree-get s) "before" (list s))) sources)))

(tome-define-action "copy" (_sources)
  "Copy the targets to the kill ring."
  :redirect (lambda (spec) (cons "bring" (append spec '(:position "to" :destination (:modifiers nil :mark "clip"))))))

(tome-define-action "carve" (_sources)
  "Kill the targets."
  :redirect (lambda (spec) (cons "move" (append spec '(:position "to" :destination (:modifiers nil :mark "clip"))))))

(tome-define-action "paste" (_sources)
  "Bring the last kill to or beside the target."
  :redirect (lambda (spec)
              (cons "bring" (list :modifiers nil :mark "clip" :position (plist-get spec :position)
                                  :destination (tome--without spec '(:position))))))

(tome-define-action "give" (sources)
  "Drop the selection and the cursors on the targets (Cursorless \"give\")."
  (tome--give sources))

;;;; Lines

(tome-define-action "comment" (sources)
  "Comment or uncomment the targets' lines."
  :check (lambda (targets)
           (when (seq-some (lambda (tg) (not (buffer-local-value 'comment-start (cursorfree-buffer tg)))) targets)
             "no comment syntax here"))
  (tome--on-lines sources #'comment-or-uncomment-region))

(tome-define-action "indent" (sources)
  "Shift the targets' lines right by `standard-indent'."
  :cursorless '("indent, dedent" "the editor's indent size" "`standard-indent` columns (four unless your mode sets it)")
  (tome--on-lines sources (lambda (beg end) (indent-rigidly beg end standard-indent))))

(tome-define-action "dedent" (sources)
  "Shift the targets' lines left by `standard-indent'."
  (tome--on-lines sources (lambda (beg end) (indent-rigidly beg end (- standard-indent)))))

(tome-define-action "join" (sources)
  "Join each target's lines, or its line with the next."
  (tome--each sources (lambda (r)
                           (if (tome--one-line-p r)
                               (save-excursion (goto-char (car r)) (join-line t))
                             (join-line nil (car r) (cdr r))))))

(tome-define-action "break" (sources)
  "Start a new line at each target."
  (tome--each sources (lambda (r) (save-excursion (goto-char (car r)) (delete-horizontal-space t))))
  (cursorfree-break (tome--parallel sources)))

(tome-define-action "drop" (sources)
  "Insert a blank line above each target."
  (mapc #'cursorfree-drop sources))

(tome-define-action "float" (sources)
  "Insert a blank line below each target."
  (mapc #'cursorfree-float sources))

(tome-define-action "puff" (sources)
  "Insert a blank line above and below each target."
  (mapc #'cursorfree-puff sources))

(tome-define-action "drag up" (sources)
  "Move the targets' lines up one line (Talon)."
  :cursorless '("drag up, drag down" "(Talon) move the line at the cursor" "also take a target: \"drag up air past bomb\"")
  (tome-that (tome--each sources (lambda (r) (tome--drag r t)))))

(tome-define-action "drag down" (sources)
  "Move the targets' lines down one line (Talon)."
  (tome-that (tome--each sources (lambda (r) (tome--drag r nil)))))

;;;; Rewriting text

(tome-define-action "wrap" (sources &key name snippet)
  "Put the delimiters NAME, or spaces for \"void\", around the targets, or
wrap them in the snippet SNIPPET."
  (if snippet
      (tome--snippet-wrap sources snippet)
    (let ((d (if (equal name "void") '(" " . " ") (tome-scopes-delimiters name))))
      (tome-that (tome--each sources (lambda (r) (tome--wrap r d)))))))

(defun tome--code-wrap (sources name typed)
  "Wrap each of SOURCES in the (BEFORE . AFTER) TYPED gives at its start,
or refuse when it gives a string, as the code NAME types alone."
  (tome-that (tome--each sources
                               (lambda (r)
                                 (let ((d (save-excursion (goto-char (car r)) (funcall typed))))
                                   (unless (consp d) (user-error "\"%s\" wraps nothing" name))
                                   (tome--wrap r d))))))

(tome-define-action "funk wrap" (sources &key name)
  "Wrap the targets in a call of the common function NAME in their
language, as \"print(x)\"."
  :cursorless '(nil "(Talon) wraps the selection" "wraps a target")
  (tome--code-wrap sources name (lambda () (tome-code-formatted :call :functions name))))

(tome-define-action "anno wrap" (sources &key name)
  "Wrap the targets in the macro or annotation NAME of their language, as
\"vec![x]\" in Rust."
  :cursorless '(nil "(Talon) wraps the selection" "wraps a target")
  (tome--code-wrap sources name (lambda () (tome-code-value :annotations name))))

(tome-define-action "snip" (sources &key snippet position here)
  "Insert the snippet SNIPPET at the cursor, or in place of the targets
after \"to\", or after or before them."
  :cursorless '(nil "inserts the editor's snippet" "a snippet of `tome-snippet-functions', yasnippet's by default")
  :here t
  (dolist (source (if position sources here))
    (pcase-let ((`(,beg . ,end) (tome--region source)))
      (with-current-buffer (marker-buffer beg)
        (pcase position
          ("after" (goto-char end))
          ("before" (goto-char beg))
          (_ (delete-region beg end) (goto-char beg)))
        (tome-snippets-insert snippet nil)))))

(defun tome--snippet-wrap (sources snippet)
  "Wrap each of SOURCES in the snippet SNIPPET."
  (dolist (source sources)
    (pcase-let ((`(,beg . ,end) (tome--region source)))
      (with-current-buffer (marker-buffer beg)
        (let ((text (buffer-substring beg end)))
          (delete-region beg end)
          (goto-char beg)
          (tome-snippets-insert snippet text))))))

(tome-define-action "snip make" (sources)
  "Start a new snippet holding the targets' text."
  :direct t
  (tome-snippets--call :make (tome--joined sources)))

(tome-define-action "repack" (sources &key name)
  "Replace the delimiters around the targets with NAME's."
  :spec #'tome--with-pair
  (let ((d (if (equal name "void") '(" " . " ") (tome-scopes-delimiters name))))
    (tome-that (tome--each sources (lambda (r) (tome--wrap r d t))))))

(tome-define-action "call" (sources &key dests)
  "Wrap the destinations, or the selection, as a call to the targets."
  :default-dests #'tome--here
  (let ((d (cons (concat (tome--joined sources) "(") ")")))
    (tome-that (tome--each dests (lambda (r) (tome--wrap r d))))))

(tome-define-action "format" (sources &key formatter)
  "Rewrite the targets as FORMATTER says."
  (tome--replace-each sources (lambda (s) (tome--reformat-text formatter s))))

(tome-define-action "increment" (sources)
  "Add one to each number in the targets."
  :cursorless '("increment, decrement" "a number target" "every whole number in the target")
  (tome--replace-each sources (lambda (s) (tome--step s 1))))

(tome-define-action "decrement" (sources)
  "Take one from each number in the targets."
  (tome--replace-each sources (lambda (s) (tome--step s -1))))

(defcustom tome-homophones
  '(("accept" "except") ("ad" "add") ("affect" "effect") ("aisle" "isle")
    ("allowed" "aloud") ("ate" "eight") ("bare" "bear") ("be" "bee") ("beat" "beet")
    ("berry" "bury") ("billed" "build") ("blew" "blue") ("board" "bored") ("brake" "break")
    ("bread" "bred") ("buy" "by" "bye") ("cell" "sell") ("cent" "scent" "sent")
    ("cereal" "serial") ("chews" "choose") ("cite" "sight" "site") ("coarse" "course")
    ("complement" "compliment") ("council" "counsel") ("creak" "creek") ("dear" "deer")
    ("die" "dye") ("dew" "do" "due") ("fair" "fare") ("feat" "feet") ("find" "fined")
    ("flew" "flu" "flue") ("flour" "flower") ("for" "four" "fore") ("forth" "fourth")
    ("great" "grate") ("groan" "grown") ("guessed" "guest") ("hair" "hare") ("hall" "haul")
    ("heal" "heel") ("hear" "here") ("heard" "herd") ("higher" "hire") ("hole" "whole")
    ("hour" "our") ("in" "inn") ("its" "it's") ("knew" "new") ("knight" "night")
    ("knot" "not") ("know" "no") ("knows" "nose") ("lead" "led") ("lessen" "lesson")
    ("loan" "lone") ("made" "maid") ("mail" "male") ("main" "mane") ("meat" "meet")
    ("might" "mite") ("mind" "mined") ("miner" "minor") ("missed" "mist") ("one" "won")
    ("pail" "pale") ("pain" "pane") ("pair" "pare" "pear") ("passed" "past")
    ("peace" "piece") ("peak" "peek" "pique") ("plain" "plane") ("pole" "poll")
    ("pray" "prey") ("principal" "principle") ("rain" "reign" "rein") ("raise" "rays")
    ("rap" "wrap") ("read" "reed") ("real" "reel") ("right" "write" "rite") ("ring" "wring")
    ("road" "rode" "rowed") ("role" "roll") ("root" "route") ("rose" "rows")
    ("sail" "sale") ("scene" "seen") ("sea" "see") ("seam" "seem") ("sew" "so" "sow")
    ("shone" "shown") ("sole" "soul") ("some" "sum") ("son" "sun") ("stair" "stare")
    ("stake" "steak") ("stationary" "stationery") ("steal" "steel") ("suite" "sweet")
    ("tail" "tale") ("taught" "taut") ("tea" "tee") ("their" "there" "they're")
    ("threw" "through") ("throne" "thrown") ("tide" "tied") ("to" "too" "two")
    ("toe" "tow") ("vain" "vane" "vein") ("wade" "weighed") ("waist" "waste")
    ("wait" "weight") ("war" "wore") ("warn" "worn") ("way" "weigh" "whey")
    ("weak" "week") ("wear" "where") ("weather" "whether") ("which" "witch")
    ("whose" "who's") ("wood" "would") ("your" "you're"))
  "Groups of words said alike, for \"phones\", which replaces a word with
the next of its group."
  :type '(repeat (repeat string))
  :group 'tome)

(defun tome--next-homophone (word)
  "The word after WORD in its group of `tome-homophones', cased as
WORD is, or WORD."
  (let* ((case-fold-search nil)
         (group (seq-find (lambda (g) (member-ignore-case word g)) tome-homophones))
         (next (and group (nth (% (1+ (seq-position group (downcase word) #'string-equal-ignore-case))
                                  (length group))
                               group))))
    (cond ((not next) word)
          ((and (cdr (string-to-list word)) (equal word (upcase word)))
           (upcase next))
          ((string-match-p "\\`[[:upper:]]" word) (concat (upcase (substring next 0 1)) (substring next 1)))
          (t next))))

(tome-define-action "phones" (sources)
  "Replace each word of the targets that has a homophone with the next one."
  :cursorless '("phones" "the next homophone of a word, from a long list, or a picker" "every word of the target that has one changes, from a short list in `tome-homophones'")
  (tome--replace-each
   sources
   (lambda (s)
     (let ((out (replace-regexp-in-string "[[:alpha:]']+" #'tome--next-homophone s t t)))
       (if (equal out s) (user-error "No homophone in \"%s\"" s) out)))))

(tome-define-action "arrange" (sources)
  "Sort the targets, or one target's lines (Cursorless \"sort\")."
  :cursorless '("arrange, shuffle, reverse" "reorder several targets" "also reorder the lines of a single target: \"arrange air past bomb\"")
  (tome-that (tome--permute sources 'arrange)))

(tome-define-action "shuffle" (sources)
  "Shuffle the targets, or one target's lines."
  (tome-that (tome--permute sources 'shuffle)))

(tome-define-action "reverse" (sources)
  "Reverse the targets, or one target's lines."
  (tome-that (tome--permute sources 'reverse)))

;;;; Helpers

(defun tome--with-pair (spec)
  "SPEC, or each item of its list, as the pair around it, unless it
already names a pair or string scope."
  (if-let* ((items (plist-get spec :items)))
      (plist-put (copy-sequence spec) :items (mapcar #'tome--with-pair items))
    (let ((m (car (plist-get spec :modifiers))))
      (if (and (equal (plist-get m :type) "containing") (tome-scopes-delimited-p (plist-get m :scope)))
          spec
        (plist-put (copy-sequence spec) :modifiers
                   (cons '(:type "containing" :scope "pair") (plist-get spec :modifiers)))))))

(defun tome--exact-removal-p (target)
  "Whether deleting TARGET removes only its text: with \"just\", for a
blank line, or for delimiters stuck to the text before them, as in
\"call(x)\"."
  (or (tome-scopes-prop target :just)
      (and (tome-scopes-line-p (tome-scopes-prop target :scope))
           (with-current-buffer (cursorfree-buffer target)
             (let ((r (tome-scopes-region target)))
               (string-blank-p (buffer-substring (car r) (cdr r))))))
      (and (let ((scope (tome-scopes-prop target :scope)))
             (or (tome-scopes-delimited-p scope) (equal scope "call")))
           (with-current-buffer (cursorfree-buffer target)
             (let ((c (char-before (car (tome-scopes-region target)))))
               (and c (not (memq c '(?\s ?\t ?\n)))))))))

(defun tome--merge (regions)
  "REGIONS, marker pairs, in order per buffer, joining those that overlap
or have only whitespace between them, so that they are removed as one."
  (mapcan (lambda (buffer)
            (with-current-buffer buffer
              (tome--merge-1 (seq-filter (lambda (r) (eq (marker-buffer (car r)) buffer)) regions))))
          (delete-dups (mapcar (lambda (r) (marker-buffer (car r))) regions))))

(defun tome--merge-1 (regions)
  (let (out)
    (dolist (r (sort (copy-sequence regions) #'car-less-than-car) (nreverse out))
      (if (and out (or (<= (car r) (cdar out))
                       (string-blank-p (buffer-substring (cdar out) (car r)))))
          (setcdr (car out) (max (cdr r) (cdar out)))
        (push (cons (car r) (cdr r)) out)))))


(defun tome--each (sources f)
  "Call F with the region of each of SOURCES, last first, in its buffer.
Return what F returns, in order."
  (nreverse (mapcar (lambda (s)
                      (with-current-buffer (cursorfree-buffer s)
                        (funcall f (tome--region s))))
                    (reverse sources))))

(defun tome--line-span (r)
  "Markers at the start of the first line and the end of the last line
REGION R touches.  A region ending at a line start ends on the line
before."
  (save-excursion
    (let ((beg (progn (goto-char (car r)) (line-beginning-position))))
      (goto-char (cdr r))
      (when (and (bolp) (> (point) beg)) (backward-char))
      (cons (copy-marker beg) (copy-marker (line-end-position) t)))))

(defun tome--one-line-p (r)
  (let ((lines (tome--line-span r)))
    (not (string-search "\n" (buffer-substring (car lines) (cdr lines))))))

(defun tome--on-lines (sources f)
  "Call F with the start and end of the lines each of SOURCES touches."
  (tome--each sources (lambda (r) (let ((lines (tome--line-span r))) (funcall f (car lines) (cdr lines))))))

(defun tome--give (sources)
  "Drop the selection and the cursors inside SOURCES."
  (tome--each sources
                 (lambda (r)
                   (when (and (region-active-p) (< (region-beginning) (cdr r)) (> (region-end) (car r)))
                     (deactivate-mark))
                   (when (bound-and-true-p multiple-cursors-mode)
                     (tome-compat-remove-fake-cursors (car r) (cdr r))
                     (when (= (mc/num-cursors) 1) (multiple-cursors-mode 0))))))

(defun tome--wrap (r delimiters &optional repack)
  "Put DELIMITERS, (OPEN . CLOSE), around region R, in place of the pair
or string delimiters R has with REPACK.  Point at an empty R ends up
inside.  Return markers around the result."
  (let* ((inner (if repack (tome-scopes-interior r) r))
         (beg (copy-marker (car r)))
         (end (copy-marker (cdr r) t))
         (inside (and (= (car inner) (cdr inner)) (= (point) (car inner)))))
    (when (and repack (= (car inner) (car r))) (user-error "No delimiters to repack"))
    (save-excursion
      (goto-char (cdr inner))
      (delete-region (cdr inner) end)
      (insert (cdr delimiters))
      (goto-char beg)
      (delete-region beg (car inner))
      (insert (car delimiters)))
    (when inside (goto-char (+ beg (length (car delimiters)))))
    (cons beg end)))

(defun tome--replace (r text)
  "Replace region R with TEXT, keeping markers in unchanged parts.
Return markers around it."
  (let ((beg (copy-marker (car r))))
    (replace-region-contents (car r) (cdr r) (lambda () text))
    (cons beg (copy-marker (+ beg (length text)) t))))

(defun tome--replace-each (sources f)
  "Replace the text of each of SOURCES with F called on it, and have
\"that\" name the results."
  (tome-that (tome--each sources (lambda (r) (tome--replace r (funcall f (buffer-substring-no-properties (car r) (cdr r))))))))

(defun tome--reformat-text (formatter text)
  (pcase formatter
    ("unformat" (tome-dictate-unformat text))
    ("capital" (upcase-initials text))
    (_ (tome-dictate-format formatter (tome-dictate-unformat text)))))

(defun tome--step (text n)
  "TEXT with N added to each whole number in it.  A minus sign counts
only when no word character comes before it, and digits after a decimal
point are left alone: \"n-1\" steps 1, \"1.5\" steps 1."
  (let ((pos 0) (out nil) found)
    (while (string-match "-?[0-9]+" text pos)
      (let ((beg (match-beginning 0))
            (end (match-end 0)))
        (when (and (eq (aref text beg) ?-) (> beg 0)
                   (string-match-p "[[:word:]]" (string (aref text (1- beg)))))
          (setq beg (1+ beg)))
        (push (substring text pos beg) out)
        (push (if (and (> beg 1) (eq (aref text (1- beg)) ?.)
                       (string-match-p "[0-9]" (string (aref text (- beg 2)))))
                  (substring text beg end)
                (setq found t)
                (number-to-string (+ n (string-to-number (substring text beg end)))))
              out)
        (setq pos end)))
    (unless found (user-error "No number there"))
    (apply #'concat (nreverse (cons (substring text pos) out)))))

(defun tome--shuffle (list)
  (let ((v (vconcat list)))
    (cl-loop for i from (1- (length v)) downto 1
             do (cl-rotatef (aref v i) (aref v (random (1+ i)))))
    (append v nil)))

(defun tome--permute (sources action)
  "Arrange (sort), shuffle or reverse, as ACTION says, the texts of SOURCES in
buffer order, or the lines of a single one.  Return markers around each."
  (if (cdr sources)
      (let* ((ordered (sort (copy-sequence sources)
                            (lambda (a b)
                              (let ((ba (buffer-name (cursorfree-buffer a))) (bb (buffer-name (cursorfree-buffer b))))
                                (if (equal ba bb) (< (car (tome--region a)) (car (tome--region b)))
                                  (string< ba bb))))))
             (texts (mapcar #'cursorfree-get ordered)))
        (cl-mapcar (lambda (s text) (with-current-buffer (cursorfree-buffer s) (tome--replace (tome--region s) text)))
                   ordered (pcase action
                             ('arrange (sort texts #'string<))
                             ('reverse (reverse texts))
                             (_ (tome--shuffle texts)))))
    (tome--each sources
                   (lambda (r)
                     (let ((lines (tome--line-span r)))
                       (pcase action
                         ('arrange (sort-lines nil (car lines) (cdr lines)))
                         ('reverse (reverse-region (car lines) (cdr lines)))
                         (_ (tome--replace lines (string-join (tome--shuffle
                                                                  (split-string (buffer-substring
                                                                                 (car lines) (cdr lines))
                                                                                "\n"))
                                                                 "\n"))))
                       lines)))))

(defun tome--drag (r up)
  "Move the lines region R touches one line UP or down, by moving the
line next to them, so markers in them stay.  Point moves with them if
it is on them.  Return markers around them."
  (let* ((lines (tome--line-span r))
         (beg (marker-position (car lines)))
         (end (marker-position (cdr lines)))
         (pt (point))
         (start
          (if up
              (let ((above (save-excursion (goto-char beg) (forward-line -1) (point))))
                (when (= above beg) (user-error "Nothing above to drag past"))
                (let ((line (buffer-substring above (1- beg))))
                  (delete-region above beg)
                  (goto-char (- end (- beg above)))
                  (insert "\n" line)
                  above))
            (when (= end (point-max)) (user-error "Nothing below to drag past"))
            (let ((line (buffer-substring (1+ end) (save-excursion (goto-char (1+ end)) (line-end-position)))))
              (delete-region end (+ end 1 (length line)))
              (goto-char beg)
              (insert-before-markers line "\n")
              (+ beg (length line) 1)))))
    (goto-char (if (<= beg pt end) (+ start (- pt beg)) pt))
    (cons (copy-marker start) (copy-marker (+ start (- end beg)) t))))

;;;; Emacs commands at a target

(defun tome--call-at (command sources &optional stay edits)
  "From the command loop, select each of SOURCES in turn and call COMMAND
interactively there, with the prefix argument typed before the voice
command; then put the cursor back, or with STAY leave it and push the
mark where it was.  With EDITS, what COMMAND changes is one voice
command for \"scratch that\"."
  (let ((regions (mapcar #'tome--region sources))
        (arg current-prefix-arg))
    (incant-loop-call
     (lambda ()
       (funcall
        (if edits #'incant--record-changes #'funcall)
        (lambda ()
          (let ((window (selected-window))
                (pt (point-marker))
                (mk (and (mark t) (copy-marker (mark t))))
                (active (region-active-p)))
            (pcase-dolist (`(,beg . ,end) regions)
              (tome--focus (marker-buffer beg))
              (goto-char beg)
              (if (= beg end) (deactivate-mark) (push-mark end t t))
              (let ((current-prefix-arg arg))
                (incant-loop-interactively command)))
            (if stay
                (with-current-buffer (marker-buffer pt)
                  (deactivate-mark)
                  (push-mark pt t))
              (when (window-live-p window) (select-window window))
              (with-current-buffer (marker-buffer pt)
                (goto-char pt)
                (when mk (set-marker (mark-marker) mk))
                (if active (activate-mark) (deactivate-mark)))))))))))

(defun tome--register-command-actions (table entries)
  "Register ENTRIES, as `tome-custom-actions' describes them, for TABLE."
  (incant--register-table table 'incant--actions (mapcar (lambda (e) (append e '(:direct t))) entries)
                           (lambda (command options)
                             (lambda (sources &rest _)
                               (tome--call-at command sources (plist-get options :stay) (plist-get options :edits))))
                           "Call `%s' at the targets."))

(defun tome-define-actions (table entries &rest options)
  "Make each of ENTRIES, as `tome-custom-actions' describes them, an
action that calls an Emacs command at its targets.  They replace what
TABLE, a symbol, defined before.  With :when CONDITION they are heard
only while CONDITION holds, as for `incant-define-commands'."
  (tome--register-command-actions table entries)
  (setf (alist-get table incant--action-conditions) (plist-get options :when))
  (incant--update-slots))

(defcustom tome-custom-actions nil
  "Actions that call an Emacs command at a target, as Cursorless's custom
actions: entries (SPOKEN COMMAND . OPTIONS).  \"SPOKEN <target>\"
selects the target, calls COMMAND interactively and puts the cursor
back.  The option :stay t leaves the cursor at the target, :check FN
refuses when FN of the targets gives a reason, and :edits t makes what
the command changes one voice command for \"scratch that\".  SPOKEN must not
already mean something.  For example, (\"push down\" xref-find-references)
or (\"visit\" xref-find-definitions :stay t)."
  :type '(alist :key-type (string :tag "Spoken")
                :value-type (cons (function :tag "Command") (plist :tag "Options")))
  :group 'incant
  :initialize #'custom-initialize-reset
  :set (lambda (symbol value)
         (set-default symbol value)
         (tome-define-actions 'custom-actions value)))

;;;; View

(defun tome--scroll-to (sources line)
  "Scroll the window showing the first of SOURCES so that it starts at
screen LINE, as `recenter' counts."
  (let* ((beg (car (tome--region (car sources))))
         (buffer (marker-buffer beg)))
    (with-selected-window (or (get-buffer-window buffer) (progn (tome--focus buffer) (selected-window)))
      (save-excursion (goto-char beg) (recenter line)))))

(tome-define-action "crown" (sources)
  "Scroll the target to the top of its window."
  :direct t
  (tome--scroll-to sources 0))

(tome-define-action "center" (sources)
  "Scroll the target to the middle of its window."
  :direct t
  (tome--scroll-to sources nil))

(tome-define-action "bottom" (sources)
  "Scroll the target to the bottom of its window."
  :direct t
  (tome--scroll-to sources -1))

(tome-define-action "collapse" (sources)
  "Hide the targets' lines after their first, with an ellipsis."
  :cursorless '("collapse, unfold" "the editor's code folding" "hide the target's lines after its first, wherever it is; \"unfold\" shows the folds on the target's lines")
  :direct t
  (let ((folds (seq-keep (lambda (s)
                           (pcase-let ((`(,beg . ,end) (tome--region s)))
                             (with-current-buffer (marker-buffer beg)
                               (save-excursion
                                 (goto-char beg)
                                 (let ((eol (line-end-position)))
                                   (when (< eol end) (list (current-buffer) eol end)))))))
                         sources)))
    (unless folds (user-error "nothing to collapse on one line"))
    (pcase-dolist (`(,buffer ,beg ,end) folds)
      (with-current-buffer buffer
        (add-to-invisibility-spec '(tome-fold . t))
        (let ((ov (make-overlay beg end nil t)))
          (overlay-put ov 'tome-fold t)
          (overlay-put ov 'invisible 'tome-fold)
          (overlay-put ov 'evaporate t)
          (overlay-put ov 'isearch-open-invisible #'delete-overlay))))))

(tome-define-action "unfold" (sources)
  "Show the folds on the targets' lines."
  :direct t
  (dolist (s sources)
    (pcase-let ((`(,beg . ,end) (tome--region s)))
      (with-current-buffer (marker-buffer beg)
        (let ((from (save-excursion (goto-char beg) (line-beginning-position)))
              (to (save-excursion (goto-char end) (min (point-max) (1+ (line-end-position))))))
          (dolist (ov (overlays-in from to))
            (when (overlay-get ov 'tome-fold) (delete-overlay ov))))))))

(tome-define-action "flash" (sources)
  "Highlight the targets for a second."
  :direct t
  (let ((overlays (tome--highlight (mapcar #'tome--region sources) 'tome-flash)))
    (run-at-time 1 nil #'mapc #'delete-overlay overlays)))

(defface tome-highlight '((t :inherit highlight)) "Targets \"highlight\" marked." :group 'tome)

(defvar tome--highlights nil
  "Overlays of the last \"highlight\".")

(tome-define-action "highlight" (sources)
  "Highlight the targets until the next \"highlight\"; highlighting the
same targets again clears them."
  :cursorless '(nil "" "stays until the next \"highlight\"; highlighting the same targets again clears it")
  :direct t
  (let ((same (equal (mapcar (lambda (s) (pcase-let ((`(,beg . ,end) (tome--region s)))
                                           (list (marker-buffer beg) (marker-position beg) (marker-position end))))
                             sources)
                     (mapcar (lambda (ov) (list (overlay-buffer ov) (overlay-start ov) (overlay-end ov)))
                             tome--highlights))))
    (mapc #'delete-overlay tome--highlights)
    (setq tome--highlights (unless same (tome--highlight (mapcar #'tome--region sources) 'tome-highlight)))))

(defun tome-follow ()
  "Open what is at point: a button, an Org link, a URL or a file name,
or else the definition of the symbol."
  (interactive)
  (require 'ffap)
  (cond ((button-at (point)) (push-button))
        ((derived-mode-p 'org-mode) (org-open-at-point))
        ((thing-at-point 'url) (browse-url (thing-at-point 'url)))
        ((ffap-file-at-point) (find-file (ffap-file-at-point)))
        (t (call-interactively #'xref-find-definitions))))

(tome-define-action "scout" (sources)
  "Search the buffer for the target's text from the cursor, with isearch."
  :cursorless '("scout, scout all" "the editor's find in file and find in files" "isearch from the cursor; the project with `project-find-regexp`")
  :direct t :needs-content t
  (let ((text (cursorfree-get (car sources))))
    (incant-loop-call (lambda () (isearch-forward nil t) (isearch-yank-string text)))))

(tome-define-action "scout all" (sources)
  "Search the project for the target's text."
  :direct t :needs-content t
  (let ((text (cursorfree-get (car sources))))
    (incant-loop-call (lambda () (project-find-regexp (regexp-quote text))))))

;;;; Language server

(defun tome--eglot-check (command)
  "A check refusing COMMAND where eglot manages no buffer of the targets,
unless another command is remapped in its place there, as lsp-mode's."
  (lambda (targets)
    (unless (seq-every-p (lambda (tg)
                           (with-current-buffer (cursorfree-buffer tg)
                             (or (and (fboundp 'eglot-managed-p) (eglot-managed-p))
                                 (command-remapping command))))
                         targets)
      "needs a language server (eglot)")))

(defun tome-hover ()
  "Show the documentation of the symbol at point in its own buffer."
  (interactive)
  (eldoc-print-current-symbol-info t)
  (eldoc-doc-buffer t))

(defun tome-tidy-region (beg end)
  "Indent the region in code, or fill it in prose."
  (interactive "r")
  (if (derived-mode-p 'prog-mode) (indent-region beg end) (fill-region beg end)))

(defun tome-fuse-region (beg end)
  "Remove the whitespace in the region."
  (interactive "r")
  (save-excursion
    (goto-char beg)
    (let ((end (copy-marker end)))
      (while (re-search-forward "[[:space:]\n]+" end t)
        (replace-match "")))))

(defconst tome--command-actions
  `(("follow" tome-follow :stay t
     :cursorless (nil "opens the link" "also buttons, Org links and file names, and otherwise goes to the definition"))
    ("define" xref-find-definitions :stay t)
    ("reference" xref-find-references :stay t)
    ("hover" tome-hover :stay t :cursorless (nil "a popup" "eldoc's documentation buffer"))
    ("type deaf" eglot-find-typeDefinition :stay t :check ,(tome--eglot-check 'eglot-find-typeDefinition)
     :cursorless ("type deaf, relabel, quick fix, extract" "the editor's language server" "need eglot"))
    ("relabel" eglot-rename :edits t :check ,(tome--eglot-check 'eglot-rename))
    ("quick fix" eglot-code-action-quickfix :edits t :check ,(tome--eglot-check 'eglot-code-action-quickfix))
    ("extract" eglot-code-action-extract :edits t :check ,(tome--eglot-check 'eglot-code-action-extract))
    ("narrow" narrow-to-region)
    ("tidy" tome-tidy-region :edits t)
    ("fuse" tome-fuse-region :edits t)
    ("break point" tome-break-point
     :cursorless (nil "toggles a breakpoint" "sets one, with gud or edebug; \"clear break point\" removes it"))
    ("clear break point" tome-clear-break-point))
  "The actions that call an Emacs command at the targets, as entries of
`tome-custom-actions'.")

(tome--register-command-actions 'command-actions tome--command-actions)

(provide 'tome-edits)
;;; tome-edits.el ends here
