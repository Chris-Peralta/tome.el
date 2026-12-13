;;; tome-chains-test.el --- Several commands in one utterance -*- lexical-binding: t -*-

(require 'tome-test-helpers)

(defun tome-test--chain-results (&rest said)
  "Say SAID and return each command's (TEXT RESULT), first to last."
  (let* ((results nil)
         (record (lambda (text result) (push (list text result) results))))
    (add-hook 'incant-command-functions record)
    (unwind-protect (apply #'tome-test-from-timer said)
      (remove-hook 'incant-command-functions record))
    (nreverse results)))

(ert-deftest tome-chain-runs-each-command-as-its-own-step ()
  (tome-test-at "alpha bravo charlie\n" "charlie"
    (should (equal (tome-test--chain-results "chuck air then chuck blue bomb")
                   '(("chuck air" executed) ("chuck blue bomb" executed))))
    (should (equal (buffer-string) "charlie\n"))
    (tome-test-from-timer "scratch that")
    (should (equal (buffer-string) "bravo charlie\n"))))

(ert-deftest tome-a-character-said-with-no-character-is-refused ()
  (tome-test-at "alpha bravo charlie\n" "charlie"
    (should (equal (tome-test--chain-results "chuck air then take car special then chuck blue bomb")
                   '(("chuck air" executed) ("take car special" failed))))
    (should (equal (buffer-string) "bravo charlie\n"))))

(ert-deftest tome-chain-joins-longer-commands-without-then ()
  (tome-test-at "alpha bravo charlie\n" "charlie"
    (tome-test-from-timer "chuck air chuck blue bomb")
    (should (equal (buffer-string) "charlie\n"))))

(ert-deftest tome-chain-goes-on-after-dictation-ended-by-over ()
  (tome-test-at "alpha bravo charlie\n" "charlie"
    (should (equal (tome-test--chain-results "snake hello world over chuck air")
                   '(("snake hello world" executed) ("chuck air" executed))))
    (should (equal (buffer-string) "bravo hello_world charlie\n"))))

(ert-deftest tome-chain-names-the-hats-as-they-were-when-heard ()
  (tome-test-at "alpha bravo charlie\n" "charlie"
    (let ((move (lambda (_text _result)
                  ;; As hatty would after the edit: blue bomb is now on charlie.
                  (setq tome-hats-test-map (list (list "blue" ?b (1+ (string-search "charlie" (buffer-string)))))))))
      (add-hook 'incant-command-functions move)
      (unwind-protect (tome-test-from-timer "chuck air then chuck blue bomb")
        (remove-hook 'incant-command-functions move)))
    (should (equal (buffer-string) "charlie\n"))))

(ert-deftest tome-chain-hat-leaves-out-text-inserted-at-it ()
  (tome-test-at "alpha bravo charlie\n" "charlie"
    (tome-test-from-timer "bring blue bomb before air then chuck air")
    (should (equal (buffer-string) "bravo bravo charlie\n"))))

(defmacro tome-test-with-custom-command (command &rest body)
  (declare (indent 1))
  `(unwind-protect
       (progn (customize-set-variable 'tome-custom-commands (list (list "shout here" ,command)))
              ,@body)
     (customize-set-variable 'tome-custom-commands nil)))

(ert-deftest tome-chain-refuses-a-hat-whose-buffer-is-gone ()
  (tome-test-at "alpha bravo charlie\n" "charlie"
    (let ((text (current-buffer))
          (other (get-buffer-create " *tome-test-other*"))
          messages)
      (unwind-protect
          (tome-test-with-custom-command (lambda () (interactive) (switch-to-buffer other))
            (cl-letf (((symbol-function 'message)
                       (lambda (fmt &rest args) (when fmt (push (apply #'format fmt args) messages)))))
              (tome-test-from-timer "shout here then chuck air"))
            (should (member "incant: the default hat on air is gone" messages))
            (should (equal (with-current-buffer text (buffer-string)) "alpha bravo charlie\n")))
        (switch-to-buffer text)
        (kill-buffer other)))))

(ert-deftest tome-chain-stops-when-an-emacs-command-refuses ()
  (tome-test-at "alpha bravo charlie\n" "charlie"
    (let ((unread-command-events nil))
      (tome-test-with-custom-command (lambda () (interactive) (user-error "Too quiet"))
        (should (equal (cadr (should-error (tome-test-from-timer "shout here then chuck air") :type 'user-error))
                       "Too quiet (command 1 of 2; 1 dropped)"))
        (tome-test--command-loop)))
    (should (equal (buffer-string) "alpha bravo charlie\n"))))

(ert-deftest tome-chain-stops-at-a-refusal ()
  (tome-test-at "alpha bravo charlie\n" "charlie"
    (let (messages)
      (cl-letf (((symbol-function 'message)
                 (lambda (fmt &rest args) (when fmt (push (apply #'format fmt args) messages)))))
        (should (equal (tome-test--chain-results "chuck air then chuck blue cap then chuck blue bomb")
                       '(("chuck air" executed) ("chuck blue cap" failed)))))
      (should (member "incant: no blue hat on cap (command 2 of 3; 1 dropped)" messages)))
    (should (equal (buffer-string) "bravo charlie\n"))))

(ert-deftest tome-chain-again-repeats-its-last-command ()
  (tome-test-with-buffer "" nil
    (tome-test-from-timer "press air then press bomb" "again")
    (should (equal (buffer-string) "abb"))))

(ert-deftest tome-chain-keeps-its-vocabulary-until-the-last-command ()
  (tome-test-at "alpha bravo\n" "bravo"
    (let* ((events nil)
           (record (lambda (text _result) (push text events)))
           (incant--context 'awake)
           (incant--sent-base (list (incant-grammar-base-change)))
           (incant--sent nil))
      (cl-letf (((symbol-function 'incant-running-p) (lambda () t))
                ((symbol-function 'incant--request)
                 (lambda (method params &rest _)
                   (when (equal method "setContext")
                     (push (list 'sent (aref (alist-get 'grammars params) 0)) events)))))
        (add-hook 'incant-command-functions record)
        (add-hook 'post-command-hook #'incant--after-command)
        (unwind-protect (tome-test-from-timer "force python then chuck air")
          (remove-hook 'post-command-hook #'incant--after-command)
          (remove-hook 'incant-command-functions record)))
      (should (equal (nreverse events) '("force python" "chuck air" (sent "code"))))
      (should (equal (buffer-string) "bravo\n")))))

(provide 'tome-chains-test)
