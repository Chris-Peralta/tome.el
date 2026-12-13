;;; tome-scopes.el --- Spoken scopes -*- lexical-binding: t -*-

;; SPDX-License-Identifier: AGPL-3.0-or-later

;;; Commentary:

;; A scope names a kind of region: prose ones (char, token, line,
;; sentence, paired delimiters...) work anywhere, code ones use
;; tree-sitter when the buffer has a parser, with syntax-table fallbacks
;; for some.  Each scope is one `tome-define-scope': a containing
;; instance around a region, a list of instances in a region, and an
;; iteration region, where "every" and ordinals look for instances when
;; the target does not bound them.  Targets carry the scope that made
;; them in their properties, so that deleting or "inside" can use it.

;;; Code:

(require 'cl-lib)
(require 'thingatpt)
(require 'treesit)
(require 'cursorfree-core)
(require 'incant-grammar)
(require 'tome-vocabulary)
(require 'tome-languages)
(require 'tome-markup)

(defconst tome-scopes--instance-limit 5000
  "Most instances listed in one region, so a huge buffer cannot stall.")

;;;; Registry

(defvar tome-scopes--defined (make-hash-table :test #'equal)
  "Each scope's properties, by name.")

(defun tome-define-scope (names &rest props)
  "Define the scope NAMES, a name or a list of names, by PROPS.
Each function is called with the scope's name, then:
:containing  BEG END: the region of the instance around them, or nil.
:instances   REGION: the instances inside it, in order.  By default,
             found by stepping through REGION with :containing, over
             :skip characters (blanks by default) between them.
:iteration   POS: where \"every\" and ordinals look around POS, by
             default the buffer.
:removal     REGION, markers: what deleting the instance removes, by
             default REGION.
:separation is what goes between neighbors brought before or after:
`line', `paragraph', `list' or `none', by default a space.
:plural is the word for several instances, as in \"every\" and counts.
A name the vocabulary has no word for is a word of its own; one that
is a word, but not a scope's, is refused unless :unspoken."
  (let ((names (ensure-list names))
        (plural (plist-get props :plural)))
    (unless (plist-get props :unspoken)
      (dolist (name names)
        (when-let* ((slots (incant-grammar-word-slots name)))
          (unless (or (memq 'scope slots) (memq 'codescope slots))
            (user-error "\"%s\" already means something else" name)))))
    (when (and plural (incant-grammar-word-slots plural))
      (user-error "\"%s\" already means something else" plural))
    (dolist (name names)
      (puthash name props tome-scopes--defined))))

(defun tome-scopes-custom-words ()
  "The defined scopes the vocabulary has no word for."
  (let (words)
    (maphash (lambda (name props)
               (unless (or (plist-get props :unspoken) (incant-grammar-word-slots name)) (push name words)))
             tome-scopes--defined)
    (sort words #'string<)))

(defun tome-scopes-custom-plurals ()
  "The plural words of the scopes of `tome-scopes-custom-words'."
  (seq-keep (lambda (name) (tome-scopes--prop name :plural)) (tome-scopes-custom-words)))

(defun tome-scopes--plural-scope (plural)
  "The scope of `tome-scopes-custom-words' whose plural is PLURAL."
  (seq-find (lambda (name) (equal (tome-scopes--prop name :plural) plural)) (tome-scopes-custom-words)))

(defun tome-scopes-defined-p (scope)
  (and (gethash scope tome-scopes--defined) t))

(defun tome-scopes--prop (scope prop)
  (plist-get (gethash scope tome-scopes--defined) prop))

;;;; Targets

(defun tome-scopes-target (region &rest props)
  "Cursorfree target on REGION in this buffer, with PROPS as properties.
PROPS may hold :scope, which also sets how neighbors brought before or
after are separated, :explicit for a target whose bounds came from a
modifier, and :just for one deleted and joined without inference."
  (let ((between (cond ((plist-get props :just) "")
                       ((eq (tome-scopes--prop (plist-get props :scope) :separation) 'line)
                        (tome-scopes-separator (plist-get props :scope) region))
                       (t (tome-scopes--plain-separator (plist-get props :scope))))))
    (cursorfree-make-target region
                            :deletion-region (when (plist-get props :just) region)
                            :pre-insertion-string between :post-insertion-string between
                            :properties props)))

(defun tome-scopes--plain-separator (scope)
  (pcase (tome-scopes--prop scope :separation)
    ('line "\n")
    ('paragraph "\n\n")
    ('list ", ")
    ('none "")
    (_ " ")))

(defun tome-scopes-separator (scope region)
  "What goes between the instance of SCOPE at REGION and a neighbor beside
it.  New lines keep the instance's indentation, and in code so do blank
lines."
  (let ((indent (save-excursion (goto-char (car region)) (make-string (current-indentation) ?\s))))
    (pcase (tome-scopes--prop scope :separation)
      ('line (concat "\n" indent))
      ('paragraph (concat "\n\n" (and (tome-scopes--code-p (car region)) indent)))
      ('list (tome-scopes--list-separator scope region))
      (_ (tome-scopes--plain-separator scope)))))

(defun tome-scopes-with-separator (target)
  "TARGET, a scope's instance, with the separator its neighbors get, or
TARGET itself."
  (let ((scope (and (cursorfree-region-p target) (tome-scopes-prop target :scope))))
    (if (or (not scope) (tome-scopes-prop target :just)
            (not (memq (tome-scopes--prop scope :separation) '(paragraph list))))
        target
      (let ((between (with-current-buffer (marker-buffer (car (cursorfree-region-content-region target)))
                       (tome-scopes-separator scope (cursorfree-region-content-region target))))
            (copy (copy-cursorfree-region target)))
        (setf (cursorfree-region-pre-insertion-string copy) between
              (cursorfree-region-post-insertion-string copy) between)
        copy))))

(defun tome-scopes--code-p (pos)
  "Whether POS is in code: a code block, a forced language or a code mode."
  (or tome-language (tome-languages-block-at pos) (derived-mode-p 'prog-mode)))

(defun tome-scopes--lisp-p (pos)
  "Whether the code at POS is Lisp."
  (if-let* ((name (tome-languages-name pos))
            (mode (tome-languages-mode name)))
      (provided-mode-derived-p mode 'lisp-data-mode)
    (derived-mode-p 'lisp-data-mode)))

(defun tome-scopes--list-separator (scope region)
  "A comma and a space in a list on one line, or a comma and a new line
indented to the instance in one that spans lines.  Lisp lists separate
with the space or new line alone."
  (save-excursion
    (let* ((list (ignore-errors (tome-scopes--iteration scope (car region))))
           (lines (and list (goto-char (car list)) (search-forward "\n" (cdr list) t)))
           (comma (if (tome-scopes--lisp-p (car region)) "" ",")))
      (if lines
          (concat comma "\n" (progn (goto-char (car region)) (make-string (current-column) ?\s)))
        (concat comma " ")))))

(defun tome-scopes-prop (target prop)
  (plist-get (cursorfree-region-properties target) prop))

(defun tome-scopes-region (target)
  "TARGET's content region as positions (BEG . END)."
  (let ((r (cursorfree-region-content-region target)))
    (cons (marker-position (car r)) (marker-position (cdr r)))))

;;;; Prose scopes

(defun tome-scopes--symbol-char-p (c)
  (and c (memq (char-syntax c) '(?w ?_))))

(defun tome-scopes--token (pos)
  "The word or symbol at POS, or the single character there.  Between
tokens, the one before POS wins, then the one after."
  (save-excursion
    (goto-char pos)
    (cond
     ((tome-scopes--symbol-char-p (char-after))
      (cons (progn (skip-syntax-backward "w_") (point)) (progn (skip-syntax-forward "w_") (point))))
     ((tome-scopes--symbol-char-p (char-before))
      (cons (progn (skip-syntax-backward "w_") (point)) pos))
     ((and (char-after) (not (memq (char-after) '(?\s ?\t ?\n))))
      (cons pos (1+ pos)))
     ((and (char-before) (not (memq (char-before) '(?\s ?\t ?\n))))
      (cons (1- pos) pos))
     ((progn (skip-chars-forward " \t\n") (not (eobp)))
      (tome-scopes--token (point))))))

(defun tome-scopes--subwords (token)
  "Regions of the camelCase, snake_case and digit parts of TOKEN."
  (let ((case-fold-search nil) out)
    (save-excursion
      (goto-char (car token))
      (while (< (point) (cdr token))
        (let ((start (point)))
          (cond
           ((looking-at "[[:upper:]][[:lower:]]+\\|[[:lower:]]+\\|[[:digit:]]+")
            (goto-char (min (match-end 0) (cdr token))))
           ((looking-at "[[:upper:]]+")
            (goto-char (min (match-end 0) (cdr token)))
            (when (and (> (- (point) start) 1) (looking-at "[[:lower:]]")) (backward-char)))
           (t (forward-char) (setq start nil)))
          (when start (push (cons start (point)) out)))))
    (nreverse out)))

(defun tome-scopes--sub (pos)
  (when-let* ((token (tome-scopes--token pos))
              (subs (tome-scopes--subwords token)))
    (or (seq-find (lambda (s) (and (<= (car s) pos) (< pos (cdr s)))) subs)
        (seq-find (lambda (s) (= (cdr s) pos)) subs)
        (car subs))))

(defun tome-scopes--char (pos)
  (cond ((< pos (point-max)) (cons pos (1+ pos)))
        ((> pos (point-min)) (cons (1- pos) pos))))

(defun tome-scopes--sentence (pos)
  (let ((sentence-end-double-space nil))
    (tome-scopes--sentence-1 pos)))

(defun tome-scopes--sentence-1 (pos)
  (save-excursion
    (goto-char pos)
    (let ((end (progn (forward-sentence) (point))))
      (cons (progn (backward-sentence) (point)) end))))

(defun tome-scopes--paint (pos)
  (save-excursion
    (goto-char pos)
    (when (and (looking-at "[ \t\n]") (not (looking-back "[^ \t\n]" (1- (point)))))
      (skip-chars-forward " \t\n"))
    (cons (progn (skip-chars-backward "^ \t\n") (point)) (progn (skip-chars-forward "^ \t\n") (point)))))

(defun tome-scopes--thing (thing)
  "The instance of THING at a position, as `bounds-of-thing-at-point'
finds it."
  (lambda (pos) (save-excursion (goto-char pos) (bounds-of-thing-at-point thing))))

(defun tome-scopes--full-line (beg end)
  (save-excursion
    (cons (progn (goto-char beg) (line-beginning-position))
          (progn (goto-char (if (and (> end beg) (save-excursion (goto-char end) (bolp))) (1- end) end))
                 (line-end-position)))))

(defun tome-scopes--trim (region)
  (save-excursion
    (let ((end (progn (goto-char (cdr region)) (skip-chars-backward " \t\n" (car region)) (point))))
      (cons (progn (goto-char (car region)) (skip-chars-forward " \t\n" end) (point)) end))))

(defun tome-scopes--bounded (scope beg end)
  "The SCOPE around BEG to END, cut to the inside of the smallest pair
around them, as Cursorless's short block and short paint."
  (when-let* ((r (tome-scopes-containing scope beg end)))
    (if-let* ((pair (tome-scopes--pair "pair" beg end))
              (inside (tome-scopes-interior pair))
              ((or (< (car r) (car inside)) (> (cdr r) (cdr inside)))))
        (tome-scopes--trim (cons (max (car r) (car inside)) (min (cdr r) (cdr inside))))
      r)))

(defun tome-scopes--occurrences (text region)
  "Regions of TEXT in REGION, as whole symbols when TEXT starts and ends
with symbol characters."
  (let ((re (if (string-match-p "\\`\\(\\sw\\|\\s_\\).*\\(\\sw\\|\\s_\\)\\'" text)
                (concat "\\_<" (regexp-quote text) "\\_>")
              (regexp-quote text)))
        (case-fold-search nil)
        out)
    (unless (string-empty-p text)
      (save-excursion
        (goto-char (car region))
        (while (and (re-search-forward re (cdr region) t)
                    (< (length out) tome-scopes--instance-limit))
          (push (cons (match-beginning 0) (match-end 0)) out))))
    (nreverse out)))

(defun tome-scopes--cursorfree (fn region)
  "REGION widened by cursorfree's FN, such as `cursorfree-line'."
  (tome-scopes-region (funcall fn (cursorfree-make-target region))))

;;;; Paired delimiters

(defconst tome-scopes--delimiters
  '(("round" ?\( ?\)) ("box" ?\[ ?\]) ("curly" ?{ ?}) ("diamond" ?< ?>)
    ("quad" ?\" ?\") ("twin" ?' ?') ("skis" ?` ?`))
  "Paired delimiter scopes: name, opening and closing character.")

(defconst tome-scopes--escaped-delimiters
  '(("escaped round" "\\(" "\\)") ("escaped box" "\\[" "\\]")
    ("escaped quad" "\\\"" "\\\"") ("escaped twin" "\\'" "\\'"))
  "Escaped delimiter scopes: name, opening and closing string.  \"pair\"
does not include them.")

(defun tome-scopes-delimiters (scope)
  "The opening and closing strings (OPEN . CLOSE) of delimiter SCOPE."
  (if-let* ((plain (assoc scope tome-scopes--delimiters)))
      (cons (string (nth 1 plain)) (string (nth 2 plain)))
    (let ((escaped (assoc scope tome-scopes--escaped-delimiters)))
      (cons (nth 1 escaped) (nth 2 escaped)))))

(defun tome-scopes-line-p (scope)
  "Whether SCOPE is a line, which may be empty."
  (member scope '("line" "full line")))

(defun tome-scopes-delimited-p (scope)
  "Whether SCOPE is a pair of delimiters or a string."
  (or (member scope '("pair" "string"))
      (assoc scope tome-scopes--delimiters)
      (assoc scope tome-scopes--escaped-delimiters)))

(defconst tome-scopes--scan-limit 100000
  "Characters scanned around a target for its delimiters.")

(defun tome-scopes--match-forward (open close from)
  "Position after the CLOSE matching the OPEN at FROM, or nil."
  (save-excursion
    (goto-char (1+ from))
    (let ((depth 0) (limit (min (point-max) (+ from tome-scopes--scan-limit))) found)
      (while (and (not found) (< (point) limit))
        (let ((c (char-after)))
          (cond ((eq c close) (if (= depth 0) (setq found (1+ (point))) (setq depth (1- depth))))
                ((eq c open) (setq depth (1+ depth)))))
        (forward-char))
      found)))

(defun tome-scopes--bracket (open close beg end)
  "Smallest OPEN...CLOSE pair containing BEG to END, as (START . END)."
  (save-excursion
    (let ((pos (if (eq (char-after beg) open) beg (1- beg)))
          (limit (max (point-min) (- beg tome-scopes--scan-limit)))
          (depth 0) found)
      (while (and (not found) (>= pos limit))
        (let ((c (char-after pos)))
          (cond ((and (eq c close) (< pos beg)) (setq depth (1+ depth)))
                ((eq c open)
                 (if (> depth 0)
                     (setq depth (1- depth))
                   (let ((close-end (tome-scopes--match-forward open close pos)))
                     (when (and close-end (>= close-end end))
                       (setq found (cons pos close-end)))))))
          (setq pos (1- pos))))
      found)))

(defun tome-scopes--escaped-bracket (open close beg end)
  "Smallest OPEN...CLOSE pair of strings containing BEG to END."
  (save-excursion
    (let ((re (regexp-opt (list open close)))
          (limit (max (point-min) (- beg tome-scopes--scan-limit)))
          (depth 0) found)
      (goto-char beg)
      (when (looking-at (regexp-quote open)) (goto-char (match-end 0)))
      (while (and (not found) (re-search-backward re limit t))
        (cond ((equal (match-string 0) close) (setq depth (1+ depth)))
              ((> depth 0) (setq depth (1- depth)))
              (t (let ((close-end (tome-scopes--escaped-match-forward re close (match-end 0))))
                   (when (and close-end (>= close-end end))
                     (setq found (cons (point) close-end)))))))
      found)))

(defun tome-scopes--escaped-match-forward (re close from)
  "Position after the CLOSE matching an opening string that ends at FROM,
or nil."
  (save-excursion
    (goto-char from)
    (let ((limit (min (point-max) (+ from tome-scopes--scan-limit))) (depth 0) found)
      (while (and (not found) (re-search-forward re limit t))
        (cond ((not (equal (match-string 0) close)) (setq depth (1+ depth)))
              ((> depth 0) (setq depth (1- depth)))
              (t (setq found (point)))))
      found)))

(defun tome-scopes--quotes (quote beg end)
  "Smallest QUOTE...QUOTE pair containing BEG to END, on BEG's line.
QUOTE is a string.  Quotes on the line pair up from its start, and three
of a one-character QUOTE in a row are one delimiter, as in Python."
  (save-excursion
    (goto-char beg)
    (let ((line-end (line-end-position)) (pos (line-beginning-position)) found)
      (while (and (not found) (< pos line-end))
        (let ((open (save-excursion (goto-char pos) (search-forward quote line-end t))))
          (if (null open) (setq pos line-end)
            (let* ((triple (and (= (length quote) 1)
                                (equal (buffer-substring-no-properties open (min line-end (+ open 2)))
                                       (concat quote quote))))
                   (q (if triple (concat quote quote quote) quote))
                   (open (if triple (+ open 2) open))
                   (close (save-excursion (goto-char open) (search-forward q line-end t))))
              (if (null close) (setq pos line-end)
                (when (and (<= (- open (length q)) beg) (>= close end))
                  (setq found (cons (- open (length q)) close)))
                (setq pos close))))))
      found)))

(defun tome-scopes--pair (kind beg end)
  "Smallest pair of KIND (a delimiter name or \"pair\" for any)
containing BEG to END."
  (if-let* ((escaped (assoc kind tome-scopes--escaped-delimiters)))
      (pcase-let ((`(,_ ,open ,close) escaped))
        (if (equal open close)
            (tome-scopes--quotes open beg end)
          (tome-scopes--escaped-bracket open close beg end)))
    (let ((pairs (delq nil
                       (mapcar (pcase-lambda (`(,name ,open ,close))
                                 (when (member kind (list name "pair"))
                                   (if (eq open close)
                                       (tome-scopes--quotes (string open) beg end)
                                     (tome-scopes--bracket open close beg end))))
                               tome-scopes--delimiters))))
      (car (sort pairs (lambda (a b) (< (- (cdr a) (car a)) (- (cdr b) (car b)))))))))

(defun tome-scopes-char-pair (char beg end)
  "Smallest pair delimited by CHAR containing BEG to END: a bracket and
its partner, or two of CHAR on BEG's line."
  (if-let* ((pair (seq-find (lambda (d) (and (memq char (cdr d)) (not (eq (nth 1 d) (nth 2 d)))))
                            tome-scopes--delimiters)))
      (tome-scopes--bracket (nth 1 pair) (nth 2 pair) beg end)
    (tome-scopes--quotes (string char) beg end)))

(defun tome-scopes--pair-instances (kind beg end)
  "Outermost pairs of KIND inside BEG to END."
  (let ((opens (if-let* ((escaped (assoc kind tome-scopes--escaped-delimiters)))
                    (list (nth 1 escaped))
                  (mapcan (pcase-lambda (`(,name ,open ,_))
                            (when (member kind (list name "pair")) (list (string open))))
                          tome-scopes--delimiters)))
        out)
    (save-excursion
      (goto-char beg)
      (while (re-search-forward (regexp-opt opens) end t)
        (let* ((open-beg (match-beginning 0)) (open-end (match-end 0))
               (pair (tome-scopes--pair kind open-beg open-end)))
          (if (and pair (= (car pair) open-beg) (<= (cdr pair) end))
              (progn (push pair out) (goto-char (cdr pair)))
            (goto-char open-end)))))
    (nreverse out)))

(defun tome-scopes-interior (region)
  "The inside of the pair or string REGION, without its delimiters."
  (save-excursion
    (goto-char (car region))
    (if (looking-at "[[:alpha:]]*\\(\"\"\"\\|'''\\|\\\\?[\"'`([{<]\\)")
        (let ((open (match-string 1)) (start (match-end 0)))
          (cons start (max start (- (cdr region) (length open)))))
      (cons (1+ (car region)) (max (1+ (car region)) (1- (cdr region)))))))

;;;; Code scopes

(defconst tome-scopes--markup-parsers '(markdown markdown-inline)
  "Tree-sitter languages that parse prose, whose code blocks are found
as in Org instead.")

(defun tome-scopes--treesit-p ()
  "Whether a parser for code runs in this buffer."
  (and (fboundp 'treesit-parser-list)
       (seq-some (lambda (p) (not (memq (treesit-parser-language p) tome-scopes--markup-parsers)))
                 (treesit-parser-list))))

(defconst tome-scopes--argument-parents
  "\\`\\(argument_list\\|arguments\\|formal_parameters\\|parameters\\|parameter_list\\|call_arguments\\|lambda_parameters\\)\\'"
  "Tree-sitter node types whose children are arguments or parameters.")

(defconst tome-scopes--collection-types
  "\\`\\(list\\|array\\|array_expression\\|list_literal\\|array_literal\\|tuple\\|set\\|dictionary\\|object\\|hash\\|map\\|map_literal\\|table_constructor\\|literal_value\\)\\'")

(defconst tome-scopes--node-types
  `(("statement" . "\\(statement\\|declaration\\)\\'")
    ("class" . "\\`\\(class\\|class_definition\\|class_declaration\\|class_specifier\\|struct_specifier\\|struct_item\\|interface_declaration\\|enum_declaration\\|enum_item\\|impl_item\\|trait_item\\|object_declaration\\|module\\)\\'")
    ("call" . "\\`\\(call\\|call_expression\\|function_call\\|method_invocation\\|invocation_expression\\|method_call\\|function_call_expression\\|macro_invocation\\)\\'")
    ("comment" . "comment\\'")
    ("string" . "\\`\\(string\\|string_literal\\|interpreted_string_literal\\|raw_string_literal\\|template_string\\|char_literal\\)\\'")
    ("lambda" . "\\`\\(lambda\\|lambda_expression\\|arrow_function\\|function_expression\\|closure_expression\\|anonymous_function\\|func_literal\\)\\'")
    ("list" . "\\`\\(list\\|array\\|array_expression\\|list_literal\\|array_literal\\|tuple\\)\\'")
    ("map" . "\\`\\(dictionary\\|object\\|hash\\|map\\|map_literal\\|table_constructor\\)\\'")
    ("type" . "\\(\\`\\|_\\)type\\(_identifier\\|_annotation\\)?\\'")
    ("identifier" . "identifier\\'")
    ("if state" . "\\`if_\\(statement\\|expression\\)\\'")
    ("regex" . "\\`\\(regex\\|regex_literal\\|regular_expression\\)\\'")
    ("unit" . "\\`unit\\'")
    ("selector" . "\\`selectors\\'")
    ("attribute" . "\\`\\(attribute\\|jsx_attribute\\|attribute_item\\)\\'"))
  "Tree-sitter node types of the code scopes that are whole nodes, in any
language.")

(defconst tome-scopes--things '(("comment" . comment) ("string" . string))
  "Code scopes that are things of `treesit-thing-settings', in languages
that define them.")

(defcustom tome-scopes-node-types nil
  "Tree-sitter nodes of code scopes per language, ahead of the shipped ones.
Each entry is (LANGUAGE (SCOPE . THING)...): LANGUAGE a tree-sitter
language such as `python', SCOPE a code scope such as \"class\", and
THING what `treesit-node-match-p' takes: a regexp for the node type, a
predicate on nodes, or a thing of `treesit-thing-settings'."
  :type '(alist :key-type symbol :value-type (alist :key-type string :value-type sexp))
  :group 'tome)

(defun tome-scopes--language-thing (scope language)
  (let ((thing (alist-get scope (alist-get language tome-scopes-node-types) nil nil #'equal)))
    ;; Emacs 30 defines no `defun' thing: its defuns are the mode's regexp.
    (if (and (eq thing 'defun) treesit-defun-type-regexp (not (treesit-thing-defined-p 'defun language)))
        (if (consp treesit-defun-type-regexp) (car treesit-defun-type-regexp) treesit-defun-type-regexp)
      thing)))

(defun tome-scopes--languages ()
  (delete-dups (mapcar #'treesit-parser-language (treesit-parser-list))))

(defun tome-scopes--configured-p (scope)
  "Whether a language parsed here has a `tome-scopes-node-types'
entry for SCOPE."
  (seq-some (lambda (l) (tome-scopes--language-thing scope l)) (tome-scopes--languages)))

(defconst tome-scopes--fields
  '(("key" . ("key")) ("value" . ("value" "right")) ("name" . ("name" "left"))
    ("condition" . ("condition")))
  "Code scopes that are the named field of an enclosing node.")

(defconst tome-scopes--clause-types
  "\\`\\(elif_clause\\|else_clause\\|except_clause\\|finally_clause\\|case_clause\\|switch_case\\|switch_default\\|catch_clause\\|match_arm\\|expression_case\\|type_case\\|default_case\\|communication_case\\)\\'"
  "Tree-sitter node types that are one branch of a conditional.")

(defconst tome-scopes--branching-types
  "\\`\\(if_statement\\|if_expression\\|try_statement\\|switch_statement\\|switch_expression\\|match_statement\\|match_expression\\|expression_switch_statement\\|type_switch_statement\\|select_statement\\)\\'"
  "Tree-sitter node types made of branches.")

(defun tome-scopes--part-finder (scope)
  "Function from a node to its child that is its SCOPE, such as a
function's name, or nil."
  (if (equal scope "params")
      (let ((owners (delq nil (mapcar #'tome-scopes--node-predicate '("call" "funk" "lambda")))))
        (lambda (node)
          (and (seq-some (lambda (p) (funcall p node)) owners)
               (seq-find (lambda (c) (string-match-p tome-scopes--argument-parents (treesit-node-type c)))
                         (treesit-node-children node t)))))
    (let ((owner (tome-scopes--node-predicate (pcase scope ("funk name" "funk") ("class name" "class") ("invoke" "call"))))
          (field (if (equal scope "invoke") "function" "name")))
      (lambda (node) (and owner (funcall owner node) (treesit-node-child-by-field-name node field))))))

(defun tome-scopes--part-containing (scope beg end)
  "The SCOPE part of the nearest node around BEG to END that has one."
  (let ((part (tome-scopes--part-finder scope)) (node (treesit-node-on beg (max beg end))) found)
    (while (and node (not found))
      (setq found (funcall part node)
            node (treesit-node-parent node)))
    (when found (tome-scopes--node-region found))))

(defun tome-scopes--branches (node)
  "Regions of the branches of NODE: the head of an if or try, through its
body, then each clause, not counting nested conditionals."
  (let ((head (when (string-match-p "\\`\\(if\\|try\\)_" (treesit-node-type node))
                (when-let* ((body (or (treesit-node-child-by-field-name node "consequence")
                                      (treesit-node-child-by-field-name node "body"))))
                  (cons (treesit-node-start node) (treesit-node-end body)))))
        out)
    (cl-labels ((walk (n)
                  (dolist (c (treesit-node-children n t))
                    (cond ((string-match-p tome-scopes--clause-types (treesit-node-type c))
                           (push (tome-scopes--node-region c) out))
                          ((not (string-match-p tome-scopes--branching-types (treesit-node-type c)))
                           (walk c))))))
      (walk node))
    (if head (cons head (nreverse out)) (nreverse out))))

(defun tome-scopes--branch-containing (beg end)
  (let ((node (treesit-node-on beg (max beg end))) found)
    (while (and node (not found))
      (setq found (seq-find (lambda (b) (and (<= (car b) beg) (>= (cdr b) end)))
                            (when (string-match-p tome-scopes--branching-types (treesit-node-type node))
                              (tome-scopes--branches node)))
            node (treesit-node-parent node)))
    found))

(defun tome-scopes--node-predicate (scope)
  "Predicate on tree-sitter nodes that are instances of SCOPE, or nil."
  (let ((shipped (tome-scopes--shipped-predicate scope))
        (things (seq-keep (lambda (l) (when-let* ((thing (tome-scopes--language-thing scope l))) (cons l thing)))
                          (tome-scopes--languages))))
    (if things
        (lambda (n) (if-let* ((thing (alist-get (treesit-node-language n) things)))
                        (treesit-node-match-p n thing t)
                      (and shipped (funcall shipped n))))
      shipped)))

(defun tome-scopes--shipped-predicate (scope)
  (pcase scope
    ("funk" (let* ((re (if (consp treesit-defun-type-regexp) (car treesit-defun-type-regexp)
                         treesit-defun-type-regexp))
                   (thing (or re (and (treesit-thing-defined-p 'defun (treesit-node-language (treesit-buffer-root-node)))
                                      'defun)))
                   (class (tome-scopes--shipped-predicate "class")))
              (when thing
                (lambda (n) (and (treesit-node-match-p n thing t) (not (funcall class n)))))))
    ((or "arg" "item")
     (let ((parents (if (equal scope "arg") tome-scopes--argument-parents tome-scopes--collection-types)))
       (lambda (n) (when-let* ((parent (treesit-node-parent n)))
                     (and (treesit-node-check n 'named)
                          (not (string-match-p "comment" (treesit-node-type n)))
                          (string-match-p parents (treesit-node-type parent)))))))
    ((or "funk name" "class name" "invoke" "params")
     (let ((part (tome-scopes--part-finder scope)))
       (lambda (n) (when-let* ((parent (treesit-node-parent n)) (found (funcall part parent)))
                     (treesit-node-eq found n)))))
    ("branch" (lambda (n) (string-match-p tome-scopes--branching-types (treesit-node-type n))))
    ((guard (assoc scope tome-scopes--fields))
     (let ((fields (cdr (assoc scope tome-scopes--fields))))
       (lambda (n) (member (treesit-node-field-name n) fields))))
    ((guard (assoc scope tome-scopes--node-types))
     (let* ((re (cdr (assoc scope tome-scopes--node-types)))
            (thing (alist-get scope tome-scopes--things nil nil #'equal))
            (by-language (mapcar (lambda (l) (cons l (if (and thing (treesit-thing-defined-p thing l)) thing re)))
                                 (tome-scopes--languages))))
       (lambda (n) (treesit-node-match-p n (alist-get (treesit-node-language n) by-language re) t))))))

(defun tome-scopes--node-region (node)
  (cons (treesit-node-start node) (treesit-node-end node)))

(defun tome-scopes--treesit-containing (scope beg end)
  (when-let* ((pred (tome-scopes--node-predicate scope))
              (node (treesit-parent-until (treesit-node-on beg (max beg end))
                                          (lambda (n) (and (funcall pred n)
                                                           (<= (treesit-node-start n) beg)
                                                           (>= (treesit-node-end n) end)))
                                          t)))
    (tome-scopes--node-region node)))

(defun tome-scopes--field-containing (scope beg end)
  "The SCOPE field of the nearest node around BEG to END that has one,
such as the name of the assignment or definition there."
  (let ((fields (cdr (assoc scope tome-scopes--fields)))
        (node (treesit-node-on beg (max beg end)))
        found)
    (while (and node (not found))
      (setq found (seq-some (lambda (f) (treesit-node-child-by-field-name node f)) fields)
            node (treesit-node-parent node)))
    (when found (tome-scopes--node-region found))))

(defun tome-scopes--nodes (region pred)
  "Regions of the outermost nodes inside REGION that satisfy PRED."
  (let (out)
    (cl-labels ((walk (tree)
                  (pcase-dolist (`(,node . ,children) tree)
                    (let ((r (tome-scopes--node-region node)))
                      (cond ((and (>= (car r) (car region)) (<= (cdr r) (cdr region))) (push r out))
                            ((and (< (car r) (cdr region)) (> (cdr r) (car region))) (walk children)))))))
      (walk (cdr (treesit-induce-sparse-tree (treesit-buffer-root-node) pred))))
    (nreverse out)))

(defun tome-scopes--defun (pos)
  (save-excursion
    (goto-char pos)
    (when-let* ((bounds (bounds-of-thing-at-point 'defun)))
      (goto-char (cdr bounds))
      (skip-chars-backward " \t\n" (car bounds))
      (cons (car bounds) (point)))))

(defun tome-scopes--syntax-string (pos)
  (let ((ppss (syntax-ppss pos)))
    (when (nth 3 ppss)
      (save-excursion
        (goto-char (nth 8 ppss))
        (cons (point) (progn (forward-sexp) (point)))))))

(defun tome-scopes--syntax-comment (pos)
  (let ((ppss (syntax-ppss pos)))
    (when (nth 4 ppss)
      (save-excursion
        (goto-char (nth 8 ppss))
        (let ((start (point)))
          (forward-comment 1)
          (skip-chars-backward " \t\n" start)
          (cons start (point)))))))

;;;; Containing instances

(defun tome-scopes--code-scope-p (scope)
  (or (equal scope "string") (member scope (cdr (assoc "codescope" (incant-grammar-slots))))))

(defun tome-scopes--shift (result offset)
  "RESULT, a region or a list of regions, moved by OFFSET."
  (cond ((null result) nil)
        ((numberp (car result)) (cons (+ (car result) offset) (+ (cdr result) offset)))
        (t (mapcar (lambda (r) (tome-scopes--shift r offset)) result))))

(defun tome-scopes--embedded (scope beg end fn)
  "FN called with BEG and END, or for a code SCOPE in code of another
language, such as an Org source block, called in a copy of that code in
its own mode, with the result moved back to this buffer's positions."
  (if-let* (((tome-scopes--code-scope-p scope))
            (embedded (tome-languages-embedded beg)))
      (let ((offset (- (car embedded) (point-min)))
            (lo (car embedded)) (hi (nth 1 embedded)))
        (tome-scopes--shift
         (with-current-buffer (tome-languages-buffer embedded)
           (funcall fn (- (max lo (min beg hi)) offset) (- (max lo (min end hi)) offset)))
         offset))
    (funcall fn beg end)))

(defun tome-scopes-containing (scope beg end)
  "Region of the instance of SCOPE containing BEG to END, or nil."
  (let ((fn (or (tome-scopes--prop scope :containing) (user-error "No scope \"%s\"" scope))))
    (tome-scopes--embedded scope beg end (lambda (b e) (funcall fn scope b e)))))

(defvar tome-scopes-glyph nil
  "The character the glyph scope matches.")

(defun tome-scopes--glyph (beg)
  "The glyph at BEG, else the nearest one."
  (let* ((c (or tome-scopes-glyph (user-error "No character for glyph")))
         (re (regexp-quote (string c))))
    (if (eq (char-after beg) c)
        (cons beg (1+ beg))
      (save-excursion
        (let ((after (progn (goto-char beg) (and (re-search-forward re nil t) (match-beginning 0))))
              (before (progn (goto-char beg) (and (re-search-backward re nil t) (point)))))
          (when-let* ((at (if (and after before) (if (< (- after beg) (- beg before)) after before)
                            (or after before))))
            (cons at (1+ at))))))))

(defun tome-scopes-apply (scope target)
  "The instance of SCOPE containing TARGET.
Signal `user-error' when there is none."
  (with-current-buffer (cursorfree-buffer target)
    (let ((r (tome-scopes-region target)))
      (tome-scopes-target (or (tome-scopes-containing scope (car r) (cdr r))
                                 (user-error "No %s there" scope))
                             :scope scope :explicit t))))

(defun tome-scopes-grand (scope target)
  "The instance of SCOPE around the one containing TARGET."
  (with-current-buffer (cursorfree-buffer target)
    (let* ((inner (tome-scopes-region (tome-scopes-apply scope target)))
           (outer (and (> (car inner) (point-min))
                       (tome-scopes-containing scope (1- (car inner)) (cdr inner)))))
      (unless (and outer (<= (car outer) (car inner)) (>= (cdr outer) (cdr inner))
                   (not (equal outer inner)))
        (user-error "No %s around that %s" scope scope))
      (tome-scopes-target outer :scope scope :explicit t))))

;;;; Instances

(defun tome-scopes--walk (scope beg end)
  "Instances of SCOPE from BEG to END, found by stepping over each one."
  (let (out (n 0) (last beg))
    (save-excursion
      (goto-char beg)
      (while (and (progn (skip-chars-forward (or (tome-scopes--prop scope :skip) " \t\n") end)
                         (< (point) end))
                  (< n tome-scopes--instance-limit))
        (let ((r (tome-scopes-containing scope (point) (point))))
          (when (and r (>= (car r) last) (<= (cdr r) end))
            (push r out)
            (setq n (1+ n) last (cdr r)))
          (goto-char (max (if r (cdr r) 0) (1+ (point)))))))
    (nreverse out)))

(defun tome-scopes--steps (scope region)
  (tome-scopes--walk scope (car region) (cdr region)))

(defun tome-scopes--instances (scope region)
  "Regions of the instances of SCOPE inside REGION, in order."
  (let ((fn (or (tome-scopes--prop scope :instances) #'tome-scopes--steps)))
    (tome-scopes--embedded scope (car region) (cdr region)
                              (lambda (b e) (funcall fn scope (cons b e))))))

(defun tome-scopes--iteration (scope pos)
  "Region where \"every\" or an ordinal looks for SCOPE around POS, a
position or marker."
  (let ((fn (or (tome-scopes--prop scope :iteration) #'tome-scopes--whole))
        ;; Emacs 30's tree-sitter functions take no marker.
        (pos (if (markerp pos) (marker-position pos) pos)))
    (tome-scopes--embedded scope pos pos (lambda (p _) (funcall fn scope p)))))

(defvar tome-scopes-instance-reference nil
  "Marker pairs (BEG . END) that \"place <target>\" named.  The next
instance scope in their buffer lists occurrences inside them, and counts
next and previous from them.")

(defun tome-scopes--take-reference ()
  "The instance reference in this buffer as one region, forgetting it."
  (when-let* ((refs (seq-filter (lambda (r) (eq (marker-buffer (car r)) (current-buffer)))
                                tome-scopes-instance-reference)))
    (setq tome-scopes-instance-reference nil)
    (cons (apply #'min (mapcar #'car refs)) (apply #'max (mapcar #'cdr refs)))))

(defun tome-scopes--domain (scope target)
  "Where to list SCOPE for TARGET: inside it when its bounds came from a
modifier, else in the iteration region around it.  Instances of a
target's text are listed in the instance reference or the whole buffer."
  (let ((r (tome-scopes-region target)))
    (cond ((equal scope "instance") (or (tome-scopes--take-reference) (cons (point-min) (point-max))))
          ((tome-scopes-prop target :explicit) r)
          (t (tome-scopes--iteration scope (car r))))))

(defun tome-scopes--list (scope target region)
  "Instances of SCOPE in REGION; for \"instance\", those of TARGET's text."
  (if (equal scope "instance")
      (let ((r (tome-scopes-region (tome-scopes-apply scope target))))
        (tome-scopes--occurrences (buffer-substring-no-properties (car r) (cdr r)) region))
    (tome-scopes--instances scope region)))

(defun tome-scopes-every (scope target)
  "Targets for each SCOPE in TARGET's domain.  Signal `user-error' when
there are none."
  (with-current-buffer (cursorfree-buffer target)
    (mapcar (lambda (r) (tome-scopes-target r :scope scope :explicit t))
            (or (tome-scopes--list scope target (tome-scopes--domain scope target))
                (user-error "No %s there" scope)))))

(defun tome-scopes--counted (scope regions every)
  "Targets for REGIONS of SCOPE: one each with EVERY, else one through
all of them."
  (if every
      (mapcar (lambda (r) (tome-scopes-target r :scope scope :explicit t)) regions)
    (list (tome-scopes-target (cons (caar regions) (cdar (last regions))) :scope scope :explicit t))))

(defun tome-scopes-ordinal (scope target index &optional count every)
  "COUNT SCOPEs (default 1) in TARGET's domain from the INDEXth, counting
from 1, or from the end when INDEX is negative.  They are one target, or
one each with EVERY."
  (with-current-buffer (cursorfree-buffer target)
    (let* ((count (or count 1))
           (all (tome-scopes--list scope target (tome-scopes--domain scope target)))
           (from (if (> index 0) (1- index) (+ (length all) index))))
      (unless (and (>= from 0) (<= (+ from count) (length all)))
        (user-error "No %s %s there" (if (> index 0) (format "%dth" index) "such") scope))
      (tome-scopes--counted scope (seq-subseq all from (+ from count)) every))))

(defconst tome-scopes--relative-window 200000
  "Characters searched on each side of a target for relative instances.")

(defun tome-scopes--around (scope target)
  "(ANCHOR BEFORE AFTER OWN): the instance of SCOPE at TARGET, or TARGET's
region when there is none, the instances before it, nearest first, and
after it, and whether ANCHOR is an instance."
  (let* ((r (tome-scopes-region target))
         (own (or (and (equal scope "instance") (tome-scopes--take-reference))
                  (ignore-errors (tome-scopes-containing scope (car r) (cdr r)))))
         (anchor (or own r))
         (embedded (and (tome-scopes--code-scope-p scope) (tome-languages-embedded (car anchor))))
         (all (tome-scopes--list
               scope target (if embedded (cons (car embedded) (nth 1 embedded))
                              (cons (max (point-min) (- (car anchor) tome-scopes--relative-window))
                                    (min (point-max) (+ (cdr anchor) tome-scopes--relative-window)))))))
    (list anchor
          (reverse (seq-filter (lambda (i) (and (<= (cdr i) (car anchor)) (not (equal i anchor)))) all))
          (seq-filter (lambda (i) (and (>= (car i) (cdr anchor)) (not (equal i anchor)))) all)
          own)))

(defun tome-scopes-relative (scope target offset &optional count every)
  "COUNT SCOPEs (default 1) from the OFFSETth after TARGET's instance of
it, or before it when OFFSET is negative.  They are one target, or one
each with EVERY."
  (with-current-buffer (cursorfree-buffer target)
    (pcase-let* ((count (or count 1))
                 (`(,_ ,before ,after) (tome-scopes--around scope target))
                 (side (if (> offset 0) after before))
                 (found (seq-take (nthcdr (1- (abs offset)) side) count)))
      (unless (= (length found) count)
        (user-error "No %s %s there" (if (> offset 0) "next" "previous") scope))
      (tome-scopes--counted scope (if (> offset 0) found (reverse found)) every))))

(defun tome-scopes-count (scope target count &optional every)
  "TARGET's instance of SCOPE and the ones after it, |COUNT| in all, or
before it when COUNT is negative.  They are one target, or one each with
EVERY."
  (with-current-buffer (cursorfree-buffer target)
    (pcase-let* ((`(,anchor ,before ,after ,own) (tome-scopes--around scope target))
                 (more (seq-take (if (> count 0) after before) (1- (abs count)))))
      (unless own (user-error "No %s there" scope))
      (unless (= (length more) (1- (abs count)))
        (user-error "Not %d %ss there" (abs count) scope))
      (tome-scopes--counted scope (if (> count 0) (cons anchor more) (reverse (cons anchor more))) every))))

;;;; Removal

(defun tome-scopes-removal (scope region)
  "REGION, markers (START . END), widened to what deleting SCOPE removes."
  (if-let* ((fn (tome-scopes--prop scope :removal)))
      (with-current-buffer (marker-buffer (car region))
        (save-excursion (funcall fn scope region)))
    region))

(defun tome-scopes--blank-line-removal (_ region)
  "A blank line goes whole."
  (if (string-blank-p (buffer-substring (car region) (cdr region)))
      (progn (goto-char (car region))
             (cons (copy-marker (line-beginning-position)) (copy-marker (min (point-max) (1+ (line-end-position))))))
    region))

(defun tome-scopes--comma-removal (_ region)
  "One neighboring comma goes too: the one before, or for a first one the
one after."
  (goto-char (car region))
  (if (looking-back "[ \t]*,[ \t]*" (line-beginning-position))
      (cons (copy-marker (match-beginning 0)) (cdr region))
    (goto-char (cdr region))
    (if (looking-at "[ \t]*,[ \t]*")
        (cons (car region) (copy-marker (match-end 0)))
      region)))

;;;; Building scopes

(defun tome-scopes--whole (&rest _)
  (cons (point-min) (point-max)))

(defun tome-scopes--at-start (at)
  "A :containing function: AT, called with a position, at the start."
  (lambda (_ beg _) (funcall at beg)))

(defun tome-scopes--spanning (at)
  "A :containing function: the instances AT finds at both ends, joined."
  (lambda (_ beg end)
    (when-let* ((a (funcall at beg)))
      (if (<= end (cdr a)) a
        (when-let* ((b (funcall at (max beg (1- end)))))
          (cons (min (car a) (car b)) (max (cdr a) (cdr b))))))))

(defun tome-scopes--widened (fn)
  "A :containing or :iteration function: the region widened by
cursorfree's FN, such as `cursorfree-line'."
  (lambda (_ beg &optional end) (tome-scopes--cursorfree fn (cons beg (or end beg)))))

(defun tome-scopes--within (outer)
  "An :iteration function: the OUTER scope around the position, else the
buffer."
  (lambda (_ pos) (or (ignore-errors (tome-scopes-containing outer pos pos))
                      (tome-scopes--whole))))

(defun tome-scopes--parsed (with &optional without)
  "A scope function calling WITH where a parser for code runs, else
WITHOUT, or refusing when there is none."
  (lambda (scope &rest args)
    (cond ((tome-scopes--treesit-p) (apply with scope args))
          (without (apply without scope args))
          (t (user-error "\"%s\" needs a tree-sitter parser here" scope)))))

(defun tome-scopes--configured (configured shipped)
  "A scope function calling CONFIGURED where a `tome-scopes-node-types'
entry for the scope applies, else SHIPPED."
  (lambda (scope &rest args)
    (apply (if (tome-scopes--configured-p scope) configured shipped) scope args)))

(defun tome-scopes--holder-iteration (scope pos)
  "The nearest node around POS with a child that is SCOPE, else the buffer."
  (let ((pred (tome-scopes--node-predicate scope))
        (node (treesit-node-at pos)))
    (while (and node (not (seq-some pred (treesit-node-children node t))))
      (setq node (treesit-node-parent node)))
    (if node (tome-scopes--node-region node) (tome-scopes--whole))))

(defun tome-scopes--node-instances (scope region)
  (if-let* ((pred (tome-scopes--node-predicate scope)))
      (tome-scopes--nodes region pred)
    (tome-scopes--steps scope region)))

;;;; Prose scope definitions

(tome-define-scope "file" :containing #'tome-scopes--whole
                      :instances (lambda (&rest _) (list (tome-scopes--whole))) :separation 'line)

(defun tome-scopes--matches (regexp region)
  "The nonempty matches of REGEXP in REGION, each within a line, as regions."
  (let (out)
    (save-excursion
      (goto-char (car region))
      (while (and (< (point) (cdr region)) (< (length out) tome-scopes--instance-limit))
        (let ((bound (min (line-end-position) (cdr region))))
          (while (and (< (point) bound) (re-search-forward regexp bound t))
            (if (= (match-beginning 0) (match-end 0))
                (forward-char)
              (push (cons (match-beginning 0) (match-end 0)) out))))
        (forward-line 1)))
    (nreverse out)))

(tome-define-scope "glyph"
  :containing (tome-scopes--at-start #'tome-scopes--glyph)
  :instances (lambda (_ region) (tome-scopes--matches (regexp-quote (string tome-scopes-glyph)) region))
  :iteration (tome-scopes--widened #'cursorfree-block)
  :unspoken t)

(defun tome-scopes--match-around (regexp beg end)
  "The match of REGEXP starting on BEG's line or after that holds BEG to END."
  (save-excursion
    (goto-char beg)
    (seq-find (lambda (m) (and (<= (car m) beg) (<= end (cdr m))))
              (tome-scopes--matches regexp (cons (line-beginning-position)
                                                    (save-excursion (goto-char end) (line-end-position)))))))

(defun tome-define-regexp-scope (name regexp &optional plural)
  "Define the scope NAME whose instances are the matches of REGEXP on a
line, PLURAL being the word for several."
  (tome-define-scope name
    :containing (lambda (_ beg end) (tome-scopes--match-around regexp beg end))
    :instances (lambda (_ region) (tome-scopes--matches regexp region))
    :plural plural))

(defun tome-scopes--line-instances (scope region)
  (pcase-let ((`(,beg . ,end) region) (out nil) (more t))
    (save-excursion
      (goto-char beg)
      (while (and more (<= (point) end) (< (length out) tome-scopes--instance-limit))
        (let* ((at (save-excursion (skip-chars-forward " \t" (line-end-position)) (point)))
               (r (tome-scopes-containing scope at at)))
          (when (and (>= (car r) beg) (<= (cdr r) end)) (push r out)))
        (setq more (and (zerop (forward-line 1)) (not (eobp))))))
    (nreverse out)))

(tome-define-scope "line" :containing (tome-scopes--widened #'cursorfree-line)
                      :instances #'tome-scopes--line-instances
                      :iteration (tome-scopes--widened #'cursorfree-block)
                      :removal #'tome-scopes--blank-line-removal :separation 'line)

(tome-define-scope "full line" :containing (lambda (_ beg end) (tome-scopes--full-line beg end))
                      :instances #'tome-scopes--line-instances
                      :iteration (tome-scopes--widened #'cursorfree-block)
                      :removal #'tome-scopes--blank-line-removal :separation 'line)

(tome-define-scope "block" :containing (tome-scopes--widened #'cursorfree-block) :separation 'paragraph)

(tome-define-scope "short block" :containing (lambda (_ beg end) (tome-scopes--bounded "block" beg end))
                      :separation 'paragraph)

(defun tome-scopes--token-iteration (_ pos)
  (or (tome-scopes--token pos) (cons pos pos)))

(tome-define-scope "char" :containing (tome-scopes--at-start #'tome-scopes--char)
                      :iteration #'tome-scopes--token-iteration :skip "\n" :separation 'none)

(tome-define-scope "sub" :containing (tome-scopes--at-start #'tome-scopes--sub)
                      :iteration #'tome-scopes--token-iteration :separation 'none)

(tome-define-scope "token" :containing (tome-scopes--spanning #'tome-scopes--token)
                      :iteration (tome-scopes--widened #'cursorfree-line))

(tome-define-scope "sentence" :containing (tome-scopes--spanning #'tome-scopes--sentence)
                      :iteration (tome-scopes--widened #'cursorfree-block))

(tome-define-scope "paint" :containing (tome-scopes--spanning #'tome-scopes--paint)
                      :iteration (tome-scopes--widened #'cursorfree-line))

(tome-define-scope "short paint" :containing (lambda (_ beg end) (tome-scopes--bounded "paint" beg end))
                      :iteration (tome-scopes--widened #'cursorfree-line))

(tome-define-scope "left paint"
  :containing (lambda (_ beg end) (save-excursion (goto-char beg) (skip-chars-backward "^ \t\n") (cons (point) end)))
  :iteration (tome-scopes--widened #'cursorfree-line))

(tome-define-scope "right paint"
  :containing (lambda (_ beg end) (save-excursion (goto-char end) (skip-chars-forward "^ \t\n") (cons beg (point))))
  :iteration (tome-scopes--widened #'cursorfree-line))

(tome-define-scope "link" :containing (tome-scopes--spanning (tome-scopes--thing 'url))
                      :iteration (tome-scopes--widened #'cursorfree-line))

(tome-define-scope "instance"
  :containing (lambda (_ beg end) (if (< beg end) (cons beg end) (tome-scopes--token beg))))

(tome-define-scope (cons "pair" (mapcar #'car (append tome-scopes--delimiters tome-scopes--escaped-delimiters)))
  :containing #'tome-scopes--pair
  :instances (lambda (scope region) (tome-scopes--pair-instances scope (car region) (cdr region))))

(defcustom tome-custom-scopes nil
  "Scopes whose instances are the matches of a regexp on a line, as
Cursorless's regex scopes: entries (SPOKEN REGEXP [PLURAL]).  For
example, (\"path\" \"[[:alnum:]_.~-]*/[[:alnum:]_./~-]*\" \"paths\")
makes \"take path air\" select the path around the air hat and
\"chuck every path\" delete each one in the buffer."
  :type '(repeat (cons (string :tag "Spoken")
                       (cons (regexp :tag "Regexp")
                             (choice (const :tag "No plural" nil) (list (string :tag "Plural"))))))
  :group 'incant
  :initialize #'custom-initialize-reset
  :set (lambda (symbol value)
         (let ((old (mapcar #'car (and (boundp symbol) (default-value symbol)))))
           (pcase-dolist (`(,name ,_ ,plural) value)
             (when (and (tome-scopes-defined-p name) (not (member name old)))
               (user-error "\"%s\" is already a scope" name))
             (dolist (word (list name plural))
               (when (and word (incant-grammar-word-slots word))
                 (user-error "\"%s\" already means something else" word))))
           (dolist (name old) (remhash name tome-scopes--defined))
           (set-default symbol value)
           (dolist (entry value) (apply #'tome-define-regexp-scope entry)))))

;;;; Code scope definitions

(defun tome-scopes--quote-instances (_ region)
  (seq-sort-by #'car #'<
               (mapcan (lambda (k) (tome-scopes--pair-instances k (car region) (cdr region))) '("quad" "twin" "skis"))))

(tome-define-scope "string"
  :containing (tome-scopes--parsed #'tome-scopes--treesit-containing
                                      (lambda (_ beg end)
                                        (or (tome-scopes--syntax-string beg)
                                            (tome-scopes--pair "quad" beg end) (tome-scopes--pair "twin" beg end)
                                            (tome-scopes--pair "skis" beg end))))
  :instances (tome-scopes--parsed #'tome-scopes--node-instances #'tome-scopes--quote-instances))

(defun tome-scopes--defun-node (_ beg _)
  (save-excursion (goto-char beg)
                  (when-let* ((node (treesit-defun-at-point))) (tome-scopes--node-region node))))

(defun tome-scopes--defun-instances (_ region)
  (let (out)
    (save-excursion
      (goto-char (cdr region))
      (while (and (beginning-of-defun) (>= (point) (car region)))
        (when-let* ((f (tome-scopes--defun (point))))
          (when (<= (cdr f) (cdr region)) (push f out)))))
    out))

(tome-define-scope "funk"
  :containing (tome-scopes--parsed (tome-scopes--configured #'tome-scopes--treesit-containing
                                                                  #'tome-scopes--defun-node)
                                      (tome-scopes--at-start #'tome-scopes--defun))
  :instances (tome-scopes--parsed (lambda (scope region)
                                       (if-let* ((pred (tome-scopes--node-predicate scope)))
                                           (tome-scopes--nodes region pred)
                                         (tome-scopes--defun-instances scope region)))
                                     #'tome-scopes--defun-instances)
  :separation 'paragraph)

(tome-define-scope "class"
  :containing (tome-scopes--parsed #'tome-scopes--treesit-containing)
  :instances (tome-scopes--parsed #'tome-scopes--node-instances)
  :separation 'paragraph)

(dolist (scope '("funk name" "class name" "invoke" "params"))
  (tome-define-scope scope
    :containing (tome-scopes--parsed (tome-scopes--configured #'tome-scopes--treesit-containing
                                                                    #'tome-scopes--part-containing))
    :instances (tome-scopes--parsed #'tome-scopes--node-instances)
    :iteration (tome-scopes--within "funk")
    :separation (when (equal scope "params") 'none)))

(dolist (scope '("key" "value" "name" "condition"))
  (tome-define-scope scope
    :containing (tome-scopes--parsed (tome-scopes--configured #'tome-scopes--treesit-containing
                                                                    #'tome-scopes--field-containing))
    :instances (tome-scopes--parsed #'tome-scopes--node-instances)
    :iteration (tome-scopes--within (if (member scope '("key" "value")) "map" "funk"))))

(defun tome-scopes--branch-instances (_ region)
  (seq-filter (lambda (b) (and (>= (car b) (car region)) (<= (cdr b) (cdr region))))
              (mapcan (lambda (r) (tome-scopes--branches (treesit-node-on (car r) (cdr r))))
                      (tome-scopes--nodes region (tome-scopes--node-predicate "branch")))))

(defun tome-scopes--node-iteration (&optional parent)
  "An :iteration function: the scope's node around the position, or with
PARENT its parent, else the buffer."
  (lambda (scope pos)
    (if-let* ((node (treesit-parent-until (treesit-node-at pos) (tome-scopes--node-predicate scope) t))
              (node (if parent (treesit-node-parent node) node)))
        (tome-scopes--node-region node)
      (tome-scopes--whole))))

(tome-define-scope "branch"
  :containing (tome-scopes--parsed (tome-scopes--configured #'tome-scopes--treesit-containing
                                                                  (lambda (_ beg end) (tome-scopes--branch-containing beg end))))
  :instances (tome-scopes--parsed (tome-scopes--configured #'tome-scopes--node-instances
                                                                 #'tome-scopes--branch-instances))
  :iteration (tome-scopes--parsed (tome-scopes--node-iteration) #'tome-scopes--whole)
  :separation 'line)

(tome-define-scope "statement"
  :containing (tome-scopes--parsed #'tome-scopes--treesit-containing (tome-scopes--widened #'cursorfree-line))
  :instances (tome-scopes--parsed #'tome-scopes--node-instances #'tome-scopes--steps)
  :iteration (tome-scopes--parsed (tome-scopes--node-iteration t) (tome-scopes--widened #'cursorfree-block))
  :separation 'line)

(defun tome-scopes--comment-instances (_ region)
  (let (out)
    (save-excursion
      (goto-char (car region))
      (while (comment-search-forward (cdr region) t)
        (when-let* ((c (tome-scopes--syntax-comment (point))))
          (push c out)
          (goto-char (max (cdr c) (1+ (point)))))))
    (nreverse out)))

(tome-define-scope "comment"
  :containing (tome-scopes--parsed #'tome-scopes--treesit-containing
                                      (tome-scopes--at-start #'tome-scopes--syntax-comment))
  :instances (tome-scopes--parsed #'tome-scopes--node-instances #'tome-scopes--comment-instances))

(defun tome-scopes--list-iteration (types none)
  "An :iteration function: the nearest node of TYPES, a regexp, around
the position, refusing with NONE without one."
  (lambda (_ pos)
    (or (when-let* ((node (treesit-parent-until (treesit-node-at pos)
                                                (lambda (n) (string-match-p types (treesit-node-type n)))
                                                t)))
          (tome-scopes--node-region node))
        (user-error none))))

(tome-define-scope "arg"
  :containing (tome-scopes--parsed #'tome-scopes--treesit-containing
                                      (tome-scopes--at-start (tome-scopes--thing 'sexp)))
  :instances (tome-scopes--parsed #'tome-scopes--node-instances #'tome-scopes--steps)
  :iteration (tome-scopes--parsed (tome-scopes--configured
                                      #'tome-scopes--holder-iteration
                                      (tome-scopes--list-iteration tome-scopes--argument-parents "No argument list there"))
                                     (lambda (_ pos)
                                       (if-let* ((open (nth 1 (syntax-ppss pos))))
                                           (cons (1+ open) (1- (scan-lists open 1 0)))
                                         (user-error "No argument list there"))))
  :removal #'tome-scopes--comma-removal :skip ", \t\n" :separation 'list)

(tome-define-scope "item"
  :containing (tome-scopes--parsed #'tome-scopes--treesit-containing)
  :instances (tome-scopes--parsed #'tome-scopes--node-instances)
  :iteration (tome-scopes--parsed (tome-scopes--configured
                                      #'tome-scopes--holder-iteration
                                      (tome-scopes--list-iteration tome-scopes--collection-types "No list or map there")))
  :removal #'tome-scopes--comma-removal :separation 'list)

(pcase-dolist (`(,scope . ,without)
               `(("call" . ,(lambda (_ beg end) (tome-scopes--pair "round" beg end)))
                 ("list" . ,(lambda (_ beg end) (tome-scopes--pair "box" beg end)))
                 ("map" . ,(lambda (_ beg end) (tome-scopes--pair "curly" beg end)))
                 ("identifier" . ,(tome-scopes--at-start (tome-scopes--thing 'symbol)))
                 ("lambda") ("type") ("if state") ("regex") ("unit") ("selector") ("attribute")))
  (tome-define-scope scope
    :containing (tome-scopes--parsed #'tome-scopes--treesit-containing without)
    :instances (tome-scopes--parsed #'tome-scopes--node-instances (and without #'tome-scopes--steps))
    :iteration (tome-scopes--within "funk")
    :separation (when (equal scope "if state") 'line)))
;;;; Markup scope definitions

(dolist (group `((,tome-markup-latex-levels paragraph) (("code cell") paragraph)
                  (("element" "environment") line) (("tags" "start tag" "end tag") none) (("command"))))
  (tome-define-scope (car group)
    :containing #'tome-markup-containing :instances #'tome-markup-instances
    :iteration #'tome-markup-iteration :separation (cadr group)))

(provide 'tome-scopes)
;;; tome-scopes.el ends here
