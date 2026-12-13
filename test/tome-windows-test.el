;;; tome-windows-test.el --- Hat shapes, window marks, splits and tabs -*- lexical-binding: t -*-

(require 'tome-test-helpers)

(ert-deftest tome-shaped-hats-are-separate-hats ()
  (tome-test-with-buffer "alpha apple" '(("blue" ?a 1) ("blue fox" ?a 7))
    (tome-test-from-timer "chuck blue fox air")
    (should (equal (buffer-string) "alpha"))
    (tome-test-from-timer "chuck blue air")
    (should (equal (buffer-string) ""))))

(ert-deftest tome-hat-styles-limit-what-the-grammar-names ()
  (cl-letf (((symbol-function 'incant--stop) #'ignore))
    (let ((tome-hat-shapes '(fox eye))
          (tome-hat-colors '(blue red))
          (tome-hat-extra-colors '(navy user-color-three))
          (shapes hatty-shapes))
      (incant-mode 1)
      (unwind-protect
          (progn
            (should (assq 'fox hatty-shapes))
            (should-not (assq 'bolt hatty-shapes))
            (should (assq 'navy hatty-colors))
            (should-not (assq 'green hatty-colors))
            (should (incant-parse "chuck red air" 'awake))
            (should-not (incant-parse "chuck green air" 'awake))
            (should (incant-parse "chuck navy fox air" 'awake))
            (should (incant-parse "chuck user color three air" 'awake))
            (should-not (incant-parse "chuck user color four air" 'awake))
            (should (incant-parse "chuck glim air" 'awake))
            (should-not (incant-parse "chuck bolt air" 'awake))
            (should-not (incant-parse "chuck apricot air" 'awake)))
        (incant-mode -1))
      (should (eq hatty-shapes shapes)))))

(ert-deftest tome-user-hat-names-are-said-and-resolve ()
  "A user's name for a hat style Tome names, or for one it does not, is
said and names that hat; a Tome name the user removes is not said."
  (cl-letf (((symbol-function 'incant--stop) #'ignore))
    (let ((tome-hat-color-names '(("azure" . blue) ("teal" . teal) ("navy")))
          (tome-hat-shape-names '(("spike" . bolt) ("fox")))
          (tome-hat-shapes '(fox bolt))
          (tome-hat-extra-colors '(navy))
          (hatty-colors (append hatty-colors '((teal . "teal")))))
      (incant-mode 1)
      (unwind-protect
          (progn
            (should (incant-parse "chuck azure air" 'awake))
            (should (incant-parse "chuck blue air" 'awake))
            (should (incant-parse "chuck teal spike air" 'awake))
            (should (incant-parse "chuck teal bolt air" 'awake))
            (should-not (incant-parse "chuck navy air" 'awake))
            (should-not (incant-parse "chuck blue fox air" 'awake))
            (tome-test-with-buffer "alpha apple ample" '(("blue" ?a 1) ("teal bolt" ?a 7))
              (tome-test-from-timer "chuck teal spike air")
              (should (equal (buffer-string) "alpha ample"))
              (tome-test-from-timer "chuck azure air")
              (should (equal (buffer-string) "ample"))))
        (incant-mode -1)))))

(ert-deftest tome-hat-slots-without-user-names-are-tome-s ()
  (cl-letf (((symbol-function 'incant--stop) #'ignore))
    (let ((tome-hat-color-names nil)
          (tome-hat-shape-names nil)
          (tome-hat-shapes '(ex fox wing hole frame curve eye play cross bolt))
          (tome-hat-colors '(blue green red pink yellow))
          (tome-hat-extra-colors '(navy apricot user-color-three user-color-four)))
      (incant-mode 1)
      (unwind-protect
          (dolist (slot '(color shape))
            (should (equal (cdr (assoc (symbol-name slot) (incant-grammar-slots)))
                           (incant-grammar--get 'slots slot))))
        (incant-mode -1)))))

(defmacro tome-test-with-split (left right &rest body)
  "Run BODY in a frame split side by side: window one shows LEFT, with
point at its end, window two RIGHT with \"beta\" selected, if present."
  (declare (indent 2))
  `(tome-test-with-buffer ,left nil
     (transient-mark-mode 1)
     (delete-other-windows)
     (let ((other (generate-new-buffer "*tome-other*")))
       (unwind-protect
           (progn
             (with-selected-window (split-window-right)
               (switch-to-buffer other)
               (insert ,right)
               (goto-char (point-min))
               (when (search-forward "beta" nil t)
                 (set-mark (match-beginning 0))))
             ,@body)
         (kill-buffer other)))))

(ert-deftest tome-window-mark-names-another-windows-selection ()
  (tome-test-with-split "one " "alpha beta gamma"
    (tome-test-from-timer "bring this split two")
    (should (equal (buffer-string) "one beta"))
    (tome-test-from-timer "bring split two")
    (should (equal (buffer-string) "one betabeta"))))

(ert-deftest tome-window-mark-takes-modifiers ()
  (tome-test-with-split "one" "alpha beta\ngamma"
    (tome-test-from-timer "chuck line split two")
    (should (equal (with-current-buffer "*tome-other*" (buffer-string)) "gamma"))
    (should (equal (buffer-string) "one"))
    (tome-test-from-timer "chuck split three")
    (should (equal (buffer-string) "one"))))

(ert-deftest tome-split-commands-manage-windows ()
  (tome-test-with-buffer "text" nil
    (delete-other-windows)
    (let ((first (selected-window)))
      (tome-test-from-timer "split right")
      (should (= (count-windows) 2))
      (should-not (eq (selected-window) first))
      (tome-test-from-timer "go split one")
      (should (eq (selected-window) first))
      (tome-test-from-timer "split next")
      (should-not (eq (selected-window) first))
      (tome-test-from-timer "split down")
      (should (= (count-windows) 3))
      (tome-test-from-timer "split solo")
      (should (= (count-windows) 1))
      (tome-test-from-timer "go split four")
      (should (= (count-windows) 1)))))

(ert-deftest tome-split-grow-and-shrink-resize ()
  (tome-test-with-buffer "text" nil
    (delete-other-windows)
    (split-window-below)
    (let ((height (window-height)))
      (tome-test-from-timer "split grow two")
      (should (= (window-height) (+ height 2)))
      (tome-test-from-timer "split shrink")
      (should (= (window-height) (- (+ height 2) tome-split-resize-lines))))))

(ert-deftest tome-tab-commands-manage-tabs ()
  (tome-test-with-buffer "text" nil
    (let ((tabs (length (funcall tab-bar-tabs-function))))
      (tome-test-from-timer "tab open")
      (should (= (length (funcall tab-bar-tabs-function)) (1+ tabs)))
      (tome-test-from-timer "tab close")
      (should (= (length (funcall tab-bar-tabs-function)) tabs)))))

(ert-deftest tome-split-clear-and-flip ()
  (tome-test-with-split "one" "two"
    (let ((first (selected-window)))
      (tome-test-from-timer "split flip")
      (should (equal (buffer-name (window-buffer first)) "*tome-other*"))
      (tome-test-from-timer "split clear")
      (should (= (count-windows) 1)))))

(ert-deftest tome-split-widen-and-narrow-resize-columns ()
  (tome-test-with-split "one" "two"
    (let ((width (window-width)))
      (tome-test-from-timer "split widen two")
      (should (= (window-width) (+ width 2)))
      (tome-test-from-timer "split narrow")
      (should (= (window-width) (- (+ width 2) tome-split-resize-lines))))))

(ert-deftest tome-go-tab-selects-by-number ()
  (tome-test-with-buffer "text" nil
    (let ((tabs (length (funcall tab-bar-tabs-function))))
      (unwind-protect
          (progn
            (tome-test-from-timer "tab open")
            (tome-test-from-timer "tab duplicate")
            (should (= (length (funcall tab-bar-tabs-function)) (+ tabs 2)))
            (tome-test-from-timer "go tab one")
            (should (= (tab-bar--current-tab-index) 0))
            (tome-test-from-timer "go tab final")
            (should (= (tab-bar--current-tab-index) (1+ tabs)))
            (let (messages)
              (cl-letf (((symbol-function 'message)
                         (lambda (fmt &rest args) (when fmt (push (apply #'format fmt args) messages)))))
                (tome-test-from-timer "go tab nine" "go tab zero"))
              (should (member "incant: No tab 9" messages))
              (should (member "incant: No tab 0" messages))
              (should (= (tab-bar--current-tab-index) (1+ tabs))))
            (tome-test-from-timer "tab close")
            (tome-test-from-timer "tab restore")
            (should (= (length (funcall tab-bar-tabs-function)) (+ tabs 2))))
        (while (> (length (funcall tab-bar-tabs-function)) tabs) (tab-bar-close-tab))))))

(ert-deftest tome-user-colors-name-their-hats ()
  (tome-test-with-buffer "alpha apple" '(("user color three" ?a 1) ("navy" ?a 7))
    (tome-test-from-timer "chuck user color three air")
    (should (equal (buffer-string) "apple"))))

(provide 'tome-windows-test)
