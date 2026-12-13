;;; tome-edits-test.el --- Clipboard, line edits, drag and redo -*- lexical-binding: t -*-

(require 'tome-test-helpers)

(ert-deftest tome-copy-and-paste-go-through-the-kill-ring ()
  (tome-test-at "alpha one\nbravo two\n" "one"
    (tome-test-from-timer "copy air")
    (should (equal (current-kill 0 t) "alpha"))
    (should (equal (buffer-string) "alpha one\nbravo two\n"))
    (tome-test-from-timer "paste to blue bomb")
    (should (equal (buffer-string) "alpha one\nalpha two\n"))))

(ert-deftest tome-paste-yanks-as-emacs-does ()
  (tome-test-at "alpha one\nbravo two\n" "one"
    (let ((kill-ring nil)
          (yank-transform-functions (list #'upcase)))
      (kill-new (propertize "shout" 'field 'output))
      (tome-test-from-timer "paste to blue bomb")
      (should (equal (buffer-string) "alpha one\nSHOUT two\n"))
      (should-not (get-text-property (+ (string-search "SHOUT" (buffer-string)) 2) 'field)))))

(ert-deftest tome-carve-kills-the-target ()
  (tome-test-at "alpha bravo two\n" "two"
    (tome-test-from-timer "carve blue bomb")
    (should (equal (current-kill 0 t) "bravo"))
    (should (equal (buffer-string) "alpha two\n"))))

(ert-deftest tome-comment-toggles-line-comments ()
  (tome-test-at "(alpha)\n(bravo)\n" "(bravo"
    (emacs-lisp-mode)
    (tome-test-from-timer "comment air")
    (should (equal (buffer-string) ";; (alpha)\n(bravo)\n"))
    (tome-test-from-timer "comment air")
    (should (equal (buffer-string) "(alpha)\n(bravo)\n"))))

(ert-deftest tome-comment-fails-without-comment-syntax ()
  (tome-test-at "alpha\n" "alpha"
    (text-mode)
    (tome-test-from-timer "comment air")
    (should (equal (buffer-string) "alpha\n"))))

(ert-deftest tome-indent-and-dedent-shift-lines ()
  (tome-test-at "alpha\nbravo\n" "bravo"
    (let ((standard-indent 4) (indent-tabs-mode nil))
      (tome-test-from-timer "indent air past blue bomb")
      (should (equal (buffer-string) "    alpha\n    bravo\n"))
      (tome-test-from-timer "dedent blue bomb")
      (should (equal (buffer-string) "    alpha\nbravo\n")))))

(ert-deftest tome-join-joins-a-line-with-the-next ()
  (tome-test-at "alpha\nbravo\ncharlie\n" "alpha"
    (tome-test-from-timer "join air")
    (should (equal (buffer-string) "alpha bravo\ncharlie\n"))))

(ert-deftest tome-join-joins-the-lines-of-a-range ()
  (tome-test-at "alpha\nx\nbravo\ncharlie\n" "alpha"
    (tome-test-from-timer "join air past blue bomb")
    (should (equal (buffer-string) "alpha x bravo\ncharlie\n"))))

(ert-deftest tome-break-starts-a-line-at-the-target ()
  (tome-test-at "alpha bravo\n" "alpha"
    (tome-test-from-timer "break blue bomb")
    (should (equal (buffer-string) "alpha\nbravo\n"))))

(ert-deftest tome-drop-float-and-puff-add-blank-lines ()
  (tome-test-at "alpha\nbravo\n" "alpha"
    (tome-test-from-timer "float air")
    (should (equal (buffer-string) "alpha\n\nbravo\n"))
    (tome-test-from-timer "drop air")
    (should (equal (buffer-string) "\nalpha\n\nbravo\n"))
    (tome-test-from-timer "puff blue bomb")
    (should (equal (buffer-string) "\nalpha\n\n\nbravo\n\n"))))

(ert-deftest tome-clone-up-copies-above ()
  (tome-test-at "alpha\nbravo\n" "bravo"
    (tome-test-from-timer "clone up line air")
    (should (equal (buffer-string) "alpha\nalpha\nbravo\n"))))

(ert-deftest tome-give-drops-the-selection-on-the-target ()
  (tome-test-at "alpha bravo\n" "alpha"
    (transient-mark-mode 1)
    (tome-test-from-timer "take air" "give blue bomb")
    (should (region-active-p))
    (tome-test-from-timer "give air")
    (should-not (region-active-p))))

(ert-deftest tome-drag-moves-lines-with-point ()
  (tome-test-at "alpha\nbravo\ncharlie\n" "pha"
    (tome-test-from-timer "drag down air")
    (should (equal (buffer-string) "bravo\nalpha\ncharlie\n"))
    (should (looking-at "pha"))
    (tome-test-from-timer "drag up")
    (should (equal (buffer-string) "alpha\nbravo\ncharlie\n"))
    (should (looking-at "pha"))))

(ert-deftest tome-drag-moves-a-range-of-lines ()
  (tome-test-at "alpha\nbravo\ncharlie\n" "charlie"
    (tome-test-from-timer "drag down air past blue bomb")
    (should (equal (buffer-string) "charlie\nalpha\nbravo\n"))))

(ert-deftest tome-drag-up-on-the-first-line-fails ()
  (tome-test-at "alpha\nbravo\n" "alpha"
    (tome-test-from-timer "drag up")
    (should (equal (buffer-string) "alpha\nbravo\n"))))

(ert-deftest tome-redo-that-undoes-scratch-that ()
  (tome-test-at "alpha bravo two\n" "two"
    (tome-test-from-timer "chuck blue bomb" "scratch that" "redo that")
    (should (equal (buffer-string) "alpha two\n"))
    (tome-test-from-timer "scratch that")
    (should (equal (buffer-string) "alpha bravo two\n"))
    (tome-test-from-timer "chuck air" "redo that")
    (should (equal (buffer-string) "bravo two\n"))))

(ert-deftest tome-undo-and-redo-replay-voice-commands ()
  (tome-test-at "alpha bravo two\n" "two"
    (tome-test-from-timer "chuck blue bomb")
    (incant-undo)
    (should (equal (buffer-string) "alpha bravo two\n"))
    (incant-redo)
    (should (equal (buffer-string) "alpha two\n"))
    (insert "x")
    (should-error (incant-undo) :type 'user-error)))

(ert-deftest tome-wrap-puts-delimiters-around-the-target ()
  (tome-test-at "alpha bravo\n" "alpha"
    (tome-test-from-timer "round wrap air" "escaped quad wrap blue bomb")
    (should (equal (buffer-string) "(alpha) \\\"bravo\\\"\n"))))

(ert-deftest tome-void-wrap-puts-spaces-around-the-target ()
  (tome-test-at "alpha\n" "alpha"
    (tome-test-from-timer "void wrap air")
    (should (equal (buffer-string) " alpha \n"))))

(ert-deftest tome-repack-swaps-the-delimiters-around-the-target ()
  (tome-test-at "f(alpha) [bravo]\n" "alpha"
    (tome-test-from-timer "box repack air")
    (should (equal (buffer-string) "f[alpha] [bravo]\n"))
    (tome-test-from-timer "curly repack box blue bomb")
    (should (equal (buffer-string) "f[alpha] {bravo}\n"))))

(ert-deftest tome-call-wraps-a-target-as-a-call ()
  (tome-test-at "alpha bravo\n" "alpha"
    (tome-test-from-timer "call air on blue bomb")
    (should (equal (buffer-string) "alpha alpha(bravo)\n"))))

(ert-deftest tome-call-alone-wraps-the-selection ()
  (tome-test-at "alpha bravo\n" "alpha"
    (transient-mark-mode 1)
    (tome-test-from-timer "take blue bomb" "call air")
    (should (equal (buffer-string) "alpha alpha(bravo)\n"))))

(ert-deftest tome-format-rewrites-the-target ()
  (tome-test-at "alpha bravoTwo\n" "alpha"
    (tome-test-from-timer "format snake at blue bomb")
    (should (equal (buffer-string) "alpha bravo_two\n"))
    (tome-test-from-timer "format unformat at blue bomb")
    (should (equal (buffer-string) "alpha bravo two\n"))
    (tome-test-from-timer "format capital at line air")
    (should (equal (buffer-string) "Alpha Bravo Two\n"))))

(ert-deftest tome-increment-and-decrement-change-numbers ()
  (tome-test-at "alpha9 bravo-1\n" "alpha"
    (tome-test-from-timer "increment air")
    (should (equal (buffer-string) "alpha10 bravo-1\n"))
    (tome-test-from-timer "decrement line air")
    (should (equal (buffer-string) "alpha9 bravo-0\n"))))

(ert-deftest tome-increment-fails-without-a-number ()
  (tome-test-at "alpha\n" "alpha"
    (tome-test-from-timer "increment air")
    (should (equal (buffer-string) "alpha\n"))))

(ert-deftest tome-arrange-orders-the-lines-of-a-target ()
  (tome-test-at "charlie\nbravo\nalpha\n" "charlie"
    (tome-test-from-timer "arrange this past air")
    (should (equal (buffer-string) "alpha\nbravo\ncharlie\n"))))

(ert-deftest tome-reverse-swaps-the-texts-of-targets ()
  (tome-test-at "alpha\nbravo\ncharlie\n" "charlie"
    (tome-test-from-timer "reverse air and blue bomb")
    (should (equal (buffer-string) "bravo\nalpha\ncharlie\n"))))

(ert-deftest tome-shuffle-keeps-the-lines ()
  (tome-test-at "alpha\nbravo\ncharlie\n" "alpha"
    (tome-test-from-timer "shuffle air past line this")
    (should (equal (sort (split-string (buffer-string) "\n" t) #'string<) '("alpha" "bravo" "charlie")))))

(ert-deftest tome-extend-adds-to-the-cursors ()
  (tome-test-at "alpha bravo\n" "alpha"
    (transient-mark-mode 1)
    (tome-test-from-timer "take air" "extend blue bomb")
    (should (equal (tome-test-selections) '("alpha" "bravo")))
    (tome-test-from-timer "take air" "extend post blue bomb")
    (should (equal (tome-test-selections) '("alpha" "")))))

(ert-deftest tome-increment-leaves-hyphens-and-decimals-alone ()
  (tome-test-at "alpha n-1 1.5 2026-11-12 -3\n" "alpha"
    (tome-test-from-timer "increment line air")
    (should (equal (buffer-string) "alpha n-2 2.5 2027-12-13 -2\n"))))

(ert-deftest tome-repack-knows-string-delimiters ()
  (tome-test-at "f\"alpha\" \"\"\"bravo\"\"\"\n" "alpha"
    (tome-test-from-timer "round repack air" "box repack blue bomb")
    (should (equal (buffer-string) "f(alpha) [bravo]\n"))))

(ert-deftest tome-repack-keeps-an-escaped-backslash ()
  (tome-test-at "\"alpha\\\\\"\n" "alpha"
    (tome-test-from-timer "round repack air")
    (should (equal (buffer-string) "(alpha\\\\)\n"))))

(ert-deftest tome-repack-takes-each-item-of-a-list ()
  (tome-test-at "(alpha) (bravo)\n" "alpha"
    (tome-test-from-timer "curly repack air and blue bomb")
    (should (equal (buffer-string) "{alpha} {bravo}\n"))))

(ert-deftest tome-arrange-orders-targets-by-position ()
  (tome-test-at "bravo alpha\n" "alpha"
    (tome-test-from-timer "arrange blue bomb and air")
    (should (equal (buffer-string) "alpha bravo\n"))))

(ert-deftest tome-call-on-an-empty-cursor-leaves-point-inside ()
  (tome-test-at "alpha x\n" "x"
    (tome-test-from-timer "call air")
    (should (equal (buffer-string) "alpha alpha()x\n"))
    (should (looking-at ")x"))))

(defun tome-test--lines (n)
  (mapconcat (lambda (i) (format "line %d\n" i)) (number-sequence 1 n)))

(ert-deftest tome-crown-center-and-bottom-scroll-the-target ()
  (tome-test-with-buffer (tome-test--lines 100) '(("default" ?a 400))
    (let ((line (line-number-at-pos 400))
          (height (window-body-height)))
      (tome-test-from-timer "crown air")
      (should (= (line-number-at-pos (window-start)) line))
      (tome-test-from-timer "bottom air")
      (should (= (line-number-at-pos (window-start)) (- line height -1)))
      (tome-test-from-timer "center air")
      (should (< (- line height) (line-number-at-pos (window-start)) line)))))

(ert-deftest tome-collapse-hides-the-lines-after-the-first-until-unfold ()
  (tome-test-with-buffer "alpha\nbeta\ngamma\n" '(("default" ?a 1) ("default" ?g 12))
    (tome-test-from-timer "collapse air past gust")
    (should-not (invisible-p 3))
    (should (invisible-p 8))
    (should (invisible-p 14))
    (tome-test-from-timer "unfold air")
    (should-not (invisible-p 8))
    (should (equal (buffer-string) "alpha\nbeta\ngamma\n"))))

(defun tome-test--faced (face)
  "Text with FACE from an overlay, in buffer order."
  (mapcar (lambda (ov) (buffer-substring (overlay-start ov) (overlay-end ov)))
          (sort (seq-filter (lambda (ov) (eq (overlay-get ov 'face) face))
                            (overlays-in (point-min) (point-max)))
                (lambda (a b) (< (overlay-start a) (overlay-start b))))))

(ert-deftest tome-flash-and-highlight-mark-the-targets ()
  (tome-test-with-buffer "alpha beta gamma" '(("default" ?a 1) ("blue" ?b 7) ("default" ?g 12))
    (tome-test-from-timer "flash air")
    (should (equal (tome-test--faced 'tome-flash) '("alpha")))
    (tome-test-from-timer "highlight air and gust")
    (should (equal (tome-test--faced 'tome-highlight) '("alpha" "gamma")))
    (tome-test-from-timer "highlight blue bomb")
    (should (equal (tome-test--faced 'tome-highlight) '("beta")))
    (tome-test-from-timer "highlight blue bomb")
    (should-not (tome-test--faced 'tome-highlight))))

(ert-deftest tome-language-server-actions-need-eglot ()
  (tome-test-with-buffer "alpha beta" '(("default" ?a 1))
    (let ((results nil))
      (let ((record (lambda (_text result) (push result results))))
        (add-hook 'incant-command-functions record)
        (unwind-protect (tome-test-from-timer "relabel air" "quick fix air")
          (remove-hook 'incant-command-functions record)))
      (should (equal results '(failed failed)))
      (should (equal (buffer-string) "alpha beta")))))

(defun tome-test-rename ()
  (interactive)
  (insert "renamed"))

(ert-deftest tome-language-server-actions-run-a-command-remapped-in-place-of-eglot ()
  (tome-test-with-buffer "alpha beta" '(("default" ?a 1))
    (use-local-map (define-keymap "<remap> <eglot-rename>" #'tome-test-rename))
    (tome-test-from-timer "relabel air")
    (should (equal (buffer-string) "renamedalpha beta"))))

(ert-deftest tome-moving-the-cursor-leaves-the-mark-behind ()
  (tome-test-with-buffer "alpha beta" '(("blue" ?b 7))
    (goto-char 3)
    (tome-test-from-timer "post blue bomb")
    (should (= (point) 11))
    (pop-to-mark-command)
    (should (= (point) 3))))

(ert-deftest tome-fuse-is-scratched-as-one-command ()
  (tome-test-at "a b  c\nnext\n" "b"
    (tome-test-from-timer "fuse line")
    (should (equal (buffer-string) "abc\nnext\n"))
    (tome-test-from-timer "scratch that")
    (should (equal (buffer-string) "a b  c\nnext\n"))))

(defun tome-test-spread (beg end)
  "Upcase BEG to END, type in the minibuffer and fill a new buffer."
  (interactive "r")
  (upcase-region beg end)
  (with-current-buffer (window-buffer (minibuffer-window)) (insert "typed"))
  (with-current-buffer (get-buffer-create "tome-test-new") (insert "made")))

(ert-deftest tome-scratch-undoes-buffers-an-edits-command-made-but-not-the-minibuffer ()
  (tome-test-at "one two\n" "two"
    (unwind-protect
        (progn
          (tome-define-actions 'tome-test '(("spread" tome-test-spread :edits t)))
          (tome-test-from-timer "spread line")
          (with-current-buffer (window-buffer (minibuffer-window)) (erase-buffer))
          (tome-test-from-timer "scratch that")
          (should (equal (buffer-string) "one two\n"))
          (should (equal (with-current-buffer "tome-test-new" (buffer-string)) "")))
      (tome-define-actions 'tome-test nil)
      (when (get-buffer "tome-test-new") (kill-buffer "tome-test-new")))))

(define-minor-mode tome-test-hunks-mode "For tests.")

(ert-deftest tome-actions-for-a-mode-are-heard-only-while-it-is-on ()
  (tome-test-at "one two\n" "two"
    (unwind-protect
        (progn
          (tome-define-actions 'tome-test '(("shout here" upcase-region :edits t)) :when 'tome-test-hunks-mode)
          (should-not (incant-parse "shout here line" 'awake))
          (tome-test-hunks-mode 1)
          (tome-test-from-timer "shout here line")
          (should (equal (buffer-string) "ONE TWO\n"))
          (tome-test-from-timer "scratch that")
          (should (equal (buffer-string) "one two\n")))
      (tome-define-actions 'tome-test nil))))
