;;; tome-grammar-test.el --- Parser tests -*- lexical-binding: t -*-

(require 'ert)
(require 'tome-test-helpers)

(defconst tome-test--conformance
  (expand-file-name "grammar/conformance.json" tome-test-tome-dir))

(defun tome-test--expect->modifier (m)
  (let-alist m
    (append (list :type .type)
            (when .scope (list :scope .scope))
            (when .index (list :index .index))
            (when .to (list :to .to :range .range))
            (when .offset (list :offset .offset))
            (when .count (list :count .count))
            (when .every (list :every t))
            (when .char (list :char .char)))))

(defun tome-test--expect->target (expect)
  (let-alist expect
    (if .items
        (list :items (mapcar #'tome-test--expect->target .items))
      (append (list :modifiers (mapcar #'tome-test--expect->modifier .modifiers))
              (cond (.literal (list :literal .literal))
                    (.search (append (list :search .search) (when .backward '(:backward t))))
                    (.mark (append (list :mark .mark)
                                   (when .number (list :number (tome-test--resolved-base .number)))
                                   (when .letter (list :letter (tome-test--resolved-base .letter)))))
                    (t (append (list :color .color :letter .letter) (when .shape (list :shape .shape)))))
              (when .window (list :window .window))
              (when .end (list :range .range :end (tome-test--expect->target .end)))))))

(defun tome-test--resolved-base (value)
  "VALUE with each word of the base said as its value, as incant.el hands
a field on."
  (cond ((stringp value) (or (tome-base 'letters value) (tome-base 'numbers value)
                             (tome-base 'ordinals value) value))
        ((consp value) (mapcar #'tome-test--resolved-base value))
        (t value)))

(defun tome-test--expect->plist (expect)
  (let ((fields (mapcan (lambda (k)
                          (when-let* ((v (alist-get (intern (substring (symbol-name k) 1)) expect)))
                            (list k (if (eq k :text) v (tome-test--resolved-base v)))))
                        tome-reader--fields)))
    (cond
     ((null expect) nil)
     ((alist-get 'command expect) (cons :command (cons (alist-get 'command expect) fields)))
     (t (append (list :action (alist-get 'action expect))
                (tome-test--expect->target expect)
                fields
                (when-let* ((dest (alist-get 'destination expect)))
                  (list :destination (tome-test--expect->target dest))))))))

(defun tome-test--conformance-expected (case)
  "What `incant-parse' gives for CASE: its commands, the command that
throws the utterance away when it was dropped, then the command that
sleeps or wakes here when the helper's state changes."
  (let-alist case
    (let ((commands (append (when .expect (list (tome-test--expect->plist .expect)))
                            (mapcar #'tome-test--expect->plist .then)
                            (when .dropped '((:drop t)))
                            (pcase .state
                              ("asleep" '((:command "sleep now")))
                              ("awake" '((:command "wake")))))))
      (when commands
        (append (car commands) (when (cdr commands) (list :then (cdr commands))))))))

(ert-deftest tome-grammar-conformance ()
  (let* ((conf (json-parse-string
                (with-temp-buffer (insert-file-contents tome-test--conformance) (buffer-string))
                :object-type 'alist :array-type 'list :null-object nil))
         (saved (copy-alist incant-grammar--runtime-slots))
         (tome-reader-custom-plural-function
          (lambda (plural) (alist-get (intern plural) (alist-get 'custom_plurals conf)))))
    (unwind-protect
        (progn
          (pcase-dolist (`(,name . ,words) (alist-get 'runtime_slots conf))
            (incant-grammar-set-runtime-slot (symbol-name name) words))
          (dolist (c (alist-get 'cases conf))
            (let-alist c
              (let ((shared (copy-alist incant-grammar--runtime-slots)))
                (pcase-dolist (`(,name . ,words) .slots)
                  (incant-grammar-set-runtime-slot (symbol-name name) words))
                (should (equal (list .vocabulary .input (tome-test-parse .input (intern .vocabulary)))
                               (list .vocabulary .input
                                     (tome-test--conformance-expected c))))
                (when .slots
                  (setq incant-grammar--runtime-slots shared)
                  (incant-grammar-set-runtime-slot "emacs" (cdr (assoc "emacs" shared))))))))
      (setq incant-grammar--runtime-slots saved)
      (incant-grammar-set-runtime-slot "emacs" (cdr (assoc "emacs" saved))))))

(ert-deftest tome-grammar-builds-the-vocabulary-file ()
  "The vocabulary Emacs builds at load is grammar/vocabulary.json's."
  (should (equal (incant-grammar-vocabulary)
                 (json-parse-string (with-temp-buffer
                                      (insert-file-contents (expand-file-name "grammar/vocabulary.json" tome-test-tome-dir))
                                      (buffer-string))
                                    :object-type 'alist :array-type 'list))))

(ert-deftest tome-grammar-typed-text-is-emacs-s-now ()
  (let ((tome-typed (cons '("arrow" . "~>") tome-typed)))
    (should (equal (tome-test-parse "arrow" 'awake) '(:command "typed" :text "~>")))))

(ert-deftest tome-grammar-a-refused-grammar-refuses-each-parse ()
  "A grammar the parser refuses is reported each time it is parsed with,
not taken for words that say nothing."
  (dotimes (_ 2)
    (should-error (incant-parse--ask '("chuck air") 'tome-test-refused '((schema . 99))))))

(ert-deftest tome-grammar-default-color ()
  (should (equal (tome-test-parse "take bomb" 'awake)
                 '(:action "take" :modifiers nil :color "default" :letter "bomb"))))

(ert-deftest tome-grammar-rejects-partial-and-extra-words ()
  (dolist (s '("chuck blue" "chuck blue air please" "please chuck blue air" "chuck blue air air"))
    (should-not (tome-test-parse s 'awake))))

(ert-deftest tome-grammar-ambiguous-input-is-rejected ()
  (should-not (tome-test-parse "chuck blue green air" 'awake))
  (should-not (tome-test-parse "chuck take air" 'awake)))

(ert-deftest tome-grammar-asleep-accepts-only-wake ()
  (should (equal (tome-test-parse "wake up" 'asleep) '(:command "wake")))
  (should-not (tome-test-parse "chuck air" 'asleep))
  (should-not (tome-test-parse "sleep now" 'asleep)))

(ert-deftest tome-grammar-custom-wake-phrase ()
  (let ((incant-wake-phrase "hey voxmacs"))
    (should (equal (tome-test-parse "hey voxmacs" 'asleep) '(:command "wake")))
    (should-not (tome-test-parse "wake up" 'asleep))))

(ert-deftest tome-grammar-letter-chars ()
  (should (eq (tome-words-letter-char "air") ?a))
  (should (eq (tome-words-letter-char "ram") ?r))
  (should (eq (tome-words-letter-char "zone") ?z)))

(ert-deftest tome-grammar-protocol-vocabulary-shape ()
  (let ((awake (json-parse-string (json-serialize (incant-grammar-protocol-vocabulary 'awake))
                                  :object-type 'alist :array-type 'list))
        (dictation (json-parse-string (json-serialize (incant-grammar-protocol-vocabulary 'dictation))
                                      :object-type 'alist :array-type 'list))
        (template (lambda (vocabulary id)
                    (seq-find (lambda (tm) (equal (alist-get 'id tm) id)) (alist-get 'templates vocabulary)))))
    (should (equal (alist-get 'schema awake) 1))
    (should (equal (alist-get 'extensions awake) '("meanings/1")))
    (should (equal (funcall template awake "<action> <target>") '((id . "<action> <target>") (text . "<action> <target>"))))
    ;; The helper hears the sleep words itself.
    (should-not (funcall template awake "{sleep now}"))
    (should (equal (alist-get 'chain (funcall template awake "cancel cancel")) "alone"))
    (should (member "[<chain>] <mark>" (alist-get 'primitive (alist-get 'rules awake))))
    (should (alist-get 'position (alist-get 'lists awake)))
    (should-not (alist-get 'roles (alist-get 'meanings awake)))
    (should (equal (alist-get 'actions (alist-get 'meanings awake))
                   (alist-get 'actions (alist-get 'meanings (incant-grammar-vocabulary)))))
    (dolist (base incant-grammar-base-names)
      (should-not (assq (intern base) (alist-get 'lists awake)))
      (should-not (assq (intern base) (alist-get 'rules awake))))
    (should-not (seq-some (lambda (tm) (not (equal (alist-get 'chain tm) "alone"))) (alist-get 'templates dictation)))))

(defun tome-test--shipped-base ()
  "The base vocabulary Incant ships, as `incant base -shipped' prints it."
  (with-temp-buffer
    (unless (zerop (call-process incant-parse-program nil t nil "base" "-shipped"))
      (error "incant base -shipped: %s" (buffer-string)))
    (goto-char (point-min))
    (json-parse-buffer :object-type 'alist :array-type 'list)))

(defun tome-test--vocabulary-file ()
  (json-parse-string (with-temp-buffer
                       (insert-file-contents (expand-file-name "grammar/vocabulary.json" tome-test-tome-dir))
                       (buffer-string))
                     :object-type 'alist :array-type 'list))

(ert-deftest tome-grammar-base-names-are-the-shipped-base ()
  :tags '(incant)
  (let ((base (tome-test--shipped-base)))
    (should (equal incant-grammar-base-names
                   (sort (cons "wake" (mapcar #'symbol-name (append (mapcar #'car (alist-get 'lists base))
                                                                    (mapcar #'car (alist-get 'rules base)))))
                         #'string<)))))

;; The vocabulary file keeps the base's words, which measurement reads.
(ert-deftest tome-grammar-vocabulary-file-has-the-shipped-base ()
  :tags '(incant)
  (let* ((base (tome-test--shipped-base))
         (file (tome-test--vocabulary-file))
         (lists (alist-get 'lists base))
         (words (lambda (list) (mapcar (lambda (e) (alist-get 'words e)) (alist-get list lists))))
         (values (lambda (&rest names)
                   (sort (mapcan (lambda (list)
                                   (mapcar (lambda (e) (cons (alist-get 'words e) (alist-get 'value e)))
                                           (alist-get list lists)))
                                 names)
                         :key #'car)))
         (sorted (lambda (alist) (sort (mapcar (lambda (e) (cons (symbol-name (car e)) (cdr e))) alist) :key #'car))))
    (should (equal (mapcar (lambda (k) (alist-get k base)) '(wake sleep drop separator ender))
                   (list (alist-get 'phrase (alist-get 'wake file)) (alist-get 'sleep file) (alist-get 'drop file)
                         (alist-get 'separator (alist-get 'chain file)) (alist-get 'ender (alist-get 'chain file)))))
    (dolist (list '(letter ordinal zero unit teen tens))
      (should (equal (list list (funcall words list)) (list list (alist-get list (alist-get 'slots file))))))
    (should (equal (funcall values 'letter) (funcall sorted (alist-get 'letters file))))
    (should (equal (funcall values 'ordinal) (funcall sorted (alist-get 'ordinals file))))
    (should (equal (funcall values 'zero 'unit 'teen 'tens) (funcall sorted (alist-get 'numbers file))))
    (dolist (part '(awake dictation))
      (dolist (rule '(small number))
        (when-let* ((alts (alist-get rule (alist-get part (alist-get 'rules file)))))
          (should (equal (list part rule (mapcar (lambda (a) (if (stringp a) a (alist-get 'text a))) (alist-get rule (alist-get 'rules base))))
                         (list part rule alts))))))))

(ert-deftest tome-grammar-base-change ()
  (should-not (incant-grammar-base-change))
  (let ((incant-spoken-forms '(("air" . "alpha") ("chuck" . "remove") ("cancel cancel" . "never mind")
                                ("then" . "and") ("over" . "done")))
        (incant-wake-phrase "Hey Emacs"))
    (should (equal (incant-grammar-base-change)
                   '((wake . "hey emacs") (rename (air . "alpha")))))))

(ert-deftest tome-grammar-sends-what-a-capture-refers-to ()
  (should (equal (incant-grammar--used '("bring <target> to <spot:destination>")
                                        '(("spot" "<place>") ("place" "here")))
                 '("target" "spot" "place"))))

(ert-deftest tome-grammar-spoken-forms-rename-entries ()
  (let* ((chuck-air (tome-test-parse "chuck air" 'awake))
         (incant-spoken-forms '(("air" . "alpha") ("chuck" . "remove") ("cap" . "charlie")
                                 ("start of" . "beginning of") ("scratch that" . "undo that")
                                 ("split" . "window") ("sleep now" . "nap time"))))
    (should (equal (tome-test-parse "remove alpha" 'awake) chuck-air))
    (should-not (tome-test-parse "chuck alpha" 'awake))
    (should-not (tome-test-parse "remove air" 'awake))
    (should (equal (plist-get (tome-test-parse "take beginning of charlie" 'awake) :modifiers)
                   '((:type "start of"))))
    (should (equal (tome-test-parse "no cap" 'dictation) '(:command "no cap")))
    (should (equal (tome-test-parse "undo that" 'awake) '(:command "scratch that")))
    (should-not (tome-test-parse "scratch that" 'awake))
    (should (equal (tome-test-parse "window right" 'awake) '(:command "split right")))
    (should (equal (plist-get (tome-test-parse "take this window two" 'awake) :window) 2))
    (should (equal (tome-test-parse "say air remove" 'awake)
                   '(:command "dictate" :formatter "say" :text "air remove")))
    (let* ((awake (incant-grammar-protocol-vocabulary 'awake))
           (template (lambda (id) (seq-find (lambda (tm) (equal (alist-get 'id tm) id)) (alist-get 'templates awake)))))
      (should (equal (alist-get 'rename (incant-grammar-base-change))
                     '((sleep\ now . "nap time") (air . "alpha") (cap . "charlie"))))
      (should (equal (tome-test-parse "nap time" 'awake) '(:command "sleep now")))
      (should-not (tome-test-parse "sleep now" 'awake))
      (should (seq-contains-p (alist-get 'modifier (alist-get 'lists awake))
                              '((words . "beginning of") (value . "start of"))))
      (should (seq-contains-p (alist-get 'action (alist-get 'lists awake)) '((words . "remove") (value . "chuck"))))
      (should (equal (alist-get 'text (funcall template "{scratch that}")) "{undo that}")))))

(ert-deftest tome-grammar-chain-words-are-as-said ()
  (let ((incant-spoken-forms '(("air" . "alpha") ("chuck" . "remove") ("scratch that" . "undo that"))))
    (should (equal (mapcar #'car (incant-parse-chain "remove alpha then undo that" 'awake))
                   '("remove alpha" "undo that")))))

(ert-deftest tome-grammar-drop-phrase-drops-the-chain ()
  (dolist (text '("say hello cancel cancel" "chuck air cancel cancel" "say hello over chuck air cancel cancel"))
    (should (equal (incant-parse-chain text 'awake) (list (list text :drop t))))))

(ert-deftest tome-sayings-list-only-templates-that-name-the-command ()
  (should (member "<formatter> paste" (incant-grammar-sayings "dictate")))
  (let ((incant-spoken-forms '(("paste" . "yank"))))
    (should (member "<formatter> yank" (incant-grammar-sayings "dictate")))
    (should (equal (tome-test-parse "snake yank" 'awake) '(:command "dictate" :formatter "snake"))))
  (should-not (member "spell that [<formatter>] <letters>" (incant-grammar-sayings "dictate")))
  (should-not (member "<reformat> <formatter> at <target>" (incant-grammar-sayings "dictate")))
  (should (member "<pair> wrap <target>" (incant-grammar-sayings "wrap")))
  (should-not (member "<pair> <wrap> <target>" (incant-grammar-sayings "pair")))
  (should-not (member "pad <symbol>" (incant-grammar-sayings "key"))))
