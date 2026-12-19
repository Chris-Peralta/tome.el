;;; tome-define.el --- Tome's words, as phony rules with meanings -*- lexical-binding: t -*-

;; SPDX-License-Identifier: AGPL-3.0-or-later

;;; Commentary:

;; `tome-slot', `tome-rule' and `tome-template' define Tome's words as
;; phony rules and note each rule's meanings, newest first, in
;; `tome-define--rules'; `tome-vocabulary-data' sets the rest.
;; `tome-define-vocabulary' gives them in the shape a voice front end
;; reads.

;;; Code:

(require 'cl-lib)
(require 'phony)

(defvar tome-define--rules nil
  "Alist of (NAME . MEANINGS) of every rule defined here, newest first.
MEANINGS has :module when the rule is not in Tome's module.")

(defvar tome-define--data nil
  "Plist of the vocabulary's settings that are not rules.")

(defun tome-define--rule (name properties module)
  "Note the rule NAME with PROPERTIES, of MODULE."
  (let ((meanings (if (eq module (tome-define-module)) properties (append properties (list :module module)))))
    (if-let* ((entry (assq name tome-define--rules)))
        (setcdr entry meanings)
      (push (cons name meanings) tome-define--rules))))

(eval-and-compile
  (defvar tome-define--set '("tome-" . tome)
    "(PREFIX . MODULE): the prefix of the rules' names and their module.")

  (defun tome-define--prefix () (car tome-define--set))

  (defun tome-define-module ()
    "The phony module of Tome's definitions."
    (cdr tome-define--set)))

(defmacro tome-vocabulary-data (&rest plist)
  "Set the vocabulary's settings that are not rules to PLIST, and define
the chain's separator and ender as commands under the chain mode."
  (let* ((chain (plist-get plist :chain))
         (module (tome-define-module))
         (separator (intern (concat (tome-define--prefix) "chain/separator")))
         (ender (intern (concat (tome-define--prefix) "chain/ender"))))
    `(progn
       (phony-define-module ,module)
       (setq tome-define--data ',plist)
       (tome-define--rule ',separator nil ',module)
       (phony-defun ,separator ,(plist-get chain :separator)
         :module ,module :interactive (,(tome-define-chain-mode))
         nil)
       (tome-define--rule ',ender nil ',module)
       (phony-defun ,ender ,(plist-get chain :ender)
         :module ,module :interactive (,(tome-define-chain-mode))
         nil))))

(defconst tome-define--file
  (expand-file-name "grammar/vocabulary.json" (file-name-directory (or load-file-name buffer-file-name)))
  "The vocabulary these definitions export to.")

(defvar tome-define--exported nil "The vocabulary file, once read.")

(defun tome-vocabulary-get (&rest path)
  "The value at PATH, symbols, of the vocabulary these definitions
export, as `json-parse-buffer' reads it into alists and lists."
  (let ((v (with-memoization tome-define--exported
             (with-temp-buffer
               (insert-file-contents tome-define--file)
               (json-parse-buffer :object-type 'alist :array-type 'list)))))
    (dolist (k path v)
      (setq v (alist-get k v)))))

(defun tome-word-slots (word)
  "The slots of the vocabulary whose words hold WORD, as symbols."
  (let (slots)
    (pcase-dolist (`(,slot . ,words) (tome-vocabulary-get 'slots))
      (when (member word words) (push slot slots)))
    (nreverse slots)))

(defun tome-normalize (text)
  "TEXT in lower case, its words joined by single spaces."
  (string-join (split-string (downcase text)) " "))

(defun tome-define-vocabulary ()
  "The vocabulary: its settings, :module, :prefix and :rules oldest first."
  (append (list :module (tome-define-module) :prefix (tome-define--prefix)
                :rules (reverse tome-define--rules))
          tome-define--data))

(eval-and-compile
  (defun tome-define-symbol (name)
    "The phony rule for the slot or rule NAME, a string or symbol."
    (intern (format "%s%s" (tome-define--prefix) name)))

  (defun tome-define-literal-symbol (literal)
    "The phony dictionary for the renamable LITERAL, a string."
    (intern (format "%sliteral/%s" (tome-define--prefix) (string-replace " " "-" literal))))

  (defun tome-define--split (args)
    "Split ARGS into (KEYWORDS . REST): its leading keyword pairs and the rest."
    (let (keywords)
      (while (keywordp (car args))
        (push (pop args) keywords)
        (push (pop args) keywords))
      (cons (nreverse keywords) args)))

  (defun tome-define--bind (pattern plain specs)
    "PATTERN with every element bound to an argument, for `phony-defun'.
Strings in PLAIN, or every string when PLAIN is t, are plain words; other
strings are renamable literals.  SPECS is a cons whose car collects, newest
first, what each argument is: (:ref . NAME), (:literal . STRING), (:word
. STRING) or (:text)."
    (cl-flet ((arg (spec form)
                (push spec (car specs))
                (list (intern (format "x%d" (1- (length (car specs))))) form)))
      (pcase pattern
        ('text (arg '(:text) 'phony--builtin-phrase))
        ((pred symbolp) (arg (cons :ref (symbol-name pattern)) (tome-define-symbol pattern)))
        ((pred stringp)
         (if (or (eq plain t) (member pattern plain))
             (arg (cons :word pattern) pattern)
           (arg (cons :literal pattern) (tome-define-literal-symbol pattern))))
        ;; (? ...) reads as (32 ...).
        (`(,(or ?\s '\?) . ,rest) `(\? ,@(mapcar (lambda (p) (tome-define--bind p plain specs)) rest)))
        (`(| . ,rest) `(| ,@(mapcar (lambda (p) (tome-define--bind p plain specs)) rest)))
        (_ `(seq ,@(mapcar (lambda (p) (tome-define--bind p plain specs)) pattern))))))

  (defun tome-define--defun (name pattern plain properties module options &optional value)
    "A `phony-defun' of NAME in MODULE matching PATTERN, a list of
elements, whose value is its bindings, or VALUE, a function, of them.
PLAIN is as for `tome-define--bind'; PROPERTIES are its meanings and
OPTIONS more keyword arguments."
    (let* ((specs (list nil))
           (bound (mapcar (lambda (p) (tome-define--bind p plain specs)) pattern))
           (args (cl-loop for i below (length (car specs)) collect (intern (format "x%d" i)))))
      `(progn
         ,@(seq-keep (pcase-lambda (`(,kind . ,literal))
                       (when (eq kind :literal)
                         (let ((symbol (tome-define-literal-symbol literal)))
                           `(unless (plist-get (cdr (assq ',symbol tome-define--rules)) :literal)
                              (tome-define--rule ',symbol '(:literal ,literal) ',(tome-define-module))
                              (phony-define-dictionary ,symbol
                                :module ,(tome-define-module)
                                (tome-define--entries '(,literal)))))))
                     (car specs))
         (tome-define--rule ',name ',properties ',module)
         (phony-defun ,name ,bound
           :module ,module
           ,@options
           ,(let ((bindings `(tome-define--bindings ,(vconcat (reverse (car specs))) (list ,@args))))
              (if value `(funcall #',value ,bindings) bindings)))))))

(defun tome-define--bindings (specs values)
  "The bindings of a match whose arguments, described by SPECS, have
VALUES, nil for those not matched.  A slot's value is its entry, a
rule's its bindings."
  (cl-loop for spec across specs for value in values
           when value
           append (pcase spec
                    (`(:ref . ,name) (list (cons name value)))
                    (`(:literal . ,literal) (list (cons (concat "{" literal "}") literal)))
                    ('(:text) (list (cons "text" value))))))

(defun tome-define--entries (entries)
  "A dictionary alist for the slot ENTRIES: each said as itself."
  (mapcar (lambda (entry) (cons entry entry)) entries))

(defmacro tome-slot (name &rest args)
  "Define the slot NAME, a dictionary of words.  ARGS are keywords, then
the words.  Keywords give the slot's meanings (see `tome-rule'):
  :action t        its word names the action
  :command STRING  it names the command: STRING, or its word when \"\"
  :field STRING    its word fills the command's field STRING
  :role STRING     what the command set's reader takes it for
  :copy-of SLOT    it has SLOT's words, and is emptied apart from it"
  (declare (indent 1))
  (pcase-let ((`(,keywords . ,words) (tome-define--split args)))
    `(progn
       (tome-define--rule ',(tome-define-symbol name) ',keywords ',(tome-define-module))
       (phony-define-dictionary ,(tome-define-symbol name)
         :module ,(tome-define-module)
         ,(if-let* ((original (plist-get keywords :copy-of)))
              `(phony-dictionary-alist ',(tome-define-symbol original))
            `(tome-define--entries ',words))))))

(defmacro tome-rule (name parts &rest args)
  "Define rule NAME of the vocabulary PARTS, a list of symbols.  ARGS are
keywords, then the rule's alternatives, each a pattern element or a list
of them in sequence.  An element is a slot or rule name, `text' for free
words, a string of plain words, (? ELEMENTS...) for optional ones or (|
ALTERNATIVES...).  Keywords give its meanings:
  :target STRING   it is a target, which takes the words of slot STRING,
                   or none when \"\"
  :command STRING  it names the command, as for `tome-slot'
  :field STRING    it fills the command's field STRING
  :role STRING     as for `tome-slot'
  :versioned t     each part has its own version of NAME, the first part
                   of a vocabulary winning
  :interface t     NAME is a phony interface, which a user's provider
                   replaces; the alternatives are its default provider,
                   NAME/default, and are what the vocabulary says
  :value FUNCTION  the rule's value is FUNCTION of its bindings
  :module MODULE   the phony module it is in, by default the command set's.
                   While MODULE is disabled a versioned rule's version is
                   left out of the export; any other rule is not"
  (declare (indent 2))
  (pcase-let* ((`(,keywords . ,alternatives) (tome-define--split args))
               (versioned (plist-get keywords :versioned))
               (interface (plist-get keywords :interface))
               (module (or (plist-get keywords :module) (tome-define-module)))
               (symbol (tome-define-symbol name))
               (version (if versioned (intern (format "%s@%s" symbol (car parts))) symbol))
               (properties (cl-loop for (k v) on keywords by #'cddr
                                    unless (memq k '(:versioned :module :interface :value)) append (list k v)))
               (pattern (if (cdr alternatives)
                            (list (cons '| (mapcar (lambda (a) (if (consp a) a (list a))) alternatives)))
                          (if (consp (car alternatives)) (car alternatives) alternatives)))
               (modes `(global ,@(mapcar #'tome-define-part-mode parts))))
    (when (and versioned interface)
      (error "tome: rule %s cannot be both versioned and an interface" name))
    (if interface
        (let ((provider (intern (format "%s/default" symbol))))
          `(progn
             ,(tome-define--defun provider pattern t `(:provider-of ,symbol) module
                                    `(:interactive nil :mode ,modes) (plist-get keywords :value))
             (tome-define--rule ',symbol '(:provider ,provider ,@properties) ',module)
             (phony-define-interface ,symbol :module ,module :default ,provider :mode ,modes)))
    `(progn
       ,@(when versioned
           `((unless (assq ',symbol tome-define--rules)
               (tome-define--rule ',symbol nil ',(tome-define-module))
               (phony-define-open-rule ,symbol :module ,(tome-define-module)))))
       ,(tome-define--defun
         version
         pattern
         t
         properties
         module
         `(:interactive nil
           ,@(if versioned
                 `(:contributes-to ,symbol :mode (,version))
               ;; Always active, as phony's own rules: the parts are only read.
               `(:mode ,modes)))
         (plist-get keywords :value))))))

(eval-and-compile
  (defun tome-define-part-mode (part)
    "The pseudo-mode of the vocabulary PART, a symbol: PREFIXvocabulary-PART."
    (intern (format "%svocabulary-%s" (tome-define--prefix) part)))

  (defun tome-define-chain-mode ()
    "The pseudo-mode the chain's separator and ender are said under: PREFIXchain."
    (intern (concat (tome-define--prefix) "chain")))

  (defun tome-define--slug (pattern)
    "PATTERN's words and names, joined by dashes."
    (mapconcat (lambda (p)
                 (pcase p
                   ((pred stringp) (string-replace " " "-" p))
                   ((pred symbolp) (symbol-name p))
                   (`(,(or ?\s '\? '|) . ,rest) (tome-define--slug rest))
                   (_ (tome-define--slug p))))
               pattern "-")))

(defmacro tome-template (part pattern &rest keywords)
  "Define a template of the vocabulary PART: a command matching PATTERN,
a list of elements as for `tome-rule'.  Its strings are renamable
literals, which name the command when nothing before them does, except
the plain words listed in the keyword :plain.  The keyword :module names
its phony module, by default the command set's.  The rule is named
PART/WORDS after the command set's prefix, WORDS its pattern's words and
names."
  (declare (indent 1))
  (tome-define--defun (intern (format "%s%s/%s" (tome-define--prefix) part (tome-define--slug pattern)))
                        pattern (plist-get keywords :plain)
                        (when-let* ((plain (plist-get keywords :plain))) `(:plain ,plain))
                        (or (plist-get keywords :module) (tome-define-module))
                        `(:interactive (,(tome-define-part-mode part)))))


(provide 'tome-define)
;;; tome-define.el ends here
