;;; tome-actions-test.el --- Executor tests -*- lexical-binding: t -*-

(require 'tome-test-helpers)

(defconst tome-test--text "alpha beta gamma\n")
(defconst tome-test--hats '(("default" ?a 1) ("blue" ?b 7) ("default" ?g 12)))

(ert-deftest tome-chuck-deletes-token-and-one-space ()
  (tome-test-with-buffer tome-test--text tome-test--hats
    (tome-test-from-timer "chuck blue bomb")
    (should (equal (buffer-string) "alpha gamma\n"))))

(ert-deftest tome-chuck-at-line-edges ()
  (tome-test-with-buffer tome-test--text tome-test--hats
    (tome-test-from-timer "chuck air")
    (should (equal (buffer-string) "beta gamma\n")))
  (tome-test-with-buffer tome-test--text tome-test--hats
    (tome-test-from-timer "chuck gust")
    (should (equal (buffer-string) "alpha beta\n"))))

(ert-deftest tome-bring-copies-target-to-point ()
  (tome-test-with-buffer tome-test--text tome-test--hats
    (goto-char (point-max))
    (tome-test-from-timer "bring blue bomb")
    (should (equal (buffer-string) "alpha beta gamma\nbeta"))
    (should (= (point) (point-max)))))

(ert-deftest tome-take-leaves-active-region ()
  (tome-test-with-buffer tome-test--text tome-test--hats
    (transient-mark-mode 1)
    (tome-test-from-timer "take gust")
    (should (region-active-p))
    (should (equal (buffer-substring (region-beginning) (region-end)) "gamma"))))

(ert-deftest tome-two-commands-are-two-undo-steps ()
  (tome-test-with-buffer tome-test--text tome-test--hats
    (tome-test-from-timer "chuck air" "chuck gust")
    (should (equal (buffer-string) "beta\n"))
    (let ((last-command nil)) (undo))
    (should (equal (buffer-string) "beta gamma\n"))))

(ert-deftest tome-nope-twice-reverts-two-commands-in-order ()
  (tome-test-with-buffer tome-test--text tome-test--hats
    (goto-char (point-max))
    (tome-test-from-timer "chuck air" "bring gust")
    (should (equal (buffer-string) "beta gamma\ngamma"))
    (tome-test-from-timer "scratch that")
    (should (equal (buffer-string) "beta gamma\n"))
    (tome-test-from-timer "scratch that")
    (should (equal (buffer-string) tome-test--text))))

(ert-deftest tome-scratch-that-undoes-a-command-while-a-region-is-active ()
  (tome-test-with-buffer tome-test--text tome-test--hats
    (transient-mark-mode 1)
    (tome-test-from-timer "chuck air" "take gust" "scratch that")
    (should (equal (buffer-string) tome-test--text))))

(ert-deftest tome-acts-in-selected-window-buffer ()
  (tome-test-with-buffer tome-test--text tome-test--hats
    (let ((target (current-buffer)))
      (with-temp-buffer
        (insert "other buffer")
        (tome-test-from-timer "chuck air"))
      (should (equal (with-current-buffer target (buffer-string)) "beta gamma\n")))))

(ert-deftest tome-unknown-command-changes-nothing ()
  (tome-test-with-buffer tome-test--text tome-test--hats
    (tome-test-from-timer "chuck blue" "chuck purple air" "chuck pink air")
    (should (equal (buffer-string) tome-test--text))))

(ert-deftest tome-asleep-ignores-commands-until-wake ()
  (tome-test-with-buffer tome-test--text tome-test--hats
    (tome-test-from-timer "sleep now" "chuck air" "scratch that")
    (should (eq (tome-state) 'asleep))
    (should (equal (buffer-string) tome-test--text))
    (tome-test-from-timer "wake up" "chuck air")
    (should (eq (tome-state) 'awake))
    (should (equal (buffer-string) "beta gamma\n"))))

(ert-deftest tome-voice-commands-run-command-hooks ()
  (tome-test-with-buffer tome-test--text tome-test--hats
    (let ((seen nil))
      (add-hook 'post-command-hook (lambda () (push (buffer-string) seen)) nil t)
      (tome-test-from-timer "chuck air")
      (should (member "beta gamma\n" seen)))))

(ert-deftest tome-voice-commands-run-once-with-multiple-cursors ()
  (tome-test-with-buffer tome-test--text tome-test--hats
    (transient-mark-mode 1)
    (let ((mc/always-run-for-all t)
          (mc/cmds-to-run-once nil))
      (tome-test-from-timer "take air and gust" "chuck blue bomb"))
    (should (equal (buffer-string) "alpha gamma\n"))
    (multiple-cursors-mode 0)))

(ert-deftest tome-flash-then-chuck-each-as-one-undo-step ()
  (tome-test-with-buffer tome-test--text tome-test--hats
    (let ((tome-flash-duration 0.05))
      (tome-test-from-timer "chuck air" "chuck gust")
      (should (equal (buffer-string) "beta\n"))
      (let ((last-command nil)) (undo))
      (should (equal (buffer-string) "beta gamma\n")))))

(ert-deftest tome-phrases-during-a-command-run-at-once-in-order ()
  (tome-test-with-buffer tome-test--text tome-test--hats
    (let ((tome-flash-duration 0.05)
          (this-command 'query-replace))
      (tome-test-say "chuck air")
      (tome-test-say "chuck gust")
      (should (equal (buffer-string) "beta\n")))))

(ert-deftest tome-a-deletion-pauses-to-flash-only-from-the-command-loop ()
  (let ((pauses 0))
    (cl-letf (((symbol-function 'sleep-for) (lambda (&rest _) (cl-incf pauses))))
      (tome-test-with-buffer tome-test--text tome-test--hats
        (let ((tome-flash-duration 0.05))
          (let ((this-command 'query-replace))
            (tome-test-say "chuck air"))
          (should (= pauses 0))
          (tome-test-from-timer "chuck gust")
          (should (= pauses 1)))))))

(ert-deftest tome-phrases-under-a-transient-map-run-at-once ()
  (tome-test-with-buffer tome-test--text tome-test--hats
    (let ((overriding-terminal-local-map (define-keymap "<t>" #'ignore)))
      (tome-test-say "chuck air")
      (should (equal (buffer-string) "beta gamma\n")))))

(ert-deftest tome-typed-phrases-run-as-voice-commands ()
  (tome-test-with-buffer tome-test--text tome-test--hats
    (let ((seen nil))
      (add-hook 'post-command-hook (lambda () (push (buffer-string) seen)) nil t)
      (funcall-interactively #'tome-test-say "chuck air")
      (tome-test--command-loop)
      (should (member "beta gamma\n" seen)))))

(ert-deftest tome-bring-to-a-destination ()
  (dolist (c '(("bring air after gust" "alpha beta gamma alpha\n")
               ("bring gust before air" "gamma alpha beta gamma\n")
               ("bring air to blue bomb" "alpha alpha gamma\n")))
    (tome-test-with-buffer tome-test--text tome-test--hats
      (tome-test-from-timer (car c))
      (should (equal (list (car c) (buffer-string)) c))
      (should (= (point) (point-max))))))

(ert-deftest tome-move-removes-the-source ()
  (tome-test-with-buffer tome-test--text tome-test--hats
    (tome-test-from-timer "move air after gust")
    (should (equal (buffer-string) "beta gamma alpha\n"))
    (tome-test-from-timer "scratch that")
    (should (equal (buffer-string) tome-test--text))))

(ert-deftest tome-move-without-destination-goes-to-point ()
  (tome-test-with-buffer tome-test--text tome-test--hats
    (tome-test-from-timer "move air")
    (should (equal (buffer-string) "beta gamma\nalpha"))))

(ert-deftest tome-swap-exchanges-two-targets ()
  (tome-test-with-buffer tome-test--text tome-test--hats
    (tome-test-from-timer "swap air with gust")
    (should (equal (buffer-string) "gamma beta alpha\n"))))

(ert-deftest tome-clone-copies-after-itself ()
  (tome-test-with-buffer tome-test--text tome-test--hats
    (tome-test-from-timer "clone blue bomb")
    (should (equal (buffer-string) "alpha beta beta gamma\n"))))

(ert-deftest tome-that-is-the-copy-a-bring-made ()
  (tome-test-with-buffer tome-test--text tome-test--hats
    (tome-test-from-timer "bring air after gust" "chuck that")
    (should (equal (buffer-string) tome-test--text))))

(ert-deftest tome-drink-and-pour-open-a-line ()
  (tome-test-with-buffer tome-test--text tome-test--hats
    (tome-test-from-timer "drink gust")
    (should (equal (buffer-string) "\nalpha beta gamma\n"))
    (should (= (point) 1)))
  (tome-test-with-buffer tome-test--text tome-test--hats
    (goto-char 1)
    (tome-test-from-timer "pour air")
    (should (equal (buffer-string) "alpha beta gamma\n\n"))
    (should (= (line-number-at-pos) 2))))

(ert-deftest tome-missing-destination-changes-nothing ()
  (tome-test-with-buffer tome-test--text tome-test--hats
    (tome-test-from-timer "bring air after pink gust" "swap air with that")
    (should (equal (buffer-string) tome-test--text))))

(ert-deftest tome-ranges-and-line-ends ()
  (dolist (c '(("chuck air past blue bomb" "gamma\n")
               ("chuck tail blue bomb" "alpha\n")
               ("bring air past blue bomb after gust" "alpha beta gamma alpha beta\n")))
    (tome-test-with-buffer tome-test--text tome-test--hats
      (tome-test-from-timer (car c))
      (should (equal (list (car c) (buffer-string)) c)))))

(ert-deftest tome-head-runs-from-the-line-start ()
  (tome-test-with-buffer "one\n  alpha beta gamma\n" '(("blue" ?b (2 . 8)))
    (tome-test-from-timer "chuck head blue bomb")
    (should (equal (buffer-string) "one\n  gamma\n"))))

(ert-deftest tome-past-alone-starts-at-point ()
  (tome-test-with-buffer tome-test--text tome-test--hats
    (transient-mark-mode 1)
    (goto-char 1)
    (tome-test-from-timer "take past blue bomb")
    (should (equal (buffer-substring (region-beginning) (region-end)) "alpha beta"))))

(ert-deftest tome-actions-on-lists ()
  (dolist (c '(("chuck air and gust" "beta\n")
               ("bring air and gust after blue bomb" "alpha beta alpha gamma gamma\n")
               ("bring air after blue bomb and gust" "alpha beta alpha gamma alpha\n")
               ("clone air and gust" "alpha alpha beta gamma gamma\n")
               ("move air and gust" "beta\nalpha gamma")))
    (tome-test-with-buffer tome-test--text tome-test--hats
      (tome-test-from-timer (car c))
      (should (equal (list (car c) (buffer-string)) c))
      (tome-test-from-timer "scratch that")
      (should (equal (buffer-string) tome-test--text)))))

(ert-deftest tome-that-is-every-copy-of-a-list ()
  (tome-test-with-buffer tome-test--text tome-test--hats
    (tome-test-from-timer "clone air and gust" "chuck that")
    (should (equal (buffer-string) tome-test--text))))

(ert-deftest tome-take-a-list-makes-a-cursor-for-each ()
  (tome-test-with-buffer tome-test--text tome-test--hats
    (transient-mark-mode 1)
    (tome-test-from-timer "take air and gust")
    (should (equal (tome-test-selections) '("alpha" "gamma")))
    (tome-test-from-timer "chuck this")
    (should (equal (buffer-string) "beta\n"))))

(ert-deftest tome-front-and-post-a-list ()
  (tome-test-with-buffer tome-test--text tome-test--hats
    (tome-test-from-timer "front air and gust")
    (should (equal (tome-test-selections) '(1 12)))
    (tome-test-from-timer "post blue bomb")
    (should (equal (tome-test-selections) '(11)))))

(ert-deftest tome-every-spoken-command-is-defined-and-documented ()
  (let* ((meanings (tome-vocabulary-get 'meanings))
         (slots (tome-slots))
         (actions (mapcan (lambda (s) (copy-sequence (cdr (assoc s slots)))) (alist-get 'actions meanings)))
         (commands (append '("wake" "cancel cancel")
                           (mapcan (lambda (h)
                                     (if (equal (cdr h) "")
                                         (copy-sequence (cdr (assoc (symbol-name (car h)) slots)))
                                       (list (cdr h))))
                                   (alist-get 'commands meanings)))))
    (dolist (a actions)
      (should (documentation (plist-get (tome--action a) :function))))
    (dolist (c commands)
      (should (documentation (plist-get (tome--command c) :function))))))
