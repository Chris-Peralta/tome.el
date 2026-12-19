;;; tome-commands-incant-test.el --- Commands tests run through incant.el -*- lexical-binding: t -*-

(require 'tome-test-helpers)

(ert-deftest tome-custom-action-calls-a-command-at-the-target ()
  (tome-test-with-buffer "alpha bravo charlie" '(("blue" ?b 7))
    (unwind-protect
        (progn
          (customize-set-variable 'tome-custom-actions '(("shout" upcase-region)
                                                            ("visit" ignore :stay t)))
          (goto-char 3)
          (tome-test-from-timer "shout blue bomb")
          (should (equal (buffer-string) "alpha BRAVO charlie"))
          (should (= (point) 3))
          (tome-test-from-timer "visit blue bomb")
          (should (= (point) 7)))
      (customize-set-variable 'tome-custom-actions nil))
    (should-not (tome-test-parse "shout blue bomb" 'awake))))

(ert-deftest tome-custom-command-calls-a-command-or-its-remapping ()
  (tome-test-with-buffer "" nil
    (unwind-protect
        (progn
          (customize-set-variable 'tome-custom-commands '(("shout here" tome-test-shout)))
          (tome-test-from-timer "shout here")
          (should (equal (buffer-string) "shout"))
          (let ((map (define-keymap "<remap> <tome-test-shout>" #'tome-test-whisper)))
            (use-local-map map)
            (tome-test-from-timer "shout here"))
          (should (equal (buffer-string) "shoutwhisper")))
      (customize-set-variable 'tome-custom-commands nil))
    (should-not (tome-test-parse "shout here" 'awake))))

(ert-deftest tome-a-called-command-is-the-last-command-next-time ()
  (tome-test-with-buffer "" nil
    (unwind-protect
        (progn
          (tome-define-commands 'tome-test '(("shout here" tome-test-cycle)))
          (incant--say-later "shout here")
          (incant--say-later "shout here")
          (tome-test--command-loop)
          (should (equal (buffer-string) "ab")))
      (tome-define-commands 'tome-test nil))))

(ert-deftest tome-family-says-the-commands-of-a-modes-keymap ()
  (tome-test-with-buffer "<<<<<<< mine\nours\n=======\ntheirs\n>>>>>>> other\nafter\n" nil
    (should-not (tome-test-parse "merge keep lower" 'awake))
    (smerge-mode 1)
    (goto-char (point-min))
    (tome-test-from-timer "merge keep lower")
    (should (equal (buffer-string) "theirs\nafter\n"))))

(provide 'tome-commands-test-incant)
