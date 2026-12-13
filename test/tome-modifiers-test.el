;;; tome-modifiers-test.el --- Scopes and modifier chains -*- lexical-binding: t -*-

(require 'tome-test-helpers)

;;;; Prose scopes, awake vocabulary

(ert-deftest tome-prose-scopes-work-outside-code ()
  (tome-test-at "one fooBarBaz two. Next one here.\n" "Bar"
    (should (equal (tome-test-taken "take char") '("B")))
    (should (equal (tome-test-taken "take sub") '("Bar")))
    (should (equal (tome-test-taken "take token") '("fooBarBaz")))
    (should (equal (tome-test-taken "take sentence") '("one fooBarBaz two.")))
    (should (equal (tome-test-taken "take file") '("one fooBarBaz two. Next one here.\n")))))

(ert-deftest tome-sub-splits-snake-and-capitals ()
  (tome-test-at "make_HTTPServer2\n" "Server"
    (should (equal (tome-test-taken "take every sub") '("make" "HTTP" "Server" "2")))))

(ert-deftest tome-paint-and-link ()
  (tome-test-at "see https://example.com/a?b=1 and foo.bar(baz) now\n" "example"
    (should (equal (tome-test-taken "take link") '("https://example.com/a?b=1"))))
  (tome-test-at "see foo.bar(baz) now\n" "bar"
    (should (equal (tome-test-taken "take paint") '("foo.bar(baz)")))))

(ert-deftest tome-paired-delimiters ()
  (tome-test-at "x (a [b {c <d> \"e\" 'f' `g`}]) y\n" "e"
    (should (equal (tome-test-taken "take quad") '("\"e\"")))
    (should (equal (tome-test-taken "take curly") '("{c <d> \"e\" 'f' `g`}")))
    (should (equal (tome-test-taken "take box") '("[b {c <d> \"e\" 'f' `g`}]")))
    (should (equal (tome-test-taken "take round") '("(a [b {c <d> \"e\" 'f' `g`}])")))
    (should (equal (tome-test-taken "take pair") '("\"e\"")))
    (should (equal (tome-test-taken "take inside curly") '("c <d> \"e\" 'f' `g`"))))
  (tome-test-at "x <d> 'f' `g` y\n" "d"
    (should (equal (tome-test-taken "take diamond") '("<d>"))))
  (tome-test-at "x <d> 'f' `g` y\n" "f"
    (should (equal (tome-test-taken "take twin") '("'f'"))))
  (tome-test-at "x <d> 'f' `g` y\n" "g"
    (should (equal (tome-test-taken "take skis") '("`g`")))))

(defconst tome-test--escaped "s = \"a\\(b \\(c\\)\\) say \\\"hi\\\" \\'yo\\' x\\[y\\]z\"\n")

(ert-deftest tome-escaped-delimiters ()
  (tome-test-at tome-test--escaped "c"
    (should (equal (tome-test-taken "take escaped round") '("\\(c\\)")))
    (should (equal (tome-test-taken "take grand escaped round") '("\\(b \\(c\\)\\)")))
    (should (equal (tome-test-taken "take every escaped round") '("\\(b \\(c\\)\\)"))))
  (tome-test-at tome-test--escaped "hi"
    (should (equal (tome-test-taken "take escaped quad") '("\\\"hi\\\"")))
    (should (equal (tome-test-taken "take inside escaped quad") '("hi"))))
  (tome-test-at tome-test--escaped "yo"
    (should (equal (tome-test-taken "take escaped twin") '("\\'yo\\'"))))
  (tome-test-at tome-test--escaped "y\\]"
    (should (equal (tome-test-taken "take escaped box") '("\\[y\\]")))
    (tome-test-from-timer "chuck inside escaped box")
    (should (string-search "x\\[\\]z" (buffer-string)))))

(ert-deftest tome-inside-and-bounds ()
  (tome-test-at "call(alpha, bravo) end\n" "end"
    (tome-test-from-timer "chuck inside round blue bomb")
    (should (equal (buffer-string) "call() end\n")))
  (tome-test-at "call(alpha, bravo) end\n" "end"
    (tome-test-from-timer "chuck bounds blue bomb")
    (should (equal (buffer-string) "callalpha, bravo end\n")))
  (tome-test-at "call(alpha, bravo) end\n" "end"
    (tome-test-from-timer "chuck round air")
    (should (equal (buffer-string) "call end\n"))))

(ert-deftest tome-head-inside-is-a-chain ()
  (tome-test-at "f(one alpha bravo) x\n" "x"
    (should (equal (tome-test-taken "take head inside round blue bomb") '("one alpha bravo")))))

(ert-deftest tome-ordinals-count-in-the-iteration-scope ()
  (tome-test-at "alpha one two bravo\nnext line\n\nother\n" "two"
    (should (equal (tome-test-taken "take second token") '("one")))
    (should (equal (tome-test-taken "take last token") '("bravo")))
    (should (equal (tome-test-taken "take second last token") '("two")))
    (should (equal (tome-test-taken "take first line") '("alpha one two bravo")))
    (should (equal (tome-test-taken "take last line") '("next line")))
    (should (equal (tome-test-taken "take first char air") '("a")))))

(ert-deftest tome-ordinal-ranges ()
  (tome-test-at "alpha one two bravo\nnext line\n" "two"
    (should (equal (tome-test-taken "take first past third token") '("alpha one two")))
    (should (equal (tome-test-taken "take first between last token") '(" one two ")))
    (should (equal (tome-test-taken "take second until last token") '("one two ")))
    (should (equal (tome-test-taken "take second last past last line") '("alpha one two bravo\nnext line")))))

(ert-deftest tome-relative-scopes ()
  (tome-test-at "alpha one two bravo\nnext line\n\nother\n" "two"
    (should (equal (tome-test-taken "take next token") '("bravo")))
    (should (equal (tome-test-taken "take previous token blue bomb") '("two")))
    (should (equal (tome-test-taken "take third previous token blue bomb") '("alpha")))
    (should (equal (tome-test-taken "take next line air") '("next line")))
    (should (equal (tome-test-taken "take next block") '("other")))))

(ert-deftest tome-every-in-the-awake-vocabulary ()
  (tome-test-at "alpha one bravo\n" "one"
    (should (equal (tome-test-taken "take every token") '("alpha" "one" "bravo")))))

(ert-deftest tome-start-of-and-end-of-are-positions ()
  (tome-test-at "alpha bravo\n" "bravo"
    (tome-test-from-timer "take end of air")
    (should (= (point) 6))
    (should-not (region-active-p))
    (tome-test-from-timer "bring air before start of blue bomb")
    (should (equal (buffer-string) "alpha alpha bravo\n"))))

(ert-deftest tome-just-leaves-the-whitespace ()
  (tome-test-at "one alpha two\n" "two"
    (tome-test-from-timer "chuck just air")
    (should (equal (buffer-string) "one  two\n"))))

(ert-deftest tome-leading-and-trailing ()
  (tome-test-at "one   alpha  two\n" "two"
    (tome-test-from-timer "chuck trailing air")
    (should (equal (buffer-string) "one   alphatwo\n"))
    (tome-test-from-timer "chuck leading air")
    (should (equal (buffer-string) "onealphatwo\n"))))

(ert-deftest tome-visible-is-the-window ()
  (tome-test-at "alpha bravo\n" "bravo"
    (should (equal (tome-test-taken "take visible") '("alpha bravo\n")))))

(ert-deftest tome-until-and-between ()
  (tome-test-at "alpha one bravo two\n" "two"
    (should (equal (tome-test-taken "take air until blue bomb") '("alpha one ")))
    (should (equal (tome-test-taken "take air between blue bomb") '(" one ")))))

(ert-deftest tome-range-end-takes-the-start-scope ()
  (tome-test-at "x alpha y\nmiddle\nz bravo w\nlast\n" "last"
    (tome-test-from-timer "chuck line air past blue bomb")
    (should (equal (buffer-string) "last\n"))))

(ert-deftest tome-every-over-a-range ()
  (tome-test-at "alpha\nmid\nbravo\n" "mid"
    (should (equal (tome-test-taken "take every line air past blue bomb") '("alpha" "mid" "bravo")))))

(ert-deftest tome-grand-is-the-enclosing-instance ()
  (tome-test-at "a (b (c) d) e\n" "c"
    (should (equal (tome-test-taken "take grand round") '("(b (c) d)")))))

(ert-deftest tome-missing-scope-changes-nothing ()
  (tome-test-at "alpha bravo\n" "bravo"
    (tome-test-from-timer "chuck round air")
    (should (equal (buffer-string) "alpha bravo\n"))
    (tome-test-from-timer "chuck fifth token")
    (should (equal (buffer-string) "alpha bravo\n"))))

(ert-deftest tome-full-line-keeps-the-indentation ()
  (tome-test-at "  alpha one  \nbravo\n" "one"
    (should (equal (tome-test-taken "take line") '("alpha one")))
    (should (equal (tome-test-taken "take full line") '("  alpha one  ")))
    (tome-test-from-timer "chuck full line")
    (should (equal (buffer-string) "bravo\n"))))

(ert-deftest tome-short-paint-and-short-block-stop-at-the-pair ()
  (tome-test-at "see foo.bar(baz.qux) now\n" "qux"
    (should (equal (tome-test-taken "take paint") '("foo.bar(baz.qux)")))
    (should (equal (tome-test-taken "take short paint") '("baz.qux"))))
  (tome-test-at "f(\n  one\n  two\n)\n" "two"
    (should (equal (tome-test-taken "take short block") '("one\n  two")))))

(ert-deftest tome-instances-of-the-target-text ()
  (tome-test-at "alpha x alpha y alphabet alpha\n" "y"
    (should (equal (tome-test-taken "take every instance air") '("alpha" "alpha" "alpha")))
    (tome-test-from-timer "change next instance air")
    (insert "b")
    (should (equal (buffer-string) "alpha x b y alphabet alpha\n"))))

(ert-deftest tome-content-and-empty-filter-lines ()
  (tome-test-at "one\n\ntwo\n  \nthree\n" "two"
    (should (equal (tome-test-taken "take content every line file") '("one" "two" "three")))
    (tome-test-from-timer "chuck empty every line file")
    (should (equal (buffer-string) "one\ntwo\nthree\n"))))

(ert-deftest tome-its-takes-the-mark-before-it ()
  (tome-test-at "alpha one\nbravo two\n" "two"
    (tome-test-from-timer "bring air after its line")
    (should (equal (buffer-string) "alpha one\nalpha\nbravo two\n"))
    (tome-test-from-timer "take its")
    (should (equal (buffer-string) "alpha one\nalpha\nbravo two\n"))))

(ert-deftest tome-slice-takes-each-line-in-the-start-columns ()
  (tome-test-at "alpha one\nxy\n\nbravo two\n" "one"
    (should (equal (tome-test-taken "take air slice blue bomb") '("alpha" "xy" "bravo")))))

(ert-deftest tome-slice-takes-a-connective ()
  (tome-test-at "alpha one\nxy\n\nbravo two\n" "one"
    (should (equal (tome-test-taken "take air slice past blue bomb") '("alpha" "xy" "bravo")))
    (should (equal (tome-test-taken "take air slice until blue bomb") '("alpha" "xy")))
    (should (equal (tome-test-taken "take air slice between blue bomb") '("xy")))))

(ert-deftest tome-scopes-inside-a-list-command ()
  (tome-test-at "alpha (x) bravo\n" "x"
    (tome-test-from-timer "chuck air and round and blue bomb")
    (should (equal (buffer-string) ""))))

;;;; Code scopes, with tree-sitter

(defconst tome-test--py
  "class Box:\n    def put(self, item, size=3):\n        # store it\n        if size > 2:\n            self.items = [item, 1, 2]\n        data = {\"key\": lambda x: x}\n        return call(item, f(size))\n")

(ert-deftest tome-code-scopes-with-tree-sitter ()
  (tome-test-python tome-test--py "1, 2"
    (should (equal (tome-test-taken "take list") '("[item, 1, 2]")))
    (should (equal (tome-test-taken "take item") '("1")))
    (should (equal (tome-test-taken "take every item") '("item" "1" "2")))
    (should (equal (tome-test-taken "take value") '("[item, 1, 2]")))
    (should (equal (tome-test-taken "take name") '("self.items")))
    (should (equal (tome-test-taken "take class") (list (substring tome-test--py 0 -1))))
    (should (equal (tome-test-taken "take condition") '("size > 2"))))
  (tome-test-python tome-test--py "x: x}"
    (should (equal (tome-test-taken "take lambda") '("lambda x: x")))
    (should (equal (tome-test-taken "take map") '("{\"key\": lambda x: x}")))
    (should (equal (tome-test-taken "take key") '("\"key\""))))
  (tome-test-python tome-test--py "ey\":"
    (should (equal (tome-test-taken "take string") '("\"key\"")))
    (should (equal (tome-test-taken "take inside string") '("key"))))
  (tome-test-python tome-test--py "size))"
    (should (equal (tome-test-taken "take call") '("f(size)")))
    (should (equal (tome-test-taken "take grand call") '("call(item, f(size))")))
    (should (equal (tome-test-taken "take first arg grand call") '("item"))))
  (tome-test-python tome-test--py "store"
    (should (equal (tome-test-taken "take comment") '("# store it")))
    (should (equal (tome-test-taken "take name funk") '("put")))
    (should (equal (tome-test-taken "take next statement") '("if size > 2:\n            self.items = [item, 1, 2]")))))

(defconst tome-test--py-branches
  "def run(a, b):\n    if a:\n        go(a)\n    elif b:\n        go(b)\n    else:\n        stop()\n    try:\n        x = obj.attr\n    except E:\n        pass\n")

(ert-deftest tome-code-parts-with-tree-sitter ()
  (tome-test-python tome-test--py "store"
    (should (equal (tome-test-taken "take class name") '("Box")))
    (should (equal (tome-test-taken "take funk name") '("put")))
    (should (equal (tome-test-taken "take params") '("(self, item, size=3)")))
    (should (equal (tome-test-taken "take every funk name file") '("put"))))
  (tome-test-python tome-test--py "size))"
    (should (equal (tome-test-taken "take invoke") '("f")))
    (should (equal (tome-test-taken "take invoke grand call") '("call")))
    (should (equal (tome-test-taken "take identifier") '("size")))
    (should (equal (tome-test-taken "take every identifier grand call") '("call" "item" "f" "size")))))

(ert-deftest tome-branches-with-tree-sitter ()
  (tome-test-python tome-test--py-branches "b)\n    else"
    (should (equal (tome-test-taken "take branch") '("elif b:\n        go(b)")))
    (should (equal (tome-test-taken "take every branch")
                   '("if a:\n        go(a)" "elif b:\n        go(b)" "else:\n        stop()")))
    (should (equal (tome-test-taken "take previous branch") '("if a:\n        go(a)")))
    (should (equal (tome-test-taken "take if state")
                   '("if a:\n        go(a)\n    elif b:\n        go(b)\n    else:\n        stop()"))))
  (tome-test-python tome-test--py-branches "obj"
    (should (equal (tome-test-taken "take branch") '("try:\n        x = obj.attr")))
    (should (equal (tome-test-taken "take next branch") '("except E:\n        pass")))))

(ert-deftest tome-code-scopes-without-tree-sitter ()
  (tome-test-with-buffer "(defun f (x)\n  ;; note\n  (list \"s\" (g x)))\n" nil
    (emacs-lisp-mode)
    (goto-char (1+ (string-search "x)))" (buffer-string))))
    (should (equal (tome-test-taken "take call") '("(g x)")))
    (goto-char (1+ (string-search "s\"" (buffer-string))))
    (should (equal (tome-test-taken "take string") '("\"s\"")))
    (goto-char (1+ (string-search "note" (buffer-string))))
    (should (equal (tome-test-taken "take comment") '(";; note")))))

(ert-deftest tome-code-vocabulary-follows-the-parser ()
  (skip-unless (and (fboundp 'treesit-language-available-p) (treesit-language-available-p 'python)))
  (tome-test-with-buffer "x = [1, 2]\n" nil
    (text-mode)
    (treesit-parser-create 'python)
    (should (eq (incant-buffer-vocabulary) 'code))))

;;; tome-modifiers-test.el ends here
