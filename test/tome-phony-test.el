;;; tome-phony-test.el --- Tests of the phony grammar -*- lexical-binding: t -*-

(require 'ert)
(require 'tome-test-helpers)
(require 'tome-vocabulary)
(require 'incant-grammar)

(ert-deftest tome-vocabulary-file-is-current ()
  "grammar/vocabulary.json is what tools/phony-export.sh writes now."
  (let ((file (make-temp-file "incant-vocabulary" nil ".json")))
    (unwind-protect
        (let ((inhibit-message t))
          (incant-phony-write file)
          (should (equal (with-temp-buffer (insert-file-contents file) (buffer-string))
                         (with-temp-buffer (insert-file-contents (expand-file-name "grammar/vocabulary.json" tome-test-tome-dir)) (buffer-string)))))
      (delete-file file))))

;; Words in slots that never stand in the same place may be shared: a
;; formatter or a paired symbol only starts a command and a scope never
;; does ("sentence", "round"); a plural only follows a number ("skis"); a
;; line mark is in a target and an arrow key is not ("up"); "inside" is a
;; modifier alone or before "car"; an action only starts a command
;; ("comment", "call"); "capital" is a dictation command and a
;; reformatter after "format"; a row command is said alone and a mark
;; only in a target ("mark").  A command's argument only follows its
;; command word.  "wrap" after a snippet is the same action as after a
;; pair.  "type" starts a command for a code type and is a scope in a
;; target.  "paste" after a formatter types the kill; as an action it
;; starts a command.  "funk" starts a command for a function call and is
;; a scope in a target; "dot" alone types "." and before a method calls it.
(defconst tome-test--shared-words
  '(("formatter" . "scope") ("plural" . "scope") ("codeplural" . "codescope")
    ("pair" . "scope") ("pair" . "plural") ("arrow" . "row") ("side" . "modifier")
    ("action" . "codescope") ("callaction" . "codescope")
    ("{capital}" . "reformatter") ("rowcommand" . "mark")
    ("wrap" . "snipwrap") ("{type}" . "codescope") ("paste" . "pasted")
    ("{funk}" . "codescope") ("{dot}" . "symbol"))
  "Pairs of slots or literals that may say the same word.")

(defconst tome-test--argument-slots
  '("vertical" "horizontal" "lineunit" "textunit" "operator" "comparison" "keyword" "codetype"
    "codefunction" "codemethod" "library" "annotation" "exception")
  "Slots said only after their command word, which may share its words.")

(ert-deftest tome-vocabulary-words-are-distinct ()
  "No word is said by two slots or literals that can stand in one place."
  (let* ((file (json-parse-string (with-temp-buffer
                                    (insert-file-contents (expand-file-name "grammar/vocabulary.json" tome-test-tome-dir))
                                    (buffer-string))
                                  :object-type 'alist :array-type 'list))
         (owner (make-hash-table :test #'equal))
         (clashes nil)
         (shared (lambda (a b)
                   (or (member (cons a b) tome-test--shared-words)
                       (member (cons b a) tome-test--shared-words)
                       (member a tome-test--argument-slots)
                       (member b tome-test--argument-slots))))
         (claim (lambda (word by)
                  (let ((prev (gethash word owner)))
                    (when (and prev (not (equal prev by)) (not (funcall shared prev by)))
                      (push (list word prev by) clashes)))
                  (puthash word by owner))))
    (pcase-dolist (`(,slot . ,words) (alist-get 'slots file))
      (unless (eq slot 'abbreviation)   ; a user's list, only ever after "brief"
        (dolist (w words) (funcall claim w (symbol-name slot)))))
    (pcase-dolist (`(,_ . ,templates) (alist-get 'templates file))
      (dolist (tm templates)
        (let ((start 0))
          (while (string-match "{\\([^{}]*\\)}" tm start)
            (let ((literal (string-join (split-string (downcase (match-string 1 tm))) " ")))
              (funcall claim literal (format "{%s}" literal)))
            (setq start (match-end 0))))))
    (should-not clashes)
    (should (= 26 (length (alist-get 'letter (alist-get 'slots file)))))
    (should (= 26 (length (alist-get 'letters file))))))

(require 'phony-stdlib)

(defconst tome-test-user-rules
  '((phony-define-dictionary tome-test-friend '(("Bob" . "Bob") ("sue ellen" . "Sue Ellen")))
    (phony-defun tome-test-greet ("greet" tome-test-friend) :interactive t
      (insert "hello " tome-test-friend))
    (phony-defun tome-test-twice ("twice" tome-test-greet) :interactive t
      (ignore tome-test-greet))
    (phony-defun tome-test-stars ("stars" number) :interactive t
      (insert (make-string number ?*)))
    (phony-defun tome-test-ticks ("ticks" (ticks (+ "tick"))) :interactive t
      (insert (make-string (length ticks) ?.)))
    (phony-defun tome-test-pause ("pause" (ticks (* "tick")) "now") :interactive t
      (insert (format "%d" (length ticks))))
    (phony-defun tome-test-echo ("echo" (word phony--builtin-word) "twice") :interactive t
      (insert word word))
    (phony-defun tome-test-hunt ("hunt" (words phony--builtin-phrase) "backward") :interactive t
      (insert "<" words ">"))
    (phony-defun tome-test-maybe ("maybe" (words (? phony--builtin-phrase)) "done") :interactive t
      (insert "[" (or words "") "]"))
    (phony-defun tome-test-callee ((| (seq "call" (name phony--builtin-phrase)) (nobody "nobody"))) :interactive nil
      (or name nobody))
    (phony-defun tome-test-ring ("ring" tome-test-callee "please") :interactive t
      (insert "(" tome-test-callee ")"))
    (phony-define-open-rule tome-test-fruit)
    (phony-defun tome-test-apple "apple" :contributes-to tome-test-fruit "apple")
    (phony-defun tome-test-pear ("pear" "tree") :contributes-to tome-test-fruit "pear")
    (phony-defun tome-test-plant ("plant" tome-test-fruit) :interactive t
      (insert tome-test-fruit))
    (phony-defun tome-test-many ("many" (_a (| "a" "b" "c" "d" "e" "f" "g" "h")) (_b (| "a" "b" "c" "d" "e" "f" "g" "h"))
                                    (_c (| "a" "b" "c" "d" "e" "f" "g" "h")) (last (| "a" "b" "c" "d" "e" "f" "g" "h")))
      :interactive t
      (insert last)))
  "The user's phony rules of `tome-test-with-user-rules'.")

(ert-deftest tome-vocabulary-rule-with-nested-alternatives ()
  "An incant.el rule's nested alternatives become a rule of their own."
  (unwind-protect
      (progn
        (eval '(incant-rule test-nested (awake) ("pick" (| "up" ("down" "low")))) t)
        (let* ((rules (alist-get 'awake (alist-get 'rules (incant-phony-vocabulary (incant-compat-grammar)))))
               (alternatives (cdr (assoc "test-nested" rules))))
          (should (equal (length alternatives) 1))
          (should (string-match "\\`pick <\\([^>]+\\)>\\'" (aref alternatives 0)))
          (should (equal (cdr (assoc (match-string 1 (aref alternatives 0)) rules)) ["up" "down low"]))))
    (phony-remove-rule 'tome-test-nested)))

(ert-deftest tome-vocabulary-refuses-alternatives-named-alike ()
  (unwind-protect
      (progn
        (eval '(incant-rule test-clash (awake) ("pick" (| "up" "down") (| "left" "right"))) t)
        (cl-letf (((symbol-function 'incant-phony--rule-name) (lambda (prefix _) (concat prefix "same"))))
          (should-error (incant-phony-vocabulary (incant-compat-grammar)))))
    (phony-remove-rule 'tome-test-clash)))

(ert-deftest tome-vocabulary-slot-has-its-dictionarys-words ()
  (let ((defined (phony-dictionary-alist 'tome-action)))
    (unwind-protect
        (progn
          (phony-set-dictionary-alist 'tome-action (append defined '(("zork" . "zork"))))
          (should (equal (cdr (assoc "action" (alist-get 'slots (incant-phony-vocabulary (incant-phony-grammar)))))
                         (vconcat (mapcar #'car defined) '("zork")))))
      (phony-set-dictionary-alist 'tome-action defined))))

(ert-deftest tome-vocabulary-sent-has-a-changed-dictionarys-words ()
  "Without incant.el as phony's engine too."
  (let ((defined (phony-dictionary-alist 'tome-action)))
    (incant-grammar-vocabulary)
    (unwind-protect
        (progn
          (phony-set-dictionary-alist 'tome-action (append defined '(("zork" . "zork"))))
          (should (member "zork" (alist-get 'action (alist-get 'slots (incant-grammar-vocabulary))))))
      (phony-set-dictionary-alist 'tome-action defined))))

(ert-deftest tome-vocabulary-rules-are-said-in-phonys-own-parse ()
  "A user's rule taking one is parsed with no vocabulary's modes on, as
phony and its other engines parse it."
  (unwind-protect
      (progn
        (phony-defun tome-test-repeat ("repeat" (_n tome-number)) :interactive t nil)
        (should (incant-compat-parse-rule '("repeat" "twenty" "three") 'tome-test-repeat
                                           (incant-compat-grammar '(tome)))))
    (phony-remove-rule 'tome-test-repeat)))

(ert-deftest tome-vocabulary-keeps-its-words-when-a-users-rule-is-parsed ()
  "A slot's words said otherwise, at runtime or renamed, stay out of it."
  (let ((before (incant-phony-vocabulary (incant-phony-grammar)))
        (incant-spoken-forms '(("chuck" . "toss"))))
    (unwind-protect
        (progn
          (incant-grammar-set-runtime-slot "symbol" '("zork"))
          (phony-defun tome-test-throw ("throw" (_action tome-action) (_symbol tome-symbol)) :interactive t nil)
          (should (incant-grammar-parse-user 'tome-test-throw "throw toss zork" 'awake))
          (should (equal (incant-phony-vocabulary (incant-phony-grammar)) before)))
      (phony-remove-rule 'tome-test-throw)
      (incant-grammar-unset-runtime-slots '("symbol")))))

(ert-deftest tome-vocabulary-leaves-out-a-disabled-modules-version ()
  (phony-define-module tome-test-module)
  (unwind-protect
      (let ((inhibit-message t)
            (kind (lambda () (assoc "kind" (alist-get 'dictation (alist-get 'rules (incant-phony-vocabulary (incant-phony-grammar))))))))
        (eval '(incant-rule kind (dictation) :role "scope" :versioned t :module tome-test-module scope) t)
        (should-not (funcall kind))
        (phony-enable-module 'tome-test-module)
        (should (equal (funcall kind) '("kind" . ["<scope>"]))))
    (let ((inhibit-message t)) (phony-disable-module 'tome-test-module))
    (phony-remove-rule 'tome-kind@dictation)))

(defmacro tome-test-with-user-rules (&rest body)
  "Run BODY with `tome-test-user-rules' given to the incant.el engine,
their order noted as while incant.el is phony's engine."
  (declare (indent 0))
  `(let ((tracked (incant-compat-track-order t)))
     (unwind-protect
         (progn
           (mapc (lambda (form) (eval form t)) tome-test-user-rules)
           (incant-grammar-sync-user (incant-compat-grammar))
           ,@body)
       (dolist (form (reverse tome-test-user-rules))
         (phony-remove-rule (cadr form)))
       (incant-compat-track-order tracked)
       (incant-grammar-set-user-commands nil))))

(ert-deftest tome-user-phony-rule-runs ()
  (tome-test-with-user-rules
    (tome-test-at "alpha bravo\n" "bravo"
      (tome-test-from-timer "greet sue ellen")
      (should (equal (buffer-string) "alpha hello Sue Ellenbravo\n")))))

(ert-deftest tome-user-phony-rule-is-scratched ()
  (tome-test-with-user-rules
    (tome-test-at "alpha bravo\n" "bravo"
      (tome-test-from-timer "greet bob")
      (should (equal (buffer-string) "alpha hello Bobbravo\n"))
      (tome-test-from-timer "scratch that")
      (should (equal (buffer-string) "alpha bravo\n")))))

(define-minor-mode tome-test-snake-mode "For tests.")

(ert-deftest tome-user-phony-rule-is-said-only-where-it-is-interactive ()
  ;; Elsewhere its words are incant.el's.
  (phony-defun tome-test-chuck "chuck air" :interactive tome-test-snake-mode (insert "_"))
  (unwind-protect
      (progn
        (incant-grammar-sync-user (incant-compat-grammar))
        (tome-test-at "alpha bravo\n" "bravo"
          (tome-test-from-timer "chuck air")
          (should (equal (buffer-string) "bravo\n"))
          (tome-test-snake-mode 1)
          (tome-test-from-timer "chuck air")
          (should (equal (buffer-string) "_bravo\n"))))
    (phony-remove-rule 'tome-test-chuck)
    (incant-grammar-set-user-commands nil)))

(ert-deftest tome-user-phony-rule-error-stops-the-chain ()
  (tome-test-with-user-rules
    (phony-defun tome-test-fail "fail now" :interactive t (error "Boom"))
    (incant-grammar-sync-user (incant-compat-grammar))
    (unwind-protect
        (tome-test-at "alpha bravo\n" "bravo"
          (let (messages)
            (cl-letf (((symbol-function 'message)
                       (lambda (fmt &rest args) (when fmt (push (apply #'format fmt args) messages)))))
              (tome-test-from-timer "fail now then chuck air"))
            (should (seq-some (lambda (m) (string-match-p "\\`incant: Boom" m)) messages)))
          (should (equal (buffer-string) "alpha bravo\n")))
      (phony-remove-rule 'tome-test-fail))))

(ert-deftest tome-user-phony-rules-chain ()
  (tome-test-with-user-rules
    (tome-test-at "alpha bravo\n" "bravo"
      (tome-test-from-timer "chuck air then greet bob")
      (should (equal (buffer-string) "hello Bobbravo\n")))
    (tome-test-at "alpha bravo\n" "bravo"
      (tome-test-from-timer "greet sue ellen then chuck air")
      (should (equal (buffer-string) "hello Sue Ellenbravo\n")))))

(ert-deftest tome-user-phony-rules-chain-together ()
  (tome-test-with-user-rules
    (should (equal (mapcar #'car (incant-parse-chain "greet bob then greet sue ellen" 'awake))
                   '("greet bob" "greet sue ellen")))
    (tome-test-at "alpha bravo\n" "bravo"
      (tome-test-from-timer "greet bob greet sue ellen")
      (should (equal (buffer-string) "alpha hello Bobhello Sue Ellenbravo\n")))))

(ert-deftest tome-user-phony-rule-is-sent-to-the-helper ()
  (tome-test-with-user-rules
    (let ((vocabulary (incant-grammar-protocol-vocabulary 'awake)))
      (should (equal (seq-find (lambda (tm) (equal (alist-get 'id tm) "greet <user-tome-test-friend>"))
                               (alist-get 'templates vocabulary))
                     '((id . "greet <user-tome-test-friend>") (text . "greet <user-tome-test-friend>"))))
      (should (equal (alist-get 'user-tome-test-friend (alist-get 'lists vocabulary)) ["bob" "sue ellen"])))
    (phony-dictionary-put "al" 'tome-test-friend "Al")
    (incant-grammar-sync-user-dictionaries (incant-compat-grammar))
    (should (member "al" (cdr (assoc "user-tome-test-friend" (incant-grammar-slots)))))))

(ert-deftest tome-user-phony-rule-only-runs-awake ()
  (tome-test-with-user-rules
    (with-temp-buffer
      (should-not (incant-parse "greet sue ellen" 'asleep))
      (should (equal (incant-parse "greet sue ellen" 'dictation)
                     '(:command "prose" :text "greet sue ellen")))
      (should (equal (buffer-string) "")))))

(ert-deftest tome-user-phony-rule-takes-free-words-anywhere ()
  (tome-test-with-user-rules
    (tome-test-at "alpha bravo\n" "bravo"
      (tome-test-from-timer "echo banana twice" "hunt the cat backward")
      (should (equal (buffer-string) "alpha bananabanana<the cat>bravo\n")))))

(ert-deftest tome-user-phony-rule-takes-free-words-in-optional-parts-and-rules ()
  (tome-test-with-user-rules
    (tome-test-at "alpha bravo\n" "bravo"
      (tome-test-from-timer "maybe done" "maybe the cat done" "ring call sue please" "ring nobody please")
      (should (equal (buffer-string) "alpha [][the cat](sue)(nobody)bravo\n")))))

(ert-deftest tome-user-phony-rule-using-another-runs ()
  (tome-test-with-user-rules
    (tome-test-at "alpha bravo\n" "bravo"
      (tome-test-from-timer "twice greet bob")
      (should (equal (buffer-string) "alpha hello Bobbravo\n")))))

(ert-deftest tome-user-phony-rule-takes-a-number ()
  (tome-test-with-user-rules
    (tome-test-at "alpha bravo\n" "bravo"
      (tome-test-from-timer "stars twenty three")
      (should (equal (buffer-string) (concat "alpha " (make-string 23 ?*) "bravo\n"))))))

(ert-deftest tome-user-phony-rule-takes-an-open-rule ()
  (tome-test-with-user-rules
    (tome-test-at "alpha bravo\n" "bravo"
      (tome-test-from-timer "plant apple" "plant pear tree")
      (should (equal (buffer-string) "alpha applepearbravo\n")))))

(ert-deftest tome-user-phony-rule-repeats ()
  (tome-test-with-user-rules
    (tome-test-at "alpha bravo\n" "bravo"
      (tome-test-from-timer "ticks tick" (concat "ticks" (apply #'concat (make-list 20 " tick")))
                               "pause now" "pause tick tick now")
      (should (equal (buffer-string) (concat "alpha " (make-string 21 ?.) "02bravo\n"))))))

(ert-deftest tome-user-phony-rule-with-many-alternatives-runs ()
  (tome-test-with-user-rules
    (tome-test-at "alpha bravo\n" "bravo"
      (tome-test-from-timer "many h g f e")
      (should (equal (buffer-string) "alpha ebravo\n")))))

(ert-deftest tome-recursive-user-phony-rule-is-left-out ()
  "phony refuses to export a recursive rule; incant.el leaves it out too."
  (unwind-protect
      (progn
        (phony-defun tome-test-loop ("loop" (? tome-test-loop)) :interactive t
          (ignore tome-test-loop))
        (let ((grammar (incant-compat-grammar)))
          (incant-grammar--refresh-user grammar)
          (should-not (seq-some (lambda (tm) (string-prefix-p "loop" tm))
                                (tome-test-sent-templates 'awake)))
          (should (equal (plist-get (incant-parse "chuck air" 'awake) :action) "chuck"))
          (should (seq-some (lambda (m) (string-search "tome-test-loop" m))
                            (incant-parse-user-warnings grammar)))))
    (phony-remove-rule 'tome-test-loop)
    (incant-grammar-set-user-commands nil)))

(ert-deftest tome-batch-export-warns-of-left-out-rules ()
  "Without the rest of incant.el, as phony's batch export loads it."
  (let ((check '(progn
                  (phony-defun tome-test-loop ("loop" (? tome-test-loop)) :interactive t
                    (ignore tome-test-loop))
                  (prin1 (incant-phony-left-out (incant-compat-grammar))))))
    (with-temp-buffer
      (apply #'call-process (expand-file-name invocation-name invocation-directory) nil t nil
             (append '("-Q" "-batch") (mapcan (lambda (dir) (list "-L" dir)) load-path)
                     (list "-l" "incant-phony" "--eval" (prin1-to-string check))))
      (should (string-search "incant.el leaves out `tome-test-loop'" (buffer-string))))))

(ert-deftest tome-overlap-warnings-are-quick-for-many-user-rules ()
  :tags '(incant)
  (let ((rules (cl-loop for i below 200 collect (intern (format "tome-test-many-%d" i)))))
    (unwind-protect
        (progn
          (cl-loop for rule in rules for i from 0
                   do (eval `(phony-defun ,rule ("take" ,(format "frob%d" i)
                                                ,@(make-list 6 '(| "air" "bat" "cap" "drum" "each" "fine")))
                               :interactive t t)
                            t))
          (phony-defun tome-test-take ("take" (| "air" "bat")) :interactive t t)
          (phony-defun tome-test-please ((words phony--builtin-phrase) "please") :interactive t (ignore words))
          (let ((start (float-time)))
            (cl-letf (((symbol-function 'display-warning) #'ignore))
              (incant-grammar-sync-user (incant-compat-grammar) t))
            ;; `incant lint' looks for overlaps while Emacs runs on.
            (should (< (- (float-time) start) 1)))
          (let ((start (float-time)))
            (should (seq-some (lambda (m) (string-search "tome-test-take" m))
                              (tome-test-overlap-warnings)))
            ;; About 1 s on a fast machine; the slowest CI runner is 3x slower.
            (should (< (- (float-time) start) 20))))
      (mapc #'phony-remove-rule (append '(tome-test-take tome-test-please) rules))
      (incant-grammar-set-user-commands nil))))

(ert-deftest tome-mode-gives-phony-back-its-engine ()
  (let ((engine phony-recognition-engine)
        (evaluate phony-ast-evaluation-function)
        (mode phony-mode))
    (cl-letf (((symbol-function 'incant--stop) #'ignore))
      (unwind-protect
          (progn
            (incant-mode 1)
            (incant-mode 1)
            (should (eq phony-recognition-engine 'incant)))
        (incant-mode -1)))
    (should (eq phony-recognition-engine engine))
    (should (eq phony-ast-evaluation-function evaluate))
    (should (eq phony-mode mode))))

(defmacro tome-test-with-frob (&rest body)
  "Run BODY with the user's command frob, which upcases its targets."
  (declare (indent 0))
  `(unwind-protect
       (progn
         (phony-defun tome-test-frob ("frob" (target tome-target)) :interactive t
           (dolist (region (tome-regions target)) (upcase-region (car region) (cdr region))))
         (incant-grammar-sync-user (incant-compat-grammar))
         ,@body)
     (phony-remove-rule 'tome-test-frob)
     (incant-grammar-set-user-commands nil)))

(ert-deftest tome-user-phony-rule-on-targets ()
  (tome-test-with-frob
    (should (seq-contains-p (tome-test-sent-templates 'awake) "frob <target>"))
    (tome-test-at "alpha bravo charlie\n" "charlie"
      (tome-test-from-timer "frob air")
      (should (equal (buffer-string) "ALPHA bravo charlie\n"))
      (tome-test-from-timer "scratch that")
      (should (equal (buffer-string) "alpha bravo charlie\n"))
      (tome-test-from-timer "frob air and blue bomb")
      (should (equal (buffer-string) "ALPHA BRAVO charlie\n")))))

(ert-deftest tome-user-phony-rule-on-a-missing-target-is-refused ()
  (tome-test-with-frob
    (tome-test-at "alpha bravo\n" "bravo"
      (let (messages)
        (cl-letf (((symbol-function 'message)
                   (lambda (fmt &rest args) (when fmt (push (apply #'format fmt args) messages)))))
          (tome-test-from-timer "frob red cap then chuck air"))
        (should (member "incant: no red hat on cap (command 1 of 2; 1 dropped)" messages)))
      (should (equal (buffer-string) "alpha bravo\n")))))

(ert-deftest tome-user-phony-rules-use-the-cursorless-api ()
  "Users' commands on targets as Cursorless's Talon API writes them, each
one voice command."
  (unwind-protect
      (progn
        (phony-defun tome-test-parrot ("parrot" (target tome-target)) :interactive t
          (insert "<" (tome-get-text target) ">"))
        (phony-defun tome-test-count ("count" (target tome-target)) :interactive t
          (insert (format "%d" (length (tome-get-text-list target)))))
        (phony-defun tome-test-scrap ("scrap" (target tome-target)) :interactive t
          (tome-command "chuck" target))
        (phony-defun tome-test-stamp ("stamp" (destination tome-destination)) :interactive t
          (tome-insert destination "!"))
        (phony-defun tome-test-shout ("shout" (target tome-target)) :interactive t
          (tome-reformat target "all cap")
          (tome-insert (list :position "after" :target target) "?"))
        (incant-grammar-sync-user (incant-compat-grammar))
        (should (seq-contains-p (tome-test-sent-templates 'awake)
                                "stamp <position> <target>"))
        (tome-test-at "alpha bravo charlie\n" "charlie"
          (tome-test-from-timer "parrot air and blue bomb" "count air and blue bomb")
          (should (equal (buffer-string) "alpha bravo <alpha bravo>2charlie\n"))
          (tome-test-from-timer "scrap blue bomb")
          (should (equal (buffer-string) "alpha <alpha bravo>2charlie\n"))
          (tome-test-from-timer "scratch that")
          (should (equal (buffer-string) "alpha bravo <alpha bravo>2charlie\n"))
          (tome-test-from-timer "stamp after air")
          (should (equal (buffer-string) "alpha ! bravo <alpha bravo>2charlie\n"))
          (tome-test-from-timer "shout blue bomb")
          (should (equal (buffer-string) "alpha ! BRAVO ? <alpha bravo>2charlie\n"))
          (tome-test-from-timer "scratch that")
          (should (equal (buffer-string) "alpha ! bravo <alpha bravo>2charlie\n"))))
    (dolist (rule '(tome-test-parrot tome-test-count tome-test-scrap tome-test-stamp tome-test-shout))
      (phony-remove-rule rule))
    (incant-grammar-set-user-commands nil)))

(defmacro tome-test-with-target-provider (provider &rest body)
  "Run BODY with PROVIDER, a `phony-defun' form, defined and said."
  (declare (indent 1))
  `(unwind-protect
       (progn
         ,provider
         (incant-grammar-sync-user (incant-compat-grammar))
         ,@body)
     (phony-remove-rule ',(cadr provider))
     (incant-grammar-sync-user (incant-compat-grammar))))

(ert-deftest tome-user-target-provider-replaces-tome-s ()
  "A user's provider of `tome-target' is what every action and the
Cursorless-shaped API take; removing it brings Tome's back."
  (unwind-protect
      (progn
        (phony-defun tome-test-scrap ("scrap" (target tome-target)) :interactive t
          (tome-command "chuck" target))
        (tome-test-with-target-provider
            (phony-defun tome-test-target ("whole" (| (line "line here") (word "word there")))
              :provides tome-target :interactive nil
              (ignore word)
              (list :modifiers (list (list :type "containing" :scope (if line "line" "token")))
                    :mark "this"))
          (tome-test-at "alpha bravo\ncharlie delta\n" "delta"
            (tome-test-from-timer "chuck whole line here")
            (should (equal (buffer-string) "alpha bravo\n"))
            (tome-test-from-timer "scratch that")
            (should (equal (buffer-string) "alpha bravo\ncharlie delta\n"))
            (tome-test-from-timer "scrap whole word there")
            (should (equal (buffer-string) "alpha bravo\ncharlie\n"))
            (should-not (incant-parse "chuck air" 'awake))))
        (tome-test-at "alpha bravo\n" "bravo"
          (should-not (incant-parse "chuck whole line here" 'awake))
          (tome-test-from-timer "scrap air")
          (should (equal (buffer-string) "bravo\n"))))
    (phony-remove-rule 'tome-test-scrap)
    (incant-grammar-set-user-commands nil)))

(ert-deftest tome-user-target-provider-is-read-in-the-vocabulary-heard ()
  "A provider that takes a versioned rule is read with the version of the
vocabulary its words were heard in."
  (tome-test-with-target-provider
      (phony-defun tome-test-target ("whole" (_kind tome-kind)) :provides tome-target :interactive nil
        (list :modifiers (list (list :type "containing" :scope "line")) :mark "this"))
    (let ((command (incant-parse "chuck whole funk" 'code)))
      (should command)
      (should-not (plist-get command :refused)))))

(ert-deftest tome-user-target-provider-of-another-shape-is-left-out ()
  "A provider of `tome-target' whose value is not a target plist is
left out at export, with a warning, and Tome's targets stay."
  (tome-test-with-target-provider
      (phony-defun tome-test-target ("over" "yonder") :provides tome-target :interactive nil 42)
    (should (seq-some (lambda (w) (string-search "incant.el leaves out `tome-test-target'" w))
                      (incant-parse-user-warnings (incant-compat-grammar))))
    (should (incant-parse "chuck air" 'awake))
    (should-not (incant-parse "chuck over yonder" 'awake))))

(ert-deftest tome-user-phony-rules-undo-and-redo ()
  (unwind-protect
      (progn
        (phony-defun tome-test-oops "oops" :interactive t (incant-undo))
        (phony-defun tome-test-again "again" :interactive t (incant-redo))
        (incant-grammar-sync-user (incant-compat-grammar))
        (tome-test-at "alpha bravo charlie\n" "charlie"
          (tome-test-from-timer "chuck air" "chuck blue bomb" "oops")
          (should (equal (buffer-string) "bravo charlie\n"))
          (tome-test-from-timer "again")
          (should (equal (buffer-string) "charlie\n"))
          (tome-test-from-timer "oops" "oops")
          (should (equal (buffer-string) "alpha bravo charlie\n"))))
    (dolist (rule '(tome-test-oops tome-test-again))
      (phony-remove-rule rule))
    (incant-grammar-set-user-commands nil)))

(ert-deftest tome-scratch-in-a-user-commands-prompt-undoes-the-prompts-command ()
  (let ((answer (lambda ()
                  (tome-test-from-timer "say beta" "scratch that")
                  (setq unread-command-events (append unread-command-events '(?\r))))))
    (unwind-protect
        (progn
          (phony-defun tome-test-ask "ask me" :interactive t (insert (read-string "word: ")))
          (incant-grammar-sync-user (incant-compat-grammar))
          (tome-test-at "alpha bravo charlie\n" "charlie"
            (tome-test-from-timer "chuck air")
            (add-hook 'minibuffer-setup-hook answer 90)
            (tome-test-from-timer "ask me")
            (should (equal (buffer-string) "bravo charlie\n"))))
      (remove-hook 'minibuffer-setup-hook answer)
      (phony-remove-rule 'tome-test-ask)
      (incant-grammar-set-user-commands nil))))

(ert-deftest tome-user-phony-rule-overrides-command-set-words ()
  "A user's command taking a command set's words runs instead of it,
with a warning naming both; one with words of its own has none."
  :tags '(incant)
  (unwind-protect
      (progn
        (phony-define-dictionary tome-test-hat '(("air" . "air") ("bomb" . "bomb")))
        (phony-defun tome-test-take ("take" tome-test-hat) :interactive t
          (insert "took " tome-test-hat))
        (phony-defun tome-test-own "frobnicate wildly" :interactive t (insert "own"))
        (incant-grammar-sync-user (incant-compat-grammar))
        (tome-test-at "alpha bravo\n" "bravo"
          (tome-test-from-timer "take air")
          (should (equal (buffer-string) "alpha took airbravo\n")))
        (let ((messages (tome-test-overlap-warnings)))
          (should (member "`tome-test-take' takes the words of the command set's `take', \"take air\", and runs instead of it"
                          messages))
          (should-not (seq-some (lambda (m) (string-search "tome-test-own" m)) messages))))
    (dolist (rule '(tome-test-take tome-test-own tome-test-hat))
      (phony-remove-rule rule))
    (incant-grammar-set-user-commands nil)))

(ert-deftest tome-user-rule-overlaps-are-found-with-renamed-base-words ()
  "A user's rule taking a command's words as the user renamed the base's
is warned of; one with the words before the rename is not."
  :tags '(incant)
  (let ((incant-spoken-forms '(("three" . "tree"))))
    (unwind-protect
        (progn
          (phony-defun tome-test-tree "repeat that tree" :interactive t t)
          (phony-defun tome-test-three "repeat that three" :interactive t t)
          (incant-grammar-sync-user (incant-compat-grammar))
          (let ((messages (tome-test-overlap-warnings)))
            (should (seq-some (lambda (m) (string-search "`tome-test-tree' takes the words" m)) messages))
            (should-not (seq-some (lambda (m) (string-search "tome-test-three" m)) messages))))
      (phony-remove-rule 'tome-test-tree)
      (phony-remove-rule 'tome-test-three)
      (incant-grammar-set-user-commands nil))))

(defmacro tome-test-with-mode (&rest body)
  "Run BODY with `incant-mode' on, its helper not started."
  (declare (indent 0))
  `(cl-letf (((symbol-function 'incant--stop) #'ignore))
     (unwind-protect
         (progn (incant-mode 1) ,@body)
       (incant-mode -1))))

(ert-deftest tome-provides-phony-stdlib-interfaces ()
  "A user's rule taking phony-stdlib's letter or ordinal is said with
incant.el's words while incant.el is phony's engine, and with phony-stdlib's
after."
  (unwind-protect
      (progn
        (phony-defun tome-test-spell ("monogram" letter) :interactive t (insert letter))
        (phony-defun tome-test-rank ("rank" ordinal) :interactive t (insert (format "%d" ordinal)))
        (tome-test-with-mode
          (tome-test-at "alpha bravo\n" "bravo"
            (tome-test-from-timer "monogram bomb" "rank twelfth")
            (should (equal (buffer-string) "alpha b12bravo\n"))
            (should (seq-contains-p (tome-test-sent-templates 'awake)
                                    "monogram <letter>"))))
        (should (incant-compat-parse-rule '("monogram" "bat") 'tome-test-spell (incant-compat-grammar)))
        (should-not (incant-compat-parse-rule '("monogram" "bomb") 'tome-test-spell (incant-compat-grammar))))
    (phony-remove-rule 'tome-test-spell)
    (phony-remove-rule 'tome-test-rank)))

(ert-deftest tome-user-letter-provider-wins ()
  (unwind-protect
      (progn
        (phony-define-dictionary tome-test-letters :provides letter '(("alef" . ?a)))
        (phony-defun tome-test-spell ("monogram" letter) :interactive t (insert letter))
        (tome-test-with-mode
          (tome-test-at "alpha bravo\n" "bravo"
            (tome-test-from-timer "monogram alef")
            (should (equal (buffer-string) "alpha abravo\n"))
            (should-not (incant-parse "monogram air" 'awake)))))
    (phony-remove-rule 'tome-test-spell)
    (phony-remove-rule 'tome-test-letters)))

(defun tome-test-phony-idle ()
  "Run the idle timers phony has set, as when Emacs goes idle."
  (dolist (timer (copy-sequence timer-idle-list))
    (let ((function (timer--function timer)))
      (when (and (symbolp function) (string-prefix-p "phony-" (symbol-name function)))
        (timer-event-handler timer)))))

(ert-deftest tome-phony-export-says-user-rules-and-new-words ()
  "phony's export gives incant.el the user's rules, and a word added to their
dictionary is heard on the next sync."
  (unwind-protect
      (tome-test-with-mode
        (phony-define-dictionary tome-test-pal '(("ann" . "Ann")))
        (phony-defun tome-test-hail ("hail" tome-test-pal) :interactive t (insert tome-test-pal))
        (tome-test-phony-idle)
        (should (seq-contains-p (tome-test-sent-templates 'awake)
                                "hail <user-tome-test-pal>"))
        (phony-dictionary-put "zed" 'tome-test-pal "Zed")
        (tome-test-phony-idle)
        (should (member "zed" (cdr (assoc "user-tome-test-pal" (incant-grammar-slots))))))
    (phony-remove-rule 'tome-test-hail)
    (phony-remove-rule 'tome-test-pal)
    (incant-grammar-set-user-commands nil)))

(ert-deftest tome-user-rules-chain-with-free-words ()
  (tome-test-with-user-rules
    (should (equal (mapcar #'car (incant-parse-chain "greet bob hunt the cat backward" 'awake))
                   '("greet bob" "hunt the cat backward")))
    (tome-test-at "alpha bravo\n" "bravo"
      (tome-test-from-timer "greet bob hunt the cat backward")
      (should (equal (buffer-string) "alpha hello Bob<the cat>bravo\n")))))

(ert-deftest tome-user-rules-keep-their-order-after-one-is-removed ()
  (let ((names '(tome-test-one tome-test-two tome-test-three))
        (ours (lambda ()
                (seq-filter (lambda (template) (string-prefix-p "zork " template))
                            (tome-test-sent-templates 'awake)))))
    (unwind-protect
        (tome-test-with-mode
          (phony-defun tome-test-one "zork one" :interactive t t)
          (phony-defun tome-test-two "zork two" :interactive t t)
          (phony-remove-rule 'tome-test-one)
          (phony-defun tome-test-three "zork three" :interactive t t)
          (incant-grammar-sync-user (incant-compat-grammar))
          (should (equal (funcall ours) '("zork two" "zork three")))
          (phony-defun tome-test-one "zork one" :interactive t t)
          (incant-grammar-sync-user (incant-compat-grammar))
          (should (equal (funcall ours) '("zork two" "zork three" "zork one"))))
      (mapc #'phony-remove-rule names)
      (incant-grammar-set-user-commands nil))))

(ert-deftest tome-user-rules-with-the-same-words-run-in-their-modes ()
  (unwind-protect
      (progn
        (phony-defun tome-test-text-run "zork run" :interactive text-mode (insert "text"))
        (phony-defun tome-test-prog-run "zork run" :interactive prog-mode (insert "prog"))
        (incant-grammar-sync-user (incant-compat-grammar))
        (tome-test-at "x\n" "\n"
          (prog-mode)
          (tome-test-from-timer "zork run")
          (text-mode)
          (tome-test-from-timer "zork run")
          (should (equal (buffer-string) "xprogtext\n"))))
    (phony-remove-rule 'tome-test-text-run)
    (phony-remove-rule 'tome-test-prog-run)
    (incant-grammar-set-user-commands nil)))

(ert-deftest tome-user-rule-warnings-without-the-helper-are-quick ()
  "With no user rule to check, or no helper to check with, the warnings
need no parse."
  (let ((start (float-time))
        (got 'waiting))
    (incant-parse-user-overlaps nil (lambda (overlaps) (setq got overlaps)))
    (should-not got)
    (should (< (- (float-time) start) 1)))
  (unwind-protect
      (progn
        (phony-defun tome-test-hail "hail chuck air" :interactive t t)
        (let ((incant-parse-program "/nonexistent/voiced")
              (incant-program nil))
          (should-not (incant-parse-user-warnings (incant-compat-grammar)))
          (should-not (tome-test-overlap-warnings))))
    (phony-remove-rule 'tome-test-hail)
    (incant-grammar-set-user-commands nil)))

(ert-deftest tome-user-rule-follows-mode-changes ()
  (unwind-protect
      (with-temp-buffer
        (phony-defun tome-test-prose "zork prose" :interactive text-mode (insert "prose"))
        (text-mode)
        (incant-grammar-sync-user (incant-compat-grammar))
        (should (plist-get (incant-parse "zork prose" 'awake) :phony))
        (fundamental-mode)
        (should-not (plist-get (incant-parse "zork prose" 'awake) :phony))
        (text-mode)
        (should (plist-get (incant-parse "zork prose" 'awake) :phony)))
    (phony-remove-rule 'tome-test-prose)
    (incant-grammar-set-user-commands nil)))

(ert-deftest tome-user-rule-named-as-a-command-set-rule-was-is-the-users ()
  "It stays out of incant.el's vocabulary file."
  (unwind-protect
      (progn
        (incant-compat-define 'tome-test-mine (incant-compat-rule-properties 'tome-awake/action-target) 'incant)
        (phony-defun tome-test-mine "zork mine" :interactive t t)
        (should-not (string-search "zork mine" (format "%S" (incant-phony-vocabulary (incant-compat-grammar))))))
    (phony-remove-rule 'tome-test-mine)))

(ert-deftest tome-user-rule-naming-an-undefined-rule-is-left-out ()
  (unwind-protect
      (progn
        (phony-define-dictionary tome-test-pal '(("ann" . "Ann")))
        (phony-defun tome-test-hail ("hail" tome-test-pal) :interactive t (insert tome-test-pal))
        (phony-remove-rule 'tome-test-pal)
        (tome-test-with-mode
          (tome-test-phony-idle)
          (should (incant-parse "chuck air" 'awake))
          (should (seq-find (lambda (warning) (string-search "tome-test-pal" warning))
                            (incant-parse-user-warnings (incant-compat-grammar))))))
    (phony-remove-rule 'tome-test-hail)
    (incant-grammar-set-user-commands nil)))

(ert-deftest tome-user-rule-anchored-at-the-end-keeps-the-chain-rules ()
  (unwind-protect
      (progn
        (phony-defun tome-test-end "zork end" :interactive t :anchor-end t t)
        (incant-grammar-sync-user (incant-compat-grammar))
        (should (equal (mapcar #'car (incant-parse-chain "chuck air zork end" 'awake))
                       '("chuck air" "zork end")))
        (should-not (equal (mapcar #'car (incant-parse-chain "say hello there zork end" 'awake))
                           '("say hello there" "zork end"))))
    (phony-remove-rule 'tome-test-end)
    (incant-grammar-set-user-commands nil)))

(ert-deftest tome-user-rule-anchored-at-the-beginning-only-starts-a-chain ()
  (unwind-protect
      (progn
        (phony-defun tome-test-begin "zork begin" :interactive t :anchor-beginning t t)
        (incant-grammar-sync-user (incant-compat-grammar))
        (should (equal (mapcar #'car (incant-parse-chain "zork begin chuck air" 'awake))
                       '("zork begin" "chuck air")))
        (should-not (incant-parse-chain "chuck air zork begin" 'awake)))
    (phony-remove-rule 'tome-test-begin)
    (incant-grammar-set-user-commands nil)))

(ert-deftest tome-parsing-leaves-phonys-own-parsing-as-it-was ()
  "incant.el ignores case, phony's own parse does not; dictionary words said
in another case match either way they were first parsed."
  (tome-test-with-mode
    (tome-test-with-user-rules
      (tome-test-phony-idle)
      (with-temp-buffer
        (phony-evaluate "greet Bob")
        (should (equal (buffer-string) "hello Bob")))
      (should (equal (mapcar #'car (incant-parse-chain "greet bob" 'awake)) '("greet bob")))
      (with-temp-buffer
        (should-not (phony-evaluate "greet bob"))
        (should (equal (buffer-string) ""))))))

(provide 'tome-phony-test)
