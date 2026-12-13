;;; tome-keys-test.el --- Graphemes, glyphs, keys, symbols -*- lexical-binding: t -*-

(require 'tome-test-helpers)

(ert-deftest tome-hats-on-digits-symbols-and-special ()
  (tome-test-with-buffer "x = 5 + café;\n"
      '(("default" ?5 5) ("blue" ?+ 7) ("red" ?é 12))
    (should (equal (tome-test-taken "take five") '("5")))
    (should (equal (tome-test-taken "take blue plus") '("+")))
    (should (equal (tome-test-taken "take red special") '("café")))
    (should (equal (tome-test-taken "take red cap") (list (point))))))

(ert-deftest tome-glyphs-and-character-pairs ()
  (tome-test-at "so $a+b$ and |c|\n" "so"
    (should (equal (tome-test-taken "take glyph dollar") '("$")))
    (should (equal (tome-test-taken "take every glyph dollar") '("$" "$")))
    (should (equal (tome-test-taken "take next glyph pipe") '("|"))))
  (tome-test-at "so $a+b$ and |c|\n" "+"
    (should (equal (tome-test-taken "take inside car dollar") '("a+b")))
    (should (equal (tome-test-taken "take outside car dollar") '("$a+b$"))))
  (tome-test-at "f(a, (b))\n" "b"
    (should (equal (tome-test-taken "take outside car left paren") '("(b)")))
    (should (equal (tome-test-taken "take inside car pipe") (list (point))))))

(ert-deftest tome-key-presses ()
  (tome-test-at "one two\n" "two"
    (tome-test-from-timer "control air")
    (should (bolp))
    (tome-test-from-timer "meta fine")
    (should (looking-at " two"))
    (tome-test-from-timer "shift air")
    (tome-test-from-timer "dot")
    (tome-test-from-timer "press space right paren")
    (should (equal (buffer-string) "oneA. ) two\n"))))

(ert-deftest tome-spelling-symbols-and-pairs ()
  (tome-test-at "x\n" "\n"
    (tome-test-from-timer "spell air bomb" "ship cap" "dub arrow" "round")
    (should (equal (buffer-string) "xabC=>()\n"))
    (should (looking-at ")"))
    (tome-test-from-timer "escaped quad")
    (should (equal (buffer-string) "xabC=>(\\\"\\\")\n"))
    (should (looking-at "\\\\\")"))
    (tome-test-from-timer "scratch that")
    (should (equal (buffer-string) "xabC=>()\n"))))

;;; tome-keys-test.el ends here
