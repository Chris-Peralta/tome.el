;;; tome-words-test.el --- The vocabulary and the code agree -*- lexical-binding: t -*-

(require 'ert)
(require 'tome)

(defun tome-test--slot (name)
  (copy-sequence (tome-vocabulary-get 'slots (intern name))))

(defun tome-test--meant (kind)
  "The names the vocabulary gives the actions, or with KIND `commands'
the commands, its {literals} among them, with the drop phrase, the
sleep words and \"wake\" for the wake phrase."
  (delete-dups
   (if (eq kind 'actions)
       (mapcan (lambda (slot) (tome-test--slot slot)) (tome-vocabulary-get 'meanings 'actions))
     (append (list "wake" (tome-vocabulary-get 'drop) (tome-vocabulary-get 'sleep))
             (mapcan (lambda (m)
                       (if (string-empty-p (cdr m)) (tome-test--slot (symbol-name (car m))) (list (cdr m))))
                     (tome-vocabulary-get 'meanings 'commands))
             (mapcan (lambda (v)
                       (mapcan (lambda (tm)
                                 (let ((start 0) literals)
                                   (while (string-match "{\\([^}]*\\)}" tm start)
                                     (setq start (match-end 0))
                                     (push (tome-normalize (match-string 1 tm)) literals))
                                   (nreverse literals)))
                               (cdr v)))
                     (tome-vocabulary-get 'templates))))))

(defun tome-test--defined (registry)
  "Names in REGISTRY, but those of tables whose words are runtime slots':
a user's, and those heard only in a mode."
  (seq-difference (mapcar #'car registry)
                  (mapcan (lambda (table) (copy-sequence (alist-get (car table) tome--tables)))
                          (append tome--command-conditions tome--action-conditions))))

(ert-deftest tome-every-action-and-command-word-has-a-definition ()
  (should (equal (sort (tome-test--meant 'actions) #'string<)
                 (sort (tome-test--defined tome--actions) #'string<)))
  (should (equal (sort (tome-test--meant 'commands) #'string<)
                 (sort (tome-test--defined tome--commands) #'string<))))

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
