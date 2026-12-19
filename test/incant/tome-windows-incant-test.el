;;; tome-windows-incant-test.el --- Windows tests run through incant.el -*- lexical-binding: t -*-

(require 'tome-test-helpers)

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
            (should (tome-test-parse "chuck red air" 'awake))
            (should-not (tome-test-parse "chuck green air" 'awake))
            (should (tome-test-parse "chuck navy fox air" 'awake))
            (should (tome-test-parse "chuck user color three air" 'awake))
            (should-not (tome-test-parse "chuck user color four air" 'awake))
            (should (tome-test-parse "chuck glim air" 'awake))
            (should-not (tome-test-parse "chuck bolt air" 'awake))
            (should-not (tome-test-parse "chuck apricot air" 'awake)))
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
            (should (tome-test-parse "chuck azure air" 'awake))
            (should (tome-test-parse "chuck blue air" 'awake))
            (should (tome-test-parse "chuck teal spike air" 'awake))
            (should (tome-test-parse "chuck teal bolt air" 'awake))
            (should-not (tome-test-parse "chuck navy air" 'awake))
            (should-not (tome-test-parse "chuck blue fox air" 'awake))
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

(provide 'tome-windows-test-incant)
