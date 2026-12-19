;;; tome-commands-test.el --- Running Emacs commands by voice -*- lexical-binding: t -*-

(require 'tome-test-helpers)

(defvar tome-test--pinged nil)

(defun tome-test-ping ()
  (interactive)
  (setq tome-test--pinged t))

(defun tome-test-ping-v2 () (interactive))
(defun tome-test--internal () (interactive))
(defun Tome-test-shout () (interactive))

(defmacro tome-test-with-commands (&rest body)
  (declare (indent 0))
  `(let ((tome-test--pinged nil)
         (tome-test-state 'awake)
         (unread-command-events nil)
         (messages nil))
     (tome-commands-refresh)
     (cl-letf (((symbol-function 'message)
                (lambda (fmt &rest args) (when fmt (push (apply #'format fmt args) messages)))))
       (with-temp-buffer ,@body))))

(ert-deftest tome-run-fills-m-x-and-go-ahead-runs-it ()
  (tome-test-with-commands
    (tome-test-say-later "run tome test ping")
    (should-not tome-test--pinged)
    (tome-test--command-loop "go ahead")
    (should tome-test--pinged)))

(ert-deftest tome-run-waits-for-confirmation ()
  (tome-test-with-commands
    (let (seen)
      (cl-letf (((symbol-function 'tome-test-from-timer)
                 (lambda (&rest _) (setq seen (minibuffer-contents)) (tome-press ?\C-g))))
        (tome-test-say-later "run tome test ping")
        (tome-test--command-loop))
      (should (equal seen "tome-test-ping"))
      (should-not tome-test--pinged))))

(ert-deftest tome-cancel-abandons-the-prompt ()
  (tome-test-with-commands
    (tome-test-say-later "run tome test ping")
    (tome-test--command-loop "cancel")
    (should-not tome-test--pinged)
    (should-not (active-minibuffer-window))))

(ert-deftest tome-go-and-cancel-need-a-prompt ()
  (tome-test-with-commands
    (insert "text")
    (tome-test-say "go ahead")
    (tome-test-say "cancel")
    (should (equal (buffer-string) "text"))
    (should (tome-test-reported-p "no prompt to confirm" messages))
    (should (tome-test-reported-p "no prompt to cancel" messages))))

(defun tome-test--prompted (phrase)
  "What M-x holds once PHRASE opened it, then quit, or nil."
  (let (seen)
    (cl-letf (((symbol-function 'tome-test-from-timer)
               (lambda (&rest _) (setq seen (minibuffer-contents)) (tome-press ?\C-g))))
      (tome-test-say-later phrase)
      (tome-test--command-loop))
    seen))

(ert-deftest tome-run-only-knows-commands-with-plain-word-names ()
  (tome-test-with-commands
    (tome-test-say "run tome test ping v")
    (tome-test-say "run tome test internal")
    (should (tome-test-reported-prefix-p "not a command" messages))
    (should (equal (tome-test--prompted "run tome test ping") "tome-test-ping"))))

(ert-deftest tome-run-says-capitalized-names-in-lower-case ()
  (tome-test-with-commands
    (should (equal (tome-test--prompted "run tome test shout") "Tome-test-shout"))))

(ert-deftest tome-run-uses-spellings ()
  (let ((tome-command-spellings '(("ping" . "bell"))))
    (tome-test-with-commands
      (should (equal (tome-test--prompted "run tome test bell") "tome-test-ping")))))

(ert-deftest tome-run-refuses-inside-a-prompt ()
  (tome-test-with-commands
    (tome-test-say-later "run tome test ping")
    (tome-test--command-loop "run tome test ping" "cancel")
    (should (tome-test-reported-p "finish the current prompt first" messages))
    (should-not tome-test--pinged)))

(provide 'tome-commands-test)

(ert-deftest tome-scout-searches-for-the-target-text ()
  (tome-test-with-buffer "alpha beta alpha beta" '(("blue" ?b 7))
    (goto-char 1)
    (tome-test-from-timer "scout blue bomb")
    (should (equal (car search-ring) "beta"))
    (should (= (point) 11))))

(require 'xref)

(cl-defmethod xref-backend-identifier-at-point ((_ (eql tome-test)))
  (thing-at-point 'symbol))

(cl-defmethod xref-backend-definitions ((_ (eql tome-test)) identifier)
  "The first occurrence of IDENTIFIER."
  (save-excursion
    (goto-char (point-min))
    (search-forward identifier)
    (list (xref-make identifier (xref-make-buffer-location (current-buffer) (match-beginning 0))))))

(ert-deftest tome-define-goes-to-the-definition-at-the-target ()
  (tome-test-with-buffer "alpha beta gamma beta" '(("blue" ?b 18))
    (let ((xref-backend-functions (list (lambda () 'tome-test))))
      (goto-char 3)
      (tome-test-from-timer "define blue bomb")
      (should (= (point) 7))
      (pop-to-mark-command)
      (should (= (point) 3)))))

(defun tome-test-shout ()
  (interactive)
  (insert "shout"))

(defun tome-test-whisper ()
  (interactive)
  (insert "whisper"))

(defun tome-test-prefix (arg)
  (interactive "P")
  (insert (format "%S" arg)))

(ert-deftest tome-typed-prefix-argument-reaches-the-emacs-command ()
  (tome-test-with-buffer "" nil
    (unwind-protect
        (progn
          (customize-set-variable 'tome-custom-commands '(("shout here" tome-test-prefix)))
          (customize-set-variable 'tome-custom-actions '(("push down" tome-test-prefix :stay t)))
          (execute-kbd-macro (vector ?\C-u (tome-ert-event "shout here") 'tome-test-end))
          (should (equal (buffer-string) "(4)"))
          (execute-kbd-macro (vector (tome-ert-event "shout here") 'tome-test-end))
          (should (equal (buffer-string) "(4)nil"))
          (execute-kbd-macro (vector ?\C-u ?3 (tome-ert-event "push down this") 'tome-test-end))
          (should (equal (buffer-string) "(4)3nil")))
      (customize-set-variable 'tome-custom-commands nil)
      (customize-set-variable 'tome-custom-actions nil))))

(ert-deftest tome-prefix-gives-the-next-command-its-argument ()
  (tome-test-with-buffer "" nil
    (define-key global-map [tome-test-prefix] #'tome-test-prefix)
    (execute-kbd-macro (vector (tome-ert-event "prefix") 'tome-test-prefix (tome-ert-event "prefix three")
                               'tome-test-prefix 'tome-test-prefix 'tome-test-end))
    (should (equal (buffer-string) "(4)3nil"))))

(ert-deftest tome-again-repeats-a-typed-command ()
  (tome-test-with-buffer "" nil
    (define-key global-map [tome-test-prefix] #'tome-test-prefix)
    (execute-kbd-macro (vector ?\C-u 'tome-test-prefix (tome-ert-event "again") (tome-ert-event "twice")
                               'tome-test-end))
    (should (equal (buffer-string) "(4)(4)(4)"))
    (tome-test-from-timer "spell air" "again")
    (should (equal (buffer-string) "(4)(4)(4)aa"))))

(ert-deftest tome-find-function-finds-an-actions-and-a-commands-definition ()
  (dolist (case '((tome-say-chuck . "(tome-define-action \"chuck\"")
                  (tome-say-repeat-that . "(tome-define-command \"repeat that\"")))
    (pcase-let ((`(,buffer . ,point) (find-function-noselect (car case))))
      (with-current-buffer buffer
        (goto-char point)
        (should (string-prefix-p (cdr case) (buffer-substring point (line-end-position))))))))

(ert-deftest tome-say-commands-run-from-m-x ()
  (tome-test-with-buffer "one two" nil
    (transient-mark-mode 1)
    (set-mark 1)
    (goto-char 4)
    (call-interactively #'tome-say-chuck)
    (should (equal (buffer-string) "two"))
    (tome-test-from-timer "spell air")
    (let ((current-prefix-arg 2))
      (call-interactively #'tome-say-repeat-that))
    (tome-test--command-loop)
    (should (equal (buffer-string) "aaatwo"))
    (should-error (call-interactively #'tome-say-spell) :type 'user-error)))

(defvar tome-test--last nil)

(defun tome-test-note-last ()
  (interactive)
  (setq tome-test--last last-command))

(define-key global-map [tome-test-note-last] #'tome-test-note-last)

(ert-deftest tome-voice-command-counts-as-its-command ()
  (tome-test-with-buffer "" nil
    (execute-kbd-macro (vector (tome-ert-event "spell air bomb") 'tome-test-note-last))
    (should (eq tome-test--last 'tome-say-spell))
    (execute-kbd-macro (vconcat (vector (tome-ert-event "spell air bomb")) (kbd "C-x z") (vector 'tome-test-end)))
    (should (equal (buffer-string) "ababab"))))

(ert-deftest tome-term-and-transpose-move-and-swap-balanced-expressions ()
  (tome-test-with-buffer "(a) (b) (c)" nil
    (goto-char (point-min))
    (tome-test-from-timer "term right two")
    (should (= (point) 8))
    (tome-test-from-timer "transpose term")
    (should (equal (buffer-string) "(a) (c) (b)"))))

(ert-deftest tome-go-back-returns-to-the-mark ()
  (tome-test-with-buffer "one two three" nil
    (goto-char 5)
    (tome-test-from-timer "mark")
    (goto-char (point-max))
    (tome-test-from-timer "go back")
    (should (= (point) 5))))

(ert-deftest tome-describe-function-shows-an-exact-name-at-once ()
  (tome-test-with-buffer "" nil
    (tome-test-from-timer "describe function save buffer")
    (should (string-match-p "save-buffer" (with-current-buffer (help-buffer) (buffer-string))))))

(ert-deftest tome-describe-symbol-and-customize-face-take-the-name ()
  (tome-test-with-buffer "" nil
    (tome-test-from-timer "describe symbol fill column")
    (should (string-match-p "fill-column" (with-current-buffer (help-buffer) (buffer-string))))
    (unwind-protect
        (progn
          (tome-test-from-timer "customize face bold")
          (should (get-buffer "*Customize Face: Bold*")))
      (when (get-buffer "*Customize Face: Bold*") (kill-buffer "*Customize Face: Bold*")))))

(ert-deftest tome-search-finds-dictated-text-and-again ()
  (tome-test-with-buffer "one two one two" nil
    (goto-char (point-min))
    (tome-test-from-timer "find two")
    (should (= (point) 8))
    (tome-test-from-timer "find next")
    (should (= (point) 16))
    (tome-test-from-timer "find next")
    (should (= (point) 8))
    (tome-test-from-timer "find back one")
    (should (= (point) 1))
    (tome-test-from-timer "find last")
    (should (= (point) 9))))

(ert-deftest tome-replace-asks-for-what-replaces-the-dictated-text ()
  (tome-test-with-buffer "one two one" nil
    (goto-char (point-min))
    (let* ((prompts 0)
           (answer (lambda () (when (= (cl-incf prompts) 2) (insert "won") (push ?\r unread-command-events)))))
      (add-hook 'minibuffer-setup-hook answer 90)
      (unwind-protect
          (cl-letf (((symbol-function 'perform-replace)
                     (lambda (from to &rest _) (search-forward from) (replace-match to))))
            (tome-test-from-timer "replace one"))
        (remove-hook 'minibuffer-setup-hook answer))
      (should (equal (buffer-string) "won two one")))))

(ert-deftest tome-switch-buffer-goes-to-an-exact-name ()
  (let ((other (get-buffer-create "tome other")))
    (unwind-protect
        (tome-test-with-buffer "" nil
          (tome-test-from-timer "switch buffer tome other")
          (should (eq (window-buffer) other)))
      (kill-buffer other))))

(define-minor-mode tome-test-staging-mode "For tests.")

(ert-deftest tome-commands-for-a-mode-are-heard-only-while-it-is-on ()
  (tome-test-with-buffer "" nil
    (unwind-protect
        (progn
          (tome-define-commands 'tome-test '(("shout here" tome-test-shout)) :when 'tome-test-staging-mode)
          (tome-test-from-timer "shout here")
          (should (equal (buffer-string) ""))
          (tome-test-staging-mode 1)
          (tome-test-from-timer "shout here")
          (should (equal (buffer-string) "shout"))
          (tome-test-staging-mode -1)
          (tome-test-from-timer "shout here")
          (should (equal (buffer-string) "shout")))
      (tome-define-commands 'tome-test nil))))

(defun tome-test-cycle ()
  "Type a, or b when the previous command was this one."
  (interactive)
  (insert (if (eq last-command 'tome-test-cycle) "b" "a")))

(define-minor-mode tome-test-mapless-mode "For tests.")

(defun tome-test-mapless-shout (n)
  "Type shout N times."
  (interactive "p")
  (dotimes (_ n) (insert "shout")))

(ert-deftest tome-family-takes-commands-for-a-mode-without-a-keymap ()
  (tome-test-with-buffer "" nil
    (unwind-protect
        (progn
          (tome-define-family "loud" 'tome-test-mapless-mode "tome-test-mapless-"
                                 :commands '(tome-test-mapless-shout))
          (tome-test-mapless-mode 1)
          (tome-test-from-timer "loud shout")
          (should (equal (buffer-string) "shout")))
      (setq tome--families (assq-delete-all 'tome-test-mapless-mode tome--families))
      (tome-define-commands 'tome-test-mapless-mode nil))))

(ert-deftest tome-a-count-follows-a-command-for-a-mode ()
  (tome-test-with-buffer "" nil
    (unwind-protect
        (progn
          (tome-define-commands 'tome-test '(("shout here" tome-test-mapless-shout :count t))
                                   :when 'tome-test-staging-mode)
          (tome-test-staging-mode 1)
          (tome-test-from-timer "shout here two")
          (should (equal (buffer-string) "shoutshout")))
      (tome-define-commands 'tome-test nil))))

(ert-deftest tome-custom-command-may-not-take-a-word-in-use ()
  (should-error (customize-set-variable 'tome-custom-commands '(("chuck" ignore))))
  (customize-set-variable 'tome-custom-commands nil))

(ert-deftest tome-follow-opens-the-file-named-at-the-target ()
  (let ((file (make-temp-file "tome-follow" nil ".txt" "inside\n")))
    (unwind-protect
        (tome-test-with-buffer (concat "see " file) '(("default" ?a 5))
          (tome-test-from-timer "follow air")
          (should (equal (buffer-file-name) file))
          (kill-buffer))
      (delete-file file))))

(ert-deftest tome-scroll-moves-the-window-and-refuses-at-the-top ()
  (tome-test-with-buffer "" nil
    (dotimes (i 100) (insert (format "line %d\n" i)))
    (goto-char (point-min))
    (set-window-start nil (point-min))
    (let ((results nil))
      (let ((record (lambda (_text result) (push result results))))
        (add-hook 'tome-ert-command-functions record)
        (unwind-protect (tome-test-from-timer "scroll up" "scroll down three")
          (remove-hook 'tome-ert-command-functions record)))
      (should (equal results '(executed failed)))
      (should (= (line-number-at-pos (window-start)) 4)))))
