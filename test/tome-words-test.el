;;; tome-words-test.el --- The vocabulary and the code agree -*- lexical-binding: t -*-

(require 'ert)
(require 'tome)

(defun tome-test--slot (name)
  (copy-sequence (incant-grammar--get 'slots (intern name))))

(defun tome-test--meant (kind)
  "The names the vocabulary gives the actions, or with KIND `commands'
the commands, its {literals} among them, with the drop phrase, the
sleep words and \"wake\" for the wake phrase."
  (delete-dups
   (if (eq kind 'actions)
       (mapcan (lambda (slot) (tome-test--slot slot)) (incant-grammar--get 'meanings 'actions))
     (append (list "wake" (incant-grammar--get 'drop) (incant-grammar--get 'sleep))
             (mapcan (lambda (m)
                       (if (string-empty-p (cdr m)) (tome-test--slot (symbol-name (car m))) (list (cdr m))))
                     (incant-grammar--get 'meanings 'commands))
             (mapcan (lambda (v)
                       (mapcan (lambda (tm)
                                 (mapcan (lambda (tok) (and (string-prefix-p "{" tok) (list (substring tok 1 -1))))
                                         (incant-grammar--tokenize tm)))
                               (cdr v)))
                     (incant-grammar--get 'templates))))))

(defun tome-test--defined (registry)
  "Names in REGISTRY, but those of tables whose words are runtime slots':
a user's, and those heard only in a mode."
  (seq-difference (mapcar #'car registry)
                  (mapcan (lambda (table) (copy-sequence (alist-get (car table) incant--tables)))
                          (append incant--command-conditions incant--action-conditions))))

(ert-deftest tome-every-action-and-command-word-has-a-definition ()
  (should (equal (sort (tome-test--meant 'actions) #'string<)
                 (sort (tome-test--defined incant--actions) #'string<)))
  (should (equal (sort (tome-test--meant 'commands) #'string<)
                 (sort (tome-test--defined incant--commands) #'string<))))

(ert-deftest tome-every-scope-word-has-a-definition ()
  (dolist (scope (append (tome-test--slot "scope") (tome-test--slot "codescope") '("glyph")))
    (should (tome-scopes-defined-p scope))))

(ert-deftest tome-every-mark-word-has-a-definition ()
  (should (equal (sort (append (tome-test--slot "mark") (tome-test--slot "register")) #'string<)
                 (sort (mapcar #'car tome--marks) #'string<))))

(ert-deftest tome-lisp-tables-match-the-vocabularys-snapshot ()
  (pcase-dolist (`(,slot . ,words) tome--table-slots)
    (should (equal (cons slot (sort (funcall words) #'string<))
                   (cons slot (sort (tome-test--slot slot) #'string<)))))
  (should (equal (sort (mapcar #'car tome--abbreviations) #'string<)
                 (sort (tome-test--slot "abbreviation") #'string<))))

(ert-deftest tome-word-lists-in-lisp-match-the-vocabulary ()
  (should-not (seq-difference (mapcar #'car tome-hats--spoken-shapes) (tome-test--slot "shape")))
  (should (equal (sort (mapcar #'car tome--command-rows) #'string<)
                 (sort (append (tome-test--slot "rowcommand") (tome-test--slot "countcommand")) #'string<)))
  (should (equal (mapcar #'car tome--lookup-rows) (tome-test--slot "lookup"))))

(provide 'tome-words-test)
