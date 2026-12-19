;; The commands a voice front end handed Tome for each phrase each
;; test says, in order, written by TOME_ERT=record (tools/compat.sh -record).
(tome-a-change-out-of-view-says-where-it-is
 ("chuck seek gamma" ("chuck seek gamma" :action "chuck" :captures (("action" "action" . "chuck") ("found" "found" ("search" . "seek")) ("text" "text" . "gamma")) :meanings ((action . "chuck") (targets "found"))))
 ("chuck seek beta" ("chuck seek beta" :action "chuck" :captures (("action" "action" . "chuck") ("found" "found" ("search" . "seek")) ("text" "text" . "beta")) :meanings ((action . "chuck") (targets "found")))))
(tome-a-character-said-with-no-character-is-refused
 ("chuck air then take car special then chuck blue bomb" ("chuck air" :action "chuck" :captures (("action" "action" . "chuck") ("target" "target" ("span" ("primitive" ("hat" ("hatletter" . "air")))))) :meanings ((action . "chuck") (targets "target"))) ("take car special" :action "take" :captures (("action" "action" . "take") ("target" "target" ("span" ("primitive" ("car" . "car") ("grapheme" ("special" . "special")))))) :meanings ((action . "take") (targets "target"))) ("chuck blue bomb" :action "chuck" :captures (("action" "action" . "chuck") ("target" "target" ("span" ("primitive" ("color" . "blue") ("hat" ("hatletter" . "bomb")))))) :meanings ((action . "chuck") (targets "target")))))
(tome-a-count-follows-a-command-for-a-mode
 ("shout here two" ("shout here two" :command "shout here" :count 2 :captures (("customcount" "customcount" . "shout here") ("small" "small" . 2)) :meanings ((command . "shout here") (fields (count . "small"))))))
(tome-a-defined-mark-is-said-by-its-name
 ("chuck anchor" ("chuck anchor" :action "chuck" :captures (("action" "action" . "chuck") ("target" "target" ("span" ("primitive" ("custommark" . "anchor"))))) :meanings ((action . "chuck") (targets "target")))))
(tome-a-deletion-pauses-to-flash-only-from-the-command-loop
 ("chuck air" ("chuck air" :action "chuck" :captures (("action" "action" . "chuck") ("target" "target" ("span" ("primitive" ("hat" ("hatletter" . "air")))))) :meanings ((action . "chuck") (targets "target"))))
 ("chuck gust" ("chuck gust" :action "chuck" :captures (("action" "action" . "chuck") ("target" "target" ("span" ("primitive" ("hat" ("hatletter" . "gust")))))) :meanings ((action . "chuck") (targets "target")))))
(tome-a-saved-macro-plays-after-a-restart
 ("macro play five" ("macro play five" :command "macro play" :text "five" :captures (("macro" "macro" . "five")) :meanings ((command . "macro play") (fields (text . "macro"))))))
(tome-abbreviations
 ("brief argument" ("brief argument" :command "brief" :name "argument" :captures (("abbreviation" "abbreviation" . "argument")) :meanings ((command . "brief") (fields (name . "abbreviation")))))
 ("brief thanks" ("brief thanks" :command "brief" :name "thanks" :captures (("abbreviation" "abbreviation" . "thanks")) :meanings ((command . "brief") (fields (name . "abbreviation")))))
 ("brief argument" ("brief argument" :command "brief" :name "argument" :captures (("abbreviation" "abbreviation" . "argument")) :meanings ((command . "brief") (fields (name . "abbreviation"))))))
(tome-actions-for-a-mode-are-heard-only-while-it-is-on
 ("shout here line" ("shout here line" :action "shout here" :captures (("customaction" "customaction" . "shout here") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("kind" ("scope" . "line")))))))) :meanings ((action . "shout here") (targets "target"))))
 ("scratch that" ("scratch that" :command "scratch that" :captures nil :meanings ((command . "scratch that")))))
(tome-actions-on-lists
 ("chuck air and gust" ("chuck air and gust" :action "chuck" :captures (("action" "action" . "chuck") ("target" "target" ("span" ("primitive" ("hat" ("hatletter" . "air")))) ("span" ("primitive" ("hat" ("hatletter" . "gust")))))) :meanings ((action . "chuck") (targets "target"))))
 ("scratch that" ("scratch that" :command "scratch that" :captures nil :meanings ((command . "scratch that"))))
 ("bring air and gust after blue bomb" ("bring air and gust after blue bomb" :action "bring" :position "after" :captures (("transfer" "transfer" . "bring") ("target_1" "target" ("span" ("primitive" ("hat" ("hatletter" . "air")))) ("span" ("primitive" ("hat" ("hatletter" . "gust"))))) ("position" "position" . "after") ("target_2" "target" ("span" ("primitive" ("color" . "blue") ("hat" ("hatletter" . "bomb")))))) :meanings ((action . "bring") (fields (position . "position")) (targets "target_1" "target_2"))))
 ("scratch that" ("scratch that" :command "scratch that" :captures nil :meanings ((command . "scratch that"))))
 ("bring air after blue bomb and gust" ("bring air after blue bomb and gust" :action "bring" :position "after" :captures (("transfer" "transfer" . "bring") ("target_1" "target" ("span" ("primitive" ("hat" ("hatletter" . "air"))))) ("position" "position" . "after") ("target_2" "target" ("span" ("primitive" ("color" . "blue") ("hat" ("hatletter" . "bomb")))) ("span" ("primitive" ("hat" ("hatletter" . "gust")))))) :meanings ((action . "bring") (fields (position . "position")) (targets "target_1" "target_2"))))
 ("scratch that" ("scratch that" :command "scratch that" :captures nil :meanings ((command . "scratch that"))))
 ("clone air and gust" ("clone air and gust" :action "clone" :captures (("action" "action" . "clone") ("target" "target" ("span" ("primitive" ("hat" ("hatletter" . "air")))) ("span" ("primitive" ("hat" ("hatletter" . "gust")))))) :meanings ((action . "clone") (targets "target"))))
 ("scratch that" ("scratch that" :command "scratch that" :captures nil :meanings ((command . "scratch that"))))
 ("move air and gust" ("move air and gust" :action "move" :captures (("transfer" "transfer" . "move") ("target" "target" ("span" ("primitive" ("hat" ("hatletter" . "air")))) ("span" ("primitive" ("hat" ("hatletter" . "gust")))))) :meanings ((action . "move") (targets "target"))))
 ("scratch that" ("scratch that" :command "scratch that" :captures nil :meanings ((command . "scratch that")))))
(tome-acts-in-selected-window-buffer
 ("chuck air" ("chuck air" :action "chuck" :captures (("action" "action" . "chuck") ("target" "target" ("span" ("primitive" ("hat" ("hatletter" . "air")))))) :meanings ((action . "chuck") (targets "target")))))
(tome-again-repeats-a-typed-command
 ("again" ("again" :command "again" :captures nil :meanings ((command . "again"))))
 ("twice" ("twice" :command "twice" :captures nil :meanings ((command . "twice"))))
 ("spell air" ("spell air" :command "spell" :text (("letter" . "a")) :captures (("letters" "letters" ("letter" . "a"))) :meanings ((command . "spell") (fields (text . "letters")))))
 ("again" ("again" :command "again" :captures nil :meanings ((command . "again")))))
(tome-arrange-orders-targets-by-position
 ("arrange blue bomb and air" ("arrange blue bomb and air" :action "arrange" :captures (("action" "action" . "arrange") ("target" "target" ("span" ("primitive" ("color" . "blue") ("hat" ("hatletter" . "bomb")))) ("span" ("primitive" ("hat" ("hatletter" . "air")))))) :meanings ((action . "arrange") (targets "target")))))
(tome-arrange-orders-the-lines-of-a-target
 ("arrange this past air" ("arrange this past air" :action "arrange" :captures (("action" "action" . "arrange") ("target" "target" ("span" ("primitive" ("mark" . "this")) ("connective" ("range" . "past")) ("primitive" ("hat" ("hatletter" . "air")))))) :meanings ((action . "arrange") (targets "target")))))
(tome-asleep-ignores-commands-until-wake
 ("sleep now" ("sleep now" :command "sleep now" :captures nil :meanings ((command . "sleep now"))))
 ("chuck air")
 ("scratch that")
 ("wake up" ("wake up" :command "wake" :captures nil :meanings ((command . "wake"))))
 ("chuck air" ("chuck air" :action "chuck" :captures (("action" "action" . "chuck") ("target" "target" ("span" ("primitive" ("hat" ("hatletter" . "air")))))) :meanings ((action . "chuck") (targets "target")))))
(tome-attribute-with-tree-sitter
 ("take attribute" ("take attribute" :action "take" :captures (("action" "action" . "take") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("kind" ("codescope" . "attribute")))))))) :meanings ((action . "take") (targets "target")))))
(tome-branches-with-tree-sitter
 ("take branch" ("take branch" :action "take" :captures (("action" "action" . "take") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("kind" ("codescope" . "branch")))))))) :meanings ((action . "take") (targets "target"))))
 ("take every branch" ("take every branch" :action "take" :captures (("action" "action" . "take") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("every" . "every") ("kind" ("codescope" . "branch")))))))) :meanings ((action . "take") (targets "target"))))
 ("take previous branch" ("take previous branch" :action "take" :captures (("action" "action" . "take") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("relative" . "previous") ("kind" ("codescope" . "branch")))))))) :meanings ((action . "take") (targets "target"))))
 ("take if state" ("take if state" :action "take" :captures (("action" "action" . "take") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("kind" ("codescope" . "if state")))))))) :meanings ((action . "take") (targets "target"))))
 ("take branch" ("take branch" :action "take" :captures (("action" "action" . "take") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("kind" ("codescope" . "branch")))))))) :meanings ((action . "take") (targets "target"))))
 ("take next branch" ("take next branch" :action "take" :captures (("action" "action" . "take") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("relative" . "next") ("kind" ("codescope" . "branch")))))))) :meanings ((action . "take") (targets "target")))))
(tome-break-starts-a-line-at-the-target
 ("break blue bomb" ("break blue bomb" :action "break" :captures (("action" "action" . "break") ("target" "target" ("span" ("primitive" ("color" . "blue") ("hat" ("hatletter" . "bomb")))))) :meanings ((action . "break") (targets "target")))))
(tome-bridge-answers-run-once-the-command-it-read-ran
 ("go ahead" ("go ahead" :command "go ahead" :captures nil :meanings ((command . "go ahead")))))
(tome-bring-after-arg-in-a-call-spanning-lines
 ("bring blue cap after arg blue air" ("bring blue cap after arg blue air" :action "bring" :position "after" :captures (("transfer" "transfer" . "bring") ("target_1" "target" ("span" ("primitive" ("color" . "blue") ("hat" ("hatletter" . "cap"))))) ("position" "position" . "after") ("target_2" "target" ("span" ("primitive" ("chain" ("mod" ("kind" ("codescope" . "arg")))) ("color" . "blue") ("hat" ("hatletter" . "air")))))) :meanings ((action . "bring") (fields (position . "position")) (targets "target_1" "target_2")))))
(tome-bring-copies-target-to-point
 ("bring blue bomb" ("bring blue bomb" :action "bring" :captures (("transfer" "transfer" . "bring") ("target" "target" ("span" ("primitive" ("color" . "blue") ("hat" ("hatletter" . "bomb")))))) :meanings ((action . "bring") (targets "target")))))
(tome-bring-funk-after-funk-leaves-a-blank-line
 ("bring funk blue lamp after funk red pit" ("bring funk blue lamp after funk red pit" :action "bring" :position "after" :captures (("transfer" "transfer" . "bring") ("target_1" "target" ("span" ("primitive" ("chain" ("mod" ("kind" ("codescope" . "funk")))) ("color" . "blue") ("hat" ("hatletter" . "lamp"))))) ("position" "position" . "after") ("target_2" "target" ("span" ("primitive" ("chain" ("mod" ("kind" ("codescope" . "funk")))) ("color" . "red") ("hat" ("hatletter" . "pit")))))) :meanings ((action . "bring") (fields (position . "position")) (targets "target_1" "target_2")))))
(tome-bring-to-a-destination
 ("bring air after gust" ("bring air after gust" :action "bring" :position "after" :captures (("transfer" "transfer" . "bring") ("target_1" "target" ("span" ("primitive" ("hat" ("hatletter" . "air"))))) ("position" "position" . "after") ("target_2" "target" ("span" ("primitive" ("hat" ("hatletter" . "gust")))))) :meanings ((action . "bring") (fields (position . "position")) (targets "target_1" "target_2"))))
 ("bring gust before air" ("bring gust before air" :action "bring" :position "before" :captures (("transfer" "transfer" . "bring") ("target_1" "target" ("span" ("primitive" ("hat" ("hatletter" . "gust"))))) ("position" "position" . "before") ("target_2" "target" ("span" ("primitive" ("hat" ("hatletter" . "air")))))) :meanings ((action . "bring") (fields (position . "position")) (targets "target_1" "target_2"))))
 ("bring air to blue bomb" ("bring air to blue bomb" :action "bring" :position "to" :captures (("transfer" "transfer" . "bring") ("target_1" "target" ("span" ("primitive" ("hat" ("hatletter" . "air"))))) ("position" "position" . "to") ("target_2" "target" ("span" ("primitive" ("color" . "blue") ("hat" ("hatletter" . "bomb")))))) :meanings ((action . "bring") (fields (position . "position")) (targets "target_1" "target_2")))))
(tome-brings-text-from-another-window-here
 ("bring blue bomb" ("bring blue bomb" :action "bring" :captures (("transfer" "transfer" . "bring") ("target" "target" ("span" ("primitive" ("color" . "blue") ("hat" ("hatletter" . "bomb")))))) :meanings ((action . "bring") (targets "target")))))
(tome-call-alone-wraps-the-selection
 ("take blue bomb" ("take blue bomb" :action "take" :captures (("action" "action" . "take") ("target" "target" ("span" ("primitive" ("color" . "blue") ("hat" ("hatletter" . "bomb")))))) :meanings ((action . "take") (targets "target"))))
 ("call air" ("call air" :action "call" :captures (("callaction" "callaction" . "call") ("target" "target" ("span" ("primitive" ("hat" ("hatletter" . "air")))))) :meanings ((action . "call") (targets "target")))))
(tome-call-on-an-empty-cursor-leaves-point-inside
 ("call air" ("call air" :action "call" :captures (("callaction" "callaction" . "call") ("target" "target" ("span" ("primitive" ("hat" ("hatletter" . "air")))))) :meanings ((action . "call") (targets "target")))))
(tome-call-wraps-a-target-as-a-call
 ("call air on blue bomb" ("call air on blue bomb" :action "call" :captures (("callaction" "callaction" . "call") ("target_1" "target" ("span" ("primitive" ("hat" ("hatletter" . "air"))))) ("target_2" "target" ("span" ("primitive" ("color" . "blue") ("hat" ("hatletter" . "bomb")))))) :meanings ((action . "call") (targets "target_1" "target_2")))))
(tome-cancel-abandons-the-prompt
 ("run tome test ping" ("run tome test ping" :command "run" :name "tome test ping" :captures (("emacs" "emacs" . "tome test ping")) :meanings ((command . "run") (fields (name . "emacs")))))
 ("cancel" ("cancel" :command "cancel" :captures nil :meanings ((command . "cancel")))))
(tome-cancel-cancel-drops-the-command
 ("chuck air cancel cancel" ("chuck air cancel cancel" :drop t))
 ("say hello cancel cancel" ("say hello cancel cancel" :drop t)))
(tome-carve-kills-the-target
 ("carve blue bomb" ("carve blue bomb" :action "carve" :captures (("action" "action" . "carve") ("target" "target" ("span" ("primitive" ("color" . "blue") ("hat" ("hatletter" . "bomb")))))) :meanings ((action . "carve") (targets "target")))))
(tome-chain-again-repeats-its-last-command
 ("press air then press bomb" ("press air" :command "key" :keys (("key" ("unmodified" ("letter" . "a")))) :captures (("press" "press" . "press") ("keys" "keys" ("key" ("unmodified" ("letter" . "a"))))) :meanings ((command . "key") (fields (keys . "keys")))) ("press bomb" :command "key" :keys (("key" ("unmodified" ("letter" . "b")))) :captures (("press" "press" . "press") ("keys" "keys" ("key" ("unmodified" ("letter" . "b"))))) :meanings ((command . "key") (fields (keys . "keys")))))
 ("again" ("again" :command "again" :captures nil :meanings ((command . "again")))))
(tome-chain-goes-on-after-dictation-ended-by-over
 ("snake hello world over chuck air" ("snake hello world" :command "dictate" :formatter "snake" :text "hello world" :captures (("formatter" "formatter" . "snake") ("text" "text" . "hello world")) :meanings ((command . "dictate") (fields (formatter . "formatter") (text . "text")))) ("chuck air" :action "chuck" :captures (("action" "action" . "chuck") ("target" "target" ("span" ("primitive" ("hat" ("hatletter" . "air")))))) :meanings ((action . "chuck") (targets "target")))))
(tome-chain-hat-leaves-out-text-inserted-at-it
 ("bring blue bomb before air then chuck air" ("bring blue bomb before air" :action "bring" :position "before" :captures (("transfer" "transfer" . "bring") ("target_1" "target" ("span" ("primitive" ("color" . "blue") ("hat" ("hatletter" . "bomb"))))) ("position" "position" . "before") ("target_2" "target" ("span" ("primitive" ("hat" ("hatletter" . "air")))))) :meanings ((action . "bring") (fields (position . "position")) (targets "target_1" "target_2"))) ("chuck air" :action "chuck" :captures (("action" "action" . "chuck") ("target" "target" ("span" ("primitive" ("hat" ("hatletter" . "air")))))) :meanings ((action . "chuck") (targets "target")))))
(tome-chain-joins-longer-commands-without-then
 ("chuck air chuck blue bomb" ("chuck air" :action "chuck" :captures (("action" "action" . "chuck") ("target" "target" ("span" ("primitive" ("hat" ("hatletter" . "air")))))) :meanings ((action . "chuck") (targets "target"))) ("chuck blue bomb" :action "chuck" :captures (("action" "action" . "chuck") ("target" "target" ("span" ("primitive" ("color" . "blue") ("hat" ("hatletter" . "bomb")))))) :meanings ((action . "chuck") (targets "target")))))
(tome-chain-keeps-its-vocabulary-until-the-last-command
 ("force python then chuck air" ("force python" :command "force" :language "python" :captures (("language" "language" . "python")) :meanings ((command . "force") (fields (language . "language")))) ("chuck air" :action "chuck" :captures (("action" "action" . "chuck") ("target" "target" ("span" ("primitive" ("hat" ("hatletter" . "air")))))) :meanings ((action . "chuck") (targets "target")))))
(tome-chain-names-the-hats-as-they-were-when-heard
 ("chuck air then chuck blue bomb" ("chuck air" :action "chuck" :captures (("action" "action" . "chuck") ("target" "target" ("span" ("primitive" ("hat" ("hatletter" . "air")))))) :meanings ((action . "chuck") (targets "target"))) ("chuck blue bomb" :action "chuck" :captures (("action" "action" . "chuck") ("target" "target" ("span" ("primitive" ("color" . "blue") ("hat" ("hatletter" . "bomb")))))) :meanings ((action . "chuck") (targets "target")))))
(tome-chain-refuses-a-hat-whose-buffer-is-gone
 ("shout here then chuck air" ("shout here" :command "shout here" :captures (("customcommand" "customcommand" . "shout here")) :meanings ((command . "shout here"))) ("chuck air" :action "chuck" :captures (("action" "action" . "chuck") ("target" "target" ("span" ("primitive" ("hat" ("hatletter" . "air")))))) :meanings ((action . "chuck") (targets "target")))))
(tome-chain-runs-each-command-as-its-own-step
 ("chuck air then chuck blue bomb" ("chuck air" :action "chuck" :captures (("action" "action" . "chuck") ("target" "target" ("span" ("primitive" ("hat" ("hatletter" . "air")))))) :meanings ((action . "chuck") (targets "target"))) ("chuck blue bomb" :action "chuck" :captures (("action" "action" . "chuck") ("target" "target" ("span" ("primitive" ("color" . "blue") ("hat" ("hatletter" . "bomb")))))) :meanings ((action . "chuck") (targets "target"))))
 ("scratch that" ("scratch that" :command "scratch that" :captures nil :meanings ((command . "scratch that")))))
(tome-chain-stops-at-a-refusal
 ("chuck air then chuck blue cap then chuck blue bomb" ("chuck air" :action "chuck" :captures (("action" "action" . "chuck") ("target" "target" ("span" ("primitive" ("hat" ("hatletter" . "air")))))) :meanings ((action . "chuck") (targets "target"))) ("chuck blue cap" :action "chuck" :captures (("action" "action" . "chuck") ("target" "target" ("span" ("primitive" ("color" . "blue") ("hat" ("hatletter" . "cap")))))) :meanings ((action . "chuck") (targets "target"))) ("chuck blue bomb" :action "chuck" :captures (("action" "action" . "chuck") ("target" "target" ("span" ("primitive" ("color" . "blue") ("hat" ("hatletter" . "bomb")))))) :meanings ((action . "chuck") (targets "target")))))
(tome-chain-stops-when-an-emacs-command-refuses
 ("shout here then chuck air" ("shout here" :command "shout here" :captures (("customcommand" "customcommand" . "shout here")) :meanings ((command . "shout here"))) ("chuck air" :action "chuck" :captures (("action" "action" . "chuck") ("target" "target" ("span" ("primitive" ("hat" ("hatletter" . "air")))))) :meanings ((action . "chuck") (targets "target")))))
(tome-change-clears-the-target-for-typing
 ("change blue bomb" ("change blue bomb" :action "change" :captures (("action" "action" . "change") ("target" "target" ("span" ("primitive" ("color" . "blue") ("hat" ("hatletter" . "bomb")))))) :meanings ((action . "change") (targets "target")))))
(tome-changed-text-is-highlighted-unless-typed-at-the-cursor
 ("bring air after blue bomb" ("bring air after blue bomb" :action "bring" :position "after" :captures (("transfer" "transfer" . "bring") ("target_1" "target" ("span" ("primitive" ("hat" ("hatletter" . "air"))))) ("position" "position" . "after") ("target_2" "target" ("span" ("primitive" ("color" . "blue") ("hat" ("hatletter" . "bomb")))))) :meanings ((action . "bring") (fields (position . "position")) (targets "target_1" "target_2"))))
 ("bring air" ("bring air" :action "bring" :captures (("transfer" "transfer" . "bring") ("target" "target" ("span" ("primitive" ("hat" ("hatletter" . "air")))))) :meanings ((action . "bring") (targets "target"))))
 ("format all cap at air" ("format all cap at air" :action "format" :formatter "all cap" :captures (("reformat" "reformat" . "format") ("formatter" "formatter" . "all cap") ("target" "target" ("span" ("primitive" ("hat" ("hatletter" . "air")))))) :meanings ((action . "format") (fields (formatter . "formatter")) (targets "target")))))
(tome-chuck-at-line-edges
 ("chuck air" ("chuck air" :action "chuck" :captures (("action" "action" . "chuck") ("target" "target" ("span" ("primitive" ("hat" ("hatletter" . "air")))))) :meanings ((action . "chuck") (targets "target"))))
 ("chuck gust" ("chuck gust" :action "chuck" :captures (("action" "action" . "chuck") ("target" "target" ("span" ("primitive" ("hat" ("hatletter" . "gust")))))) :meanings ((action . "chuck") (targets "target")))))
(tome-chuck-deletes-token-and-one-space
 ("chuck blue bomb" ("chuck blue bomb" :action "chuck" :captures (("action" "action" . "chuck") ("target" "target" ("span" ("primitive" ("color" . "blue") ("hat" ("hatletter" . "bomb")))))) :meanings ((action . "chuck") (targets "target")))))
(tome-clone-copies-after-itself
 ("clone blue bomb" ("clone blue bomb" :action "clone" :captures (("action" "action" . "clone") ("target" "target" ("span" ("primitive" ("color" . "blue") ("hat" ("hatletter" . "bomb")))))) :meanings ((action . "clone") (targets "target")))))
(tome-clone-line-keeps-indentation
 ("clone line pink lamp" ("clone line pink lamp" :action "clone" :captures (("action" "action" . "clone") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("kind" ("scope" . "line")))) ("color" . "pink") ("hat" ("hatletter" . "lamp")))))) :meanings ((action . "clone") (targets "target")))))
(tome-clone-up-copies-above
 ("clone up line air" ("clone up line air" :action "clone up" :captures (("action" "action" . "clone up") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("kind" ("scope" . "line")))) ("hat" ("hatletter" . "air")))))) :meanings ((action . "clone up") (targets "target")))))
(tome-code-follows-code-blocks-and-forced-languages
 ("math minus" ("math minus" :command "math" :name "minus" :captures (("operator" "operator" . "minus")) :meanings ((command . "math") (fields (name . "operator")))))
 ("math minus" ("math minus" :command "math" :name "minus" :captures (("operator" "operator" . "minus")) :meanings ((command . "math") (fields (name . "operator")))))
 ("force python" ("force python" :command "force" :language "python" :captures (("language" "language" . "python")) :meanings ((command . "force") (fields (language . "language")))))
 ("put import" ("put import" :command "put" :name "import" :captures (("keyword" "keyword" . "import")) :meanings ((command . "put") (fields (name . "keyword"))))))
(tome-code-follows-the-major-mode
 ("math plus" ("math plus" :command "math" :name "plus" :captures (("operator" "operator" . "plus")) :meanings ((command . "math") (fields (name . "operator")))))
 ("math plus" ("math plus" :command "math" :name "plus" :captures (("operator" "operator" . "plus")) :meanings ((command . "math") (fields (name . "operator")))))
 ("math plus" ("math plus" :command "math" :name "plus" :captures (("operator" "operator" . "plus")) :meanings ((command . "math") (fields (name . "operator")))))
 ("is equal" ("is equal" :command "is" :name "equal" :captures (("comparison" "comparison" . "equal")) :meanings ((command . "is") (fields (name . "comparison"))))))
(tome-code-formatters-and-words-can-be-added
 ("shout hello there" ("shout hello there" :command "dictate" :formatter "shout" :text "hello there" :captures (("formatter" "formatter" . "shout") ("text" "text" . "hello there")) :meanings ((command . "dictate") (fields (formatter . "formatter") (text . "text")))))
 ("funky go" ("funky go" :command "funky" :text "go" :captures (("text" "text" . "go")) :meanings ((command . "funky") (fields (text . "text")))))
 ("math spaceship" ("math spaceship" :command "math" :name "spaceship" :captures (("operator" "operator" . "spaceship")) :meanings ((command . "math") (fields (name . "operator")))))
 ("put return" ("put return" :command "put" :name "return" :captures (("keyword" "keyword" . "return")) :meanings ((command . "put") (fields (name . "keyword")))))
 ("show wrap line" ("show wrap line" :action "wrap" :snippet "show" :captures (("snippet" "snippet" . "show") ("snipwrap" "snipwrap" . "wrap") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("kind" ("scope" . "line")))))))) :meanings ((action . "wrap") (fields (snippet . "snippet")) (targets "target")))))
(tome-code-is-one-voice-command
 ("math plus" ("math plus" :command "math" :name "plus" :captures (("operator" "operator" . "plus")) :meanings ((command . "math") (fields (name . "operator")))))
 ("scratch that" ("scratch that" :command "scratch that" :captures nil :meanings ((command . "scratch that")))))
(tome-code-languages
 ("math plus" ("math plus" :command "math" :name "plus" :captures (("operator" "operator" . "plus")) :meanings ((command . "math") (fields (name . "operator")))))
 ("math times equals" ("math times equals" :command "math" :name "times equals" :captures (("operator" "operator" . "times equals")) :meanings ((command . "math") (fields (name . "operator")))))
 ("is not none" ("is not none" :command "is" :name "not none" :captures (("comparison" "comparison" . "not none")) :meanings ((command . "is") (fields (name . "comparison")))))
 ("math lambda" ("math lambda" :command "math" :name "lambda" :captures (("operator" "operator" . "lambda")) :meanings ((command . "math") (fields (name . "operator")))))
 ("put return" ("put return" :command "put" :name "return" :captures (("keyword" "keyword" . "return")) :meanings ((command . "put") (fields (name . "keyword")))))
 ("put true" ("put true" :command "put" :name "true" :captures (("keyword" "keyword" . "true")) :meanings ((command . "put") (fields (name . "keyword")))))
 ("put true" ("put true" :command "put" :name "true" :captures (("keyword" "keyword" . "true")) :meanings ((command . "put") (fields (name . "keyword")))))
 ("type integer" ("type integer" :command "type" :name "integer" :captures (("codetype" "codetype" . "integer")) :meanings ((command . "type") (fields (name . "codetype")))))
 ("returns frozen set" ("returns frozen set" :command "returns" :name "frozen set" :captures (("codetype" "codetype" . "frozen set")) :meanings ((command . "returns") (fields (name . "codetype")))))
 ("funky get user name" ("funky get user name" :command "funky" :text "get user name" :captures (("text" "text" . "get user name")) :meanings ((command . "funky") (fields (text . "text")))))
 ("say self" ("say self" :command "dictate" :formatter "say" :text "self" :captures (("formatter" "formatter" . "say") ("text" "text" . "self")) :meanings ((command . "dictate") (fields (formatter . "formatter") (text . "text")))))
 ("snip if" ("snip if" :action "snip" :snippet "if" :captures (("snip" "snip" . "snip") ("snippet" "snippet" . "if")) :meanings ((action . "snip") (fields (snippet . "snippet")))))
 ("say ready" ("say ready" :command "dictate" :formatter "say" :text "ready" :captures (("formatter" "formatter" . "say") ("text" "text" . "ready")) :meanings ((command . "dictate") (fields (formatter . "formatter") (text . "text")))))
 ("snip while" ("snip while" :action "snip" :snippet "while" :captures (("snip" "snip" . "snip") ("snippet" "snippet" . "while")) :meanings ((action . "snip") (fields (snippet . "snippet")))))
 ("for wrap line" ("for wrap line" :action "wrap" :snippet "for" :captures (("snippet" "snippet" . "for") ("snipwrap" "snipwrap" . "wrap") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("kind" ("scope" . "line")))))))) :meanings ((action . "wrap") (fields (snippet . "snippet")) (targets "target"))))
 ("while wrap three lines" ("while wrap three lines" :action "wrap" :snippet "while" :captures (("snippet" "snippet" . "while") ("snipwrap" "snipwrap" . "wrap") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("small" . 3) ("pkind" ("plural" . "lines")))))))) :meanings ((action . "wrap") (fields (snippet . "snippet")) (targets "target"))))
 ("math plus" ("math plus" :command "math" :name "plus" :captures (("operator" "operator" . "plus")) :meanings ((command . "math") (fields (name . "operator")))))
 ("say one" ("say one" :command "dictate" :formatter "say" :text "one" :captures (("formatter" "formatter" . "say") ("text" "text" . "one")) :meanings ((command . "dictate") (fields (formatter . "formatter") (text . "text")))))
 ("is equal" ("is equal" :command "is" :name "equal" :captures (("comparison" "comparison" . "equal")) :meanings ((command . "is") (fields (name . "comparison")))))
 ("put let star" ("put let star" :command "put" :name "let star" :captures (("keyword" "keyword" . "let star")) :meanings ((command . "put") (fields (name . "keyword")))))
 ("funky get user" ("funky get user" :command "funky" :text "get user" :captures (("text" "text" . "get user")) :meanings ((command . "funky") (fields (text . "text")))))
 ("snip when" ("snip when" :action "snip" :snippet "when" :captures (("snip" "snip" . "snip") ("snippet" "snippet" . "when")) :meanings ((action . "snip") (fields (snippet . "snippet")))))
 ("type integer" ("type integer" :command "type" :name "integer" :captures (("codetype" "codetype" . "integer")) :meanings ((command . "type") (fields (name . "codetype")))))
 ("put yield" ("put yield" :command "put" :name "yield" :captures (("keyword" "keyword" . "yield")) :meanings ((command . "put") (fields (name . "keyword")))))
 ("math floor divide" ("math floor divide" :command "math" :name "floor divide" :captures (("operator" "operator" . "floor divide")) :meanings ((command . "math") (fields (name . "operator")))))
 ("snip class" ("snip class" :action "snip" :snippet "class" :captures (("snip" "snip" . "snip") ("snippet" "snippet" . "class")) :meanings ((action . "snip") (fields (snippet . "snippet")))))
 ("is equal" ("is equal" :command "is" :name "equal" :captures (("comparison" "comparison" . "equal")) :meanings ((command . "is") (fields (name . "comparison")))))
 ("is weak equal" ("is weak equal" :command "is" :name "weak equal" :captures (("comparison" "comparison" . "weak equal")) :meanings ((command . "is") (fields (name . "comparison")))))
 ("funky get user" ("funky get user" :command "funky" :text "get user" :captures (("text" "text" . "get user")) :meanings ((command . "funky") (fields (text . "text")))))
 ("snip if" ("snip if" :action "snip" :snippet "if" :captures (("snip" "snip" . "snip") ("snippet" "snippet" . "if")) :meanings ((action . "snip") (fields (snippet . "snippet")))))
 ("say ok" ("say ok" :command "dictate" :formatter "say" :text "ok" :captures (("formatter" "formatter" . "say") ("text" "text" . "ok")) :meanings ((command . "dictate") (fields (formatter . "formatter") (text . "text")))))
 ("snip try" ("snip try" :action "snip" :snippet "try" :captures (("snip" "snip" . "snip") ("snippet" "snippet" . "try")) :meanings ((action . "snip") (fields (snippet . "snippet")))))
 ("type integer" ("type integer" :command "type" :name "integer" :captures (("codetype" "codetype" . "integer")) :meanings ((command . "type") (fields (name . "codetype")))))
 ("returns number" ("returns number" :command "returns" :name "number" :captures (("codetype" "codetype" . "number")) :meanings ((command . "returns") (fields (name . "codetype")))))
 ("put interface" ("put interface" :command "put" :name "interface" :captures (("keyword" "keyword" . "interface")) :meanings ((command . "put") (fields (name . "keyword")))))
 ("is weak equal" ("is weak equal" :command "is" :name "weak equal" :captures (("comparison" "comparison" . "weak equal")) :meanings ((command . "is") (fields (name . "comparison")))))
 ("type string" ("type string" :command "type" :name "string" :captures (("codetype" "codetype" . "string")) :meanings ((command . "type") (fields (name . "codetype")))))
 ("is not none" ("is not none" :command "is" :name "not none" :captures (("comparison" "comparison" . "not none")) :meanings ((command . "is") (fields (name . "comparison")))))
 ("funky get user" ("funky get user" :command "funky" :text "get user" :captures (("text" "text" . "get user")) :meanings ((command . "funky") (fields (text . "text")))))
 ("put fall through" ("put fall through" :command "put" :name "fall through" :captures (("keyword" "keyword" . "fall through")) :meanings ((command . "put") (fields (name . "keyword")))))
 ("snip switch" ("snip switch" :action "snip" :snippet "switch" :captures (("snip" "snip" . "snip") ("snippet" "snippet" . "switch")) :meanings ((action . "snip") (fields (snippet . "snippet")))))
 ("math power" ("math power" :command "math" :name "power" :captures (("operator" "operator" . "power")) :meanings ((command . "math") (fields (name . "operator")))))
 ("if wrap four lines" ("if wrap four lines" :action "wrap" :snippet "if" :captures (("snippet" "snippet" . "if") ("snipwrap" "snipwrap" . "wrap") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("small" . 4) ("pkind" ("plural" . "lines")))))))) :meanings ((action . "wrap") (fields (snippet . "snippet")) (targets "target"))))
 ("funky get user" ("funky get user" :command "funky" :text "get user" :captures (("text" "text" . "get user")) :meanings ((command . "funky") (fields (text . "text")))))
 ("say x" ("say x" :command "dictate" :formatter "say" :text "x" :captures (("formatter" "formatter" . "say") ("text" "text" . "x")) :meanings ((command . "dictate") (fields (formatter . "formatter") (text . "text")))))
 ("returns slice" ("returns slice" :command "returns" :name "slice" :captures (("codetype" "codetype" . "slice")) :meanings ((command . "returns") (fields (name . "codetype")))))
 ("math power" ("math power" :command "math" :name "power" :captures (("operator" "operator" . "power")) :meanings ((command . "math") (fields (name . "operator")))))
 ("snip else when" ("snip else when" :action "snip" :snippet "else when" :captures (("snip" "snip" . "snip") ("snippet" "snippet" . "else when")) :meanings ((action . "snip") (fields (snippet . "snippet")))))
 ("math dereference" ("math dereference" :command "math" :name "dereference" :captures (("operator" "operator" . "dereference")) :meanings ((command . "math") (fields (name . "operator")))))
 ("put type define" ("put type define" :command "put" :name "type define" :captures (("keyword" "keyword" . "type define")) :meanings ((command . "put") (fields (name . "keyword")))))
 ("snip for" ("snip for" :action "snip" :snippet "for" :captures (("snip" "snip" . "snip") ("snippet" "snippet" . "for")) :meanings ((action . "snip") (fields (snippet . "snippet")))))
 ("returns integer" ("returns integer" :command "returns" :name "integer" :captures (("codetype" "codetype" . "integer")) :meanings ((command . "returns") (fields (name . "codetype")))))
 ("is none" ("is none" :command "is" :name "none" :captures (("comparison" "comparison" . "none")) :meanings ((command . "is") (fields (name . "comparison")))))
 ("type vector" ("type vector" :command "type" :name "vector" :captures (("codetype" "codetype" . "vector")) :meanings ((command . "type") (fields (name . "codetype")))))
 ("put type define" ("put type define" :command "put" :name "type define" :captures (("keyword" "keyword" . "type define")) :meanings ((command . "put") (fields (name . "keyword")))))
 ("funky get user" ("funky get user" :command "funky" :text "get user" :captures (("text" "text" . "get user")) :meanings ((command . "funky") (fields (text . "text")))))
 ("put extends" ("put extends" :command "put" :name "extends" :captures (("keyword" "keyword" . "extends")) :meanings ((command . "put") (fields (name . "keyword")))))
 ("math dereference" ("math dereference" :command "math" :name "dereference" :captures (("operator" "operator" . "dereference")) :meanings ((command . "math") (fields (name . "operator")))))
 ("is type integer" ("is type integer" :command "is type" :name "integer" :captures (("codetype" "codetype" . "integer")) :meanings ((command . "is type") (fields (name . "codetype")))))
 ("self dot" ("self dot" :command "phrase" :name "self dot" :captures (("phrase" "phrase" . "self dot")) :meanings ((command . "phrase") (fields (name . "phrase")))))
 ("block comment" ("block comment" :command "phrase" :name "block comment" :captures (("phrase" "phrase" . "block comment")) :meanings ((command . "phrase") (fields (name . "phrase")))))
 ("dunder in it" ("dunder in it" :command "phrase" :name "dunder in it" :captures (("phrase" "phrase" . "dunder in it")) :meanings ((command . "phrase") (fields (name . "phrase")))))
 ("from import" ("from import" :command "phrase" :name "from import" :captures (("phrase" "phrase" . "from import")) :meanings ((command . "phrase") (fields (name . "phrase")))))
 ("block comment" ("block comment" :command "phrase" :name "block comment" :captures (("phrase" "phrase" . "block comment")) :meanings ((command . "phrase") (fields (name . "phrase")))))
 ("funk length" ("funk length" :command "funk" :name "length" :captures (("codefunction" "codefunction" . "length")) :meanings ((command . "funk") (fields (name . "codefunction")))))
 ("dot append" ("dot append" :command "dot" :name "append" :captures (("codemethod" "codemethod" . "append")) :meanings ((command . "dot") (fields (name . "codemethod")))))
 ("import jason" ("import jason" :command "import" :name "jason" :captures (("library" "library" . "jason")) :meanings ((command . "import") (fields (name . "library")))))
 ("anno data class" ("anno data class" :command "anno" :name "data class" :captures (("annotation" "annotation" . "data class")) :meanings ((command . "anno") (fields (name . "annotation")))))
 ("raise value error" ("raise value error" :command "raise" :name "value error" :captures (("exception" "exception" . "value error")) :meanings ((command . "raise") (fields (name . "exception")))))
 ("except key error" ("except key error" :command "except" :name "key error" :captures (("exception" "exception" . "key error")) :meanings ((command . "except") (fields (name . "exception")))))
 ("cast to integer" ("cast to integer" :command "cast to" :name "integer" :captures (("codetype" "codetype" . "integer")) :meanings ((command . "cast to") (fields (name . "codetype")))))
 ("dot push" ("dot push" :command "dot" :name "push" :captures (("codemethod" "codemethod" . "push")) :meanings ((command . "dot") (fields (name . "codemethod")))))
 ("funk message" ("funk message" :command "funk" :name "message" :captures (("codefunction" "codefunction" . "message")) :meanings ((command . "funk") (fields (name . "codefunction")))))
 ("import c l lib" ("import c l lib" :command "import" :name "c l lib" :captures (("library" "library" . "c l lib")) :meanings ((command . "import") (fields (name . "library")))))
 ("raise user error" ("raise user error" :command "raise" :name "user error" :captures (("exception" "exception" . "user error")) :meanings ((command . "raise") (fields (name . "exception")))))
 ("is type integer" ("is type integer" :command "is type" :name "integer" :captures (("codetype" "codetype" . "integer")) :meanings ((command . "is type") (fields (name . "codetype")))))
 ("include standard int" ("include standard int" :command "include" :name "standard int" :captures (("library" "library" . "standard int")) :meanings ((command . "include") (fields (name . "library")))))
 ("cast to integer" ("cast to integer" :command "cast to" :name "integer" :captures (("codetype" "codetype" . "integer")) :meanings ((command . "cast to") (fields (name . "codetype")))))
 ("block comment" ("block comment" :command "phrase" :name "block comment" :captures (("phrase" "phrase" . "block comment")) :meanings ((command . "phrase") (fields (name . "phrase")))))
 ("self dot" ("self dot" :command "phrase" :name "self dot" :captures (("phrase" "phrase" . "self dot")) :meanings ((command . "phrase") (fields (name . "phrase")))))
 ("self dot" ("self dot" :command "phrase" :name "self dot" :captures (("phrase" "phrase" . "self dot")) :meanings ((command . "phrase") (fields (name . "phrase")))))
 ("dot push back" ("dot push back" :command "dot" :name "push back" :captures (("codemethod" "codemethod" . "push back")) :meanings ((command . "dot") (fields (name . "codemethod")))))
 ("import i o stream" ("import i o stream" :command "import" :name "i o stream" :captures (("library" "library" . "i o stream")) :meanings ((command . "import") (fields (name . "library")))))
 ("anno override" ("anno override" :command "anno" :name "override" :captures (("annotation" "annotation" . "override")) :meanings ((command . "anno") (fields (name . "annotation")))))
 ("except i o exception" ("except i o exception" :command "except" :name "i o exception" :captures (("exception" "exception" . "i o exception")) :meanings ((command . "except") (fields (name . "exception")))))
 ("import file system" ("import file system" :command "import" :name "file system" :captures (("library" "library" . "file system")) :meanings ((command . "import") (fields (name . "library")))))
 ("funk log" ("funk log" :command "funk" :name "log" :captures (("codefunction" "codefunction" . "log")) :meanings ((command . "funk") (fields (name . "codefunction")))))
 ("except error" ("except error" :command "except" :name "error" :captures (("exception" "exception" . "error")) :meanings ((command . "except") (fields (name . "exception")))))
 ("is type string" ("is type string" :command "is type" :name "string" :captures (("codetype" "codetype" . "string")) :meanings ((command . "is type") (fields (name . "codetype")))))
 ("if err" ("if err" :command "phrase" :name "if err" :captures (("phrase" "phrase" . "if err")) :meanings ((command . "phrase") (fields (name . "phrase")))))
 ("import format" ("import format" :command "import" :name "format" :captures (("library" "library" . "format")) :meanings ((command . "import") (fields (name . "library")))))
 ("is type integer" ("is type integer" :command "is type" :name "integer" :captures (("codetype" "codetype" . "integer")) :meanings ((command . "is type") (fields (name . "codetype")))))
 ("borrow mutable" ("borrow mutable" :command "phrase" :name "borrow mutable" :captures (("phrase" "phrase" . "borrow mutable")) :meanings ((command . "phrase") (fields (name . "phrase")))))
 ("turbo fish" ("turbo fish" :command "phrase" :name "turbo fish" :captures (("phrase" "phrase" . "turbo fish")) :meanings ((command . "phrase") (fields (name . "phrase")))))
 ("if let some" ("if let some" :command "phrase" :name "if let some" :captures (("phrase" "phrase" . "if let some")) :meanings ((command . "phrase") (fields (name . "phrase")))))
 ("anno vector" ("anno vector" :command "anno" :name "vector" :captures (("annotation" "annotation" . "vector")) :meanings ((command . "anno") (fields (name . "annotation")))))
 ("import hash map" ("import hash map" :command "import" :name "hash map" :captures (("library" "library" . "hash map")) :meanings ((command . "import") (fields (name . "library")))))
 ("cast to unsigned" ("cast to unsigned" :command "cast to" :name "unsigned" :captures (("codetype" "codetype" . "unsigned")) :meanings ((command . "cast to") (fields (name . "codetype")))))
 ("put else when" ("put else when" :command "put" :name "else when" :captures (("keyword" "keyword" . "else when")) :meanings ((command . "put") (fields (name . "keyword")))))
 ("raise argument error" ("raise argument error" :command "raise" :name "argument error" :captures (("exception" "exception" . "argument error")) :meanings ((command . "raise") (fields (name . "exception")))))
 ("dot to string" ("dot to string" :command "dot" :name "to string" :captures (("codemethod" "codemethod" . "to string")) :meanings ((command . "dot") (fields (name . "codemethod")))))
 ("is not equal" ("is not equal" :command "is" :name "not equal" :captures (("comparison" "comparison" . "not equal")) :meanings ((command . "is") (fields (name . "comparison")))))
 ("import jason" ("import jason" :command "import" :name "jason" :captures (("library" "library" . "jason")) :meanings ((command . "import") (fields (name . "library")))))
 ("funky get user" ("funky get user" :command "funky" :text "get user" :captures (("text" "text" . "get user")) :meanings ((command . "funky") (fields (text . "text")))))
 ("import language query" ("import language query" :command "import" :name "language query" :captures (("library" "library" . "language query")) :meanings ((command . "import") (fields (name . "library")))))
 ("funk calculate" ("funk calculate" :command "funk" :name "calculate" :captures (("codefunction" "codefunction" . "calculate")) :meanings ((command . "funk") (fields (name . "codefunction")))))
 ("put important" ("put important" :command "put" :name "important" :captures (("keyword" "keyword" . "important")) :meanings ((command . "put") (fields (name . "keyword")))))
 ("put h ref" ("put h ref" :command "put" :name "h ref" :captures (("keyword" "keyword" . "h ref")) :meanings ((command . "put") (fields (name . "keyword")))))
 ("heading two" ("heading two" :command "phrase" :name "heading two" :captures (("phrase" "phrase" . "heading two")) :meanings ((command . "phrase") (fields (name . "phrase")))))
 ("math plus" ("math plus" :command "math" :name "plus" :captures (("operator" "operator" . "plus")) :meanings ((command . "math") (fields (name . "operator")))))
 ("funky get user" ("funky get user" :command "funky" :text "get user" :captures (("text" "text" . "get user")) :meanings ((command . "funky") (fields (text . "text")))))
 ("is type integer" ("is type integer" :command "is type" :name "integer" :captures (("codetype" "codetype" . "integer")) :meanings ((command . "is type") (fields (name . "codetype")))))
 ("self dot" ("self dot" :command "phrase" :name "self dot" :captures (("phrase" "phrase" . "self dot")) :meanings ((command . "phrase") (fields (name . "phrase")))))
 ("dot count" ("dot count" :command "dot" :name "count" :captures (("codemethod" "codemethod" . "count")) :meanings ((command . "dot") (fields (name . "codemethod")))))
 ("put lazy val" ("put lazy val" :command "put" :name "lazy val" :captures (("keyword" "keyword" . "lazy val")) :meanings ((command . "put") (fields (name . "keyword")))))
 ("math pipe" ("math pipe" :command "math" :name "pipe" :captures (("operator" "operator" . "pipe")) :meanings ((command . "math") (fields (name . "operator")))))
 ("math equals" ("math equals" :command "math" :name "equals" :captures (("operator" "operator" . "equals")) :meanings ((command . "math") (fields (name . "operator")))))
 ("import tidy verse" ("import tidy verse" :command "import" :name "tidy verse" :captures (("library" "library" . "tidy verse")) :meanings ((command . "import") (fields (name . "library")))))
 ("put select" ("put select" :command "put" :name "select" :captures (("keyword" "keyword" . "select")) :meanings ((command . "put") (fields (name . "keyword")))))
 ("is in" ("is in" :command "is" :name "in" :captures (("comparison" "comparison" . "in")) :meanings ((command . "is") (fields (name . "comparison")))))
 ("funk count" ("funk count" :command "funk" :name "count" :captures (("codefunction" "codefunction" . "count")) :meanings ((command . "funk") (fields (name . "codefunction")))))
 ("cast to integer" ("cast to integer" :command "cast to" :name "integer" :captures (("codetype" "codetype" . "integer")) :meanings ((command . "cast to") (fields (name . "codetype")))))
 ("funk wrap length line" ("funk wrap length line" :action "funk wrap" :name "length" :captures (("funkwrap" "funkwrap" . "funk wrap") ("codefunction" "codefunction" . "length") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("kind" ("scope" . "line")))))))) :meanings ((action . "funk wrap") (fields (name . "codefunction")) (targets "target"))))
 ("anno wrap vector line" ("anno wrap vector line" :action "anno wrap" :name "vector" :captures (("annowrap" "annowrap" . "anno wrap") ("annotation" "annotation" . "vector") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("kind" ("scope" . "line")))))))) :meanings ((action . "anno wrap") (fields (name . "annotation")) (targets "target"))))
 ("anno wrap property line" ("anno wrap property line" :action "anno wrap" :name "property" :captures (("annowrap" "annowrap" . "anno wrap") ("annotation" "annotation" . "property") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("kind" ("scope" . "line")))))))) :meanings ((action . "anno wrap") (fields (name . "annotation")) (targets "target"))))
 ("funk wrap push line"))
(tome-code-languages-and-words-can-be-added
 ("math spaceship" ("math spaceship" :command "math" :name "spaceship" :captures (("operator" "operator" . "spaceship")) :meanings ((command . "math") (fields (name . "operator")))))
 ("is none" ("is none" :command "is" :name "none" :captures (("comparison" "comparison" . "none")) :meanings ((command . "is") (fields (name . "comparison")))))
 ("math spaceship" ("math spaceship" :command "math" :name "spaceship" :captures (("operator" "operator" . "spaceship")) :meanings ((command . "math") (fields (name . "operator")))))
 ("funky to string" ("funky to string" :command "funky" :text "to string" :captures (("text" "text" . "to string")) :meanings ((command . "funky") (fields (text . "text")))))
 ("math plus"))
(tome-code-names-default-to-snake-case-in-mixed-mode
 ("mixed mode" ("mixed mode" :command "mixed mode" :captures nil :meanings ((command . "mixed mode"))))
 ("get user name" ("get user name" :command "prose" :text "get user name" :captures (("text" "text" . "get user name")) :meanings ((command . "prose") (fields (text . "text")))))
 ("funky get user" ("funky get user" :command "funky" :text "get user" :captures (("text" "text" . "get user")) :meanings ((command . "funky") (fields (text . "text"))))))
(tome-code-parts-with-tree-sitter
 ("take class name" ("take class name" :action "take" :captures (("action" "action" . "take") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("kind" ("codescope" . "class name")))))))) :meanings ((action . "take") (targets "target"))))
 ("take funk name" ("take funk name" :action "take" :captures (("action" "action" . "take") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("kind" ("codescope" . "funk name")))))))) :meanings ((action . "take") (targets "target"))))
 ("take params" ("take params" :action "take" :captures (("action" "action" . "take") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("kind" ("codescope" . "params")))))))) :meanings ((action . "take") (targets "target"))))
 ("take every funk name file" ("take every funk name file" :action "take" :captures (("action" "action" . "take") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("every" . "every") ("kind" ("codescope" . "funk name"))) ("mod" ("kind" ("scope" . "file")))))))) :meanings ((action . "take") (targets "target"))))
 ("take invoke" ("take invoke" :action "take" :captures (("action" "action" . "take") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("kind" ("codescope" . "invoke")))))))) :meanings ((action . "take") (targets "target"))))
 ("take invoke grand call" ("take invoke grand call" :action "take" :captures (("action" "action" . "take") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("kind" ("codescope" . "invoke"))) ("mod" ("grand" . "grand") ("kind" ("codescope" . "call")))))))) :meanings ((action . "take") (targets "target"))))
 ("take identifier" ("take identifier" :action "take" :captures (("action" "action" . "take") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("kind" ("codescope" . "identifier")))))))) :meanings ((action . "take") (targets "target"))))
 ("take every identifier grand call" ("take every identifier grand call" :action "take" :captures (("action" "action" . "take") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("every" . "every") ("kind" ("codescope" . "identifier"))) ("mod" ("grand" . "grand") ("kind" ("codescope" . "call")))))))) :meanings ((action . "take") (targets "target")))))
(tome-code-php-mode-is-php-though-it-derives-from-c-mode
 ("self dot" ("self dot" :command "phrase" :name "self dot" :captures (("phrase" "phrase" . "self dot")) :meanings ((command . "phrase") (fields (name . "phrase"))))))
(tome-code-refusals-name-one-word
 ("import jason" ("import jason" :command "import" :name "jason" :captures (("library" "library" . "jason")) :meanings ((command . "import") (fields (name . "library"))))))
(tome-code-scopes-with-tree-sitter
 ("take list" ("take list" :action "take" :captures (("action" "action" . "take") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("kind" ("codescope" . "list")))))))) :meanings ((action . "take") (targets "target"))))
 ("take item" ("take item" :action "take" :captures (("action" "action" . "take") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("kind" ("codescope" . "item")))))))) :meanings ((action . "take") (targets "target"))))
 ("take every item" ("take every item" :action "take" :captures (("action" "action" . "take") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("every" . "every") ("kind" ("codescope" . "item")))))))) :meanings ((action . "take") (targets "target"))))
 ("take value" ("take value" :action "take" :captures (("action" "action" . "take") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("kind" ("codescope" . "value")))))))) :meanings ((action . "take") (targets "target"))))
 ("take name" ("take name" :action "take" :captures (("action" "action" . "take") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("kind" ("codescope" . "name")))))))) :meanings ((action . "take") (targets "target"))))
 ("take class" ("take class" :action "take" :captures (("action" "action" . "take") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("kind" ("codescope" . "class")))))))) :meanings ((action . "take") (targets "target"))))
 ("take condition" ("take condition" :action "take" :captures (("action" "action" . "take") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("kind" ("codescope" . "condition")))))))) :meanings ((action . "take") (targets "target"))))
 ("take lambda" ("take lambda" :action "take" :captures (("action" "action" . "take") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("kind" ("codescope" . "lambda")))))))) :meanings ((action . "take") (targets "target"))))
 ("take map" ("take map" :action "take" :captures (("action" "action" . "take") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("kind" ("codescope" . "map")))))))) :meanings ((action . "take") (targets "target"))))
 ("take key" ("take key" :action "take" :captures (("action" "action" . "take") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("kind" ("codescope" . "key")))))))) :meanings ((action . "take") (targets "target"))))
 ("take string" ("take string" :action "take" :captures (("action" "action" . "take") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("kind" ("scope" . "string")))))))) :meanings ((action . "take") (targets "target"))))
 ("take inside string" ("take inside string" :action "take" :captures (("action" "action" . "take") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("modifier" . "inside")) ("mod" ("kind" ("scope" . "string")))))))) :meanings ((action . "take") (targets "target"))))
 ("take call" ("take call" :action "take" :captures (("action" "action" . "take") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("kind" ("codescope" . "call")))))))) :meanings ((action . "take") (targets "target"))))
 ("take grand call" ("take grand call" :action "take" :captures (("action" "action" . "take") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("grand" . "grand") ("kind" ("codescope" . "call")))))))) :meanings ((action . "take") (targets "target"))))
 ("take first arg grand call" ("take first arg grand call" :action "take" :captures (("action" "action" . "take") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("ordinal" . 1) ("kind" ("codescope" . "arg"))) ("mod" ("grand" . "grand") ("kind" ("codescope" . "call")))))))) :meanings ((action . "take") (targets "target"))))
 ("take comment" ("take comment" :action "take" :captures (("action" "action" . "take") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("kind" ("codescope" . "comment")))))))) :meanings ((action . "take") (targets "target"))))
 ("take name funk" ("take name funk" :action "take" :captures (("action" "action" . "take") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("kind" ("codescope" . "name"))) ("mod" ("kind" ("codescope" . "funk")))))))) :meanings ((action . "take") (targets "target"))))
 ("take next statement" ("take next statement" :action "take" :captures (("action" "action" . "take") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("relative" . "next") ("kind" ("codescope" . "statement")))))))) :meanings ((action . "take") (targets "target")))))
(tome-code-scopes-without-tree-sitter
 ("take call" ("take call" :action "take" :captures (("action" "action" . "take") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("kind" ("codescope" . "call")))))))) :meanings ((action . "take") (targets "target"))))
 ("take string" ("take string" :action "take" :captures (("action" "action" . "take") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("kind" ("scope" . "string")))))))) :meanings ((action . "take") (targets "target"))))
 ("take comment" ("take comment" :action "take" :captures (("action" "action" . "take") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("kind" ("codescope" . "comment")))))))) :meanings ((action . "take") (targets "target")))))
(tome-code-snippets-of-the-snippet-functions-come-first
 ("snip if" ("snip if" :action "snip" :snippet "if" :captures (("snip" "snip" . "snip") ("snippet" "snippet" . "if")) :meanings ((action . "snip") (fields (snippet . "snippet"))))))
(tome-collapse-hides-the-lines-after-the-first-until-unfold
 ("collapse air past gust" ("collapse air past gust" :action "collapse" :captures (("action" "action" . "collapse") ("target" "target" ("span" ("primitive" ("hat" ("hatletter" . "air"))) ("connective" ("range" . "past")) ("primitive" ("hat" ("hatletter" . "gust")))))) :meanings ((action . "collapse") (targets "target"))))
 ("unfold air" ("unfold air" :action "unfold" :captures (("action" "action" . "unfold") ("target" "target" ("span" ("primitive" ("hat" ("hatletter" . "air")))))) :meanings ((action . "unfold") (targets "target")))))
(tome-commands-for-a-mode-are-heard-only-while-it-is-on
 ("shout here")
 ("shout here" ("shout here" :command "shout here" :captures (("customcommand" "customcommand" . "shout here")) :meanings ((command . "shout here"))))
 ("shout here"))
(tome-comment-fails-without-comment-syntax
 ("comment air" ("comment air" :action "comment" :captures (("action" "action" . "comment") ("target" "target" ("span" ("primitive" ("hat" ("hatletter" . "air")))))) :meanings ((action . "comment") (targets "target")))))
(tome-comment-toggles-line-comments
 ("comment air" ("comment air" :action "comment" :captures (("action" "action" . "comment") ("target" "target" ("span" ("primitive" ("hat" ("hatletter" . "air")))))) :meanings ((action . "comment") (targets "target"))))
 ("comment air" ("comment air" :action "comment" :captures (("action" "action" . "comment") ("target" "target" ("span" ("primitive" ("hat" ("hatletter" . "air")))))) :meanings ((action . "comment") (targets "target")))))
(tome-content-and-empty-filter-lines
 ("take content every line file" ("take content every line file" :action "take" :captures (("action" "action" . "take") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("modifier" . "content")) ("mod" ("every" . "every") ("kind" ("scope" . "line"))) ("mod" ("kind" ("scope" . "file")))))))) :meanings ((action . "take") (targets "target"))))
 ("chuck empty every line file" ("chuck empty every line file" :action "chuck" :captures (("action" "action" . "chuck") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("modifier" . "empty")) ("mod" ("every" . "every") ("kind" ("scope" . "line"))) ("mod" ("kind" ("scope" . "file")))))))) :meanings ((action . "chuck") (targets "target")))))
(tome-copy-and-paste-go-through-the-kill-ring
 ("copy air" ("copy air" :action "copy" :captures (("action" "action" . "copy") ("target" "target" ("span" ("primitive" ("hat" ("hatletter" . "air")))))) :meanings ((action . "copy") (targets "target"))))
 ("paste to blue bomb" ("paste to blue bomb" :action "paste" :position "to" :captures (("paste" "paste" . "paste") ("position" "position" . "to") ("target" "target" ("span" ("primitive" ("color" . "blue") ("hat" ("hatletter" . "bomb")))))) :meanings ((action . "paste") (fields (position . "position")) (targets "target")))))
(tome-counted-scopes
 ("take two lines" ("take two lines" :action "take" :captures (("action" "action" . "take") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("small" . 2) ("pkind" ("plural" . "lines")))))))) :meanings ((action . "take") (targets "target"))))
 ("take three lines backward" ("take three lines backward" :action "take" :captures (("action" "action" . "take") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("small" . 3) ("pkind" ("plural" . "lines")) ("direction" . "backward"))))))) :meanings ((action . "take") (targets "target"))))
 ("take every two lines" ("take every two lines" :action "take" :captures (("action" "action" . "take") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("every" . "every") ("small" . 2) ("pkind" ("plural" . "lines")))))))) :meanings ((action . "take") (targets "target"))))
 ("take next two lines" ("take next two lines" :action "take" :captures (("action" "action" . "take") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("relative" . "next") ("small" . 2) ("pkind" ("plural" . "lines")))))))) :meanings ((action . "take") (targets "target"))))
 ("take previous two lines" ("take previous two lines" :action "take" :captures (("action" "action" . "take") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("relative" . "previous") ("small" . 2) ("pkind" ("plural" . "lines")))))))) :meanings ((action . "take") (targets "target"))))
 ("take token backward" ("take token backward" :action "take" :captures (("action" "action" . "take") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("kind" ("scope" . "token")) ("direction" . "backward"))))))) :meanings ((action . "take") (targets "target"))))
 ("take four lines backward" ("take four lines backward" :action "take" :captures (("action" "action" . "take") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("small" . 4) ("pkind" ("plural" . "lines")) ("direction" . "backward"))))))) :meanings ((action . "take") (targets "target"))))
 ("take first two tokens" ("take first two tokens" :action "take" :captures (("action" "action" . "take") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("ordinal" . 1) ("small" . 2) ("pkind" ("plural" . "tokens")))))))) :meanings ((action . "take") (targets "target"))))
 ("take last three tokens" ("take last three tokens" :action "take" :captures (("action" "action" . "take") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("last" . "last") ("small" . 3) ("pkind" ("plural" . "tokens")))))))) :meanings ((action . "take") (targets "target"))))
 ("take second two tokens" ("take second two tokens" :action "take" :captures (("action" "action" . "take") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("ordinal" . 2) ("small" . 2) ("pkind" ("plural" . "tokens")))))))) :meanings ((action . "take") (targets "target"))))
 ("take seventh token" ("take seventh token" :action "take" :captures (("action" "action" . "take") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("ordinal" . 7) ("kind" ("scope" . "token")))))))) :meanings ((action . "take") (targets "target"))))
 ("take every last two tokens" ("take every last two tokens" :action "take" :captures (("action" "action" . "take") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("every" . "every") ("last" . "last") ("small" . 2) ("pkind" ("plural" . "tokens")))))))) :meanings ((action . "take") (targets "target")))))
(tome-crown-center-and-bottom-scroll-the-target
 ("crown air" ("crown air" :action "crown" :captures (("action" "action" . "crown") ("target" "target" ("span" ("primitive" ("hat" ("hatletter" . "air")))))) :meanings ((action . "crown") (targets "target"))))
 ("bottom air" ("bottom air" :action "bottom" :captures (("action" "action" . "bottom") ("target" "target" ("span" ("primitive" ("hat" ("hatletter" . "air")))))) :meanings ((action . "bottom") (targets "target"))))
 ("center air" ("center air" :action "center" :captures (("action" "action" . "center") ("target" "target" ("span" ("primitive" ("hat" ("hatletter" . "air")))))) :meanings ((action . "center") (targets "target")))))
(tome-cursors-cannot-span-buffers
 ("take air and blue bomb" ("take air and blue bomb" :action "take" :captures (("action" "action" . "take") ("target" "target" ("span" ("primitive" ("hat" ("hatletter" . "air")))) ("span" ("primitive" ("color" . "blue") ("hat" ("hatletter" . "bomb")))))) :meanings ((action . "take") (targets "target"))))
 ("chuck air and blue bomb" ("chuck air and blue bomb" :action "chuck" :captures (("action" "action" . "chuck") ("target" "target" ("span" ("primitive" ("hat" ("hatletter" . "air")))) ("span" ("primitive" ("color" . "blue") ("hat" ("hatletter" . "bomb")))))) :meanings ((action . "chuck") (targets "target")))))
(tome-custom-action-calls-a-command-at-the-target
 ("shout blue bomb" ("shout blue bomb" :action "shout" :captures (("customaction" "customaction" . "shout") ("target" "target" ("span" ("primitive" ("color" . "blue") ("hat" ("hatletter" . "bomb")))))) :meanings ((action . "shout") (targets "target"))))
 ("visit blue bomb" ("visit blue bomb" :action "visit" :captures (("customaction" "customaction" . "visit") ("target" "target" ("span" ("primitive" ("color" . "blue") ("hat" ("hatletter" . "bomb")))))) :meanings ((action . "visit") (targets "target")))))
(tome-custom-command-calls-a-command-or-its-remapping
 ("shout here" ("shout here" :command "shout here" :captures (("customcommand" "customcommand" . "shout here")) :meanings ((command . "shout here"))))
 ("shout here" ("shout here" :command "shout here" :captures (("customcommand" "customcommand" . "shout here")) :meanings ((command . "shout here")))))
(tome-custom-scopes-are-regexp-matches-with-their-own-words
 ("take member blue bomb" ("take member blue bomb" :action "take" :captures (("action" "action" . "take") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("kind" ("customscope" . "member")))) ("color" . "blue") ("hat" ("hatletter" . "bomb")))))) :meanings ((action . "take") (targets "target"))))
 ("chuck two members" ("chuck two members" :action "chuck" :captures (("action" "action" . "chuck") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("small" . 2) ("pkind" ("customplural" . "members")))))))) :meanings ((action . "chuck") (targets "target"))))
 ("scratch that" ("scratch that" :command "scratch that" :captures nil :meanings ((command . "scratch that"))))
 ("take every member" ("take every member" :action "take" :captures (("action" "action" . "take") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("every" . "every") ("kind" ("customscope" . "member")))))))) :meanings ((action . "take") (targets "target"))))
 ("help scopes" ("help scopes" :command "help scopes" :captures (("rowcommand" "rowcommand" . "help scopes")) :meanings ((command . "help scopes")))))
(tome-custom-scopes-keep-the-words-that-mean-something
 ("take line" ("take line" :action "take" :captures (("action" "action" . "take") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("kind" ("scope" . "line")))))))) :meanings ((action . "take") (targets "target")))))
(tome-custom-scopes-match-within-lines-and-skip-empty-matches
 ("take every field" ("take every field" :action "take" :captures (("action" "action" . "take") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("every" . "every") ("kind" ("customscope" . "field")))))))) :meanings ((action . "take") (targets "target"))))
 ("take every num" ("take every num" :action "take" :captures (("action" "action" . "take") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("every" . "every") ("kind" ("customscope" . "num")))))))) :meanings ((action . "take") (targets "target")))))
(tome-date-and-timestamp-insert
 ("date insert" ("date insert" :command "date insert" :captures nil :meanings ((command . "date insert"))))
 ("scratch that" ("scratch that" :command "scratch that" :captures nil :meanings ((command . "scratch that"))))
 ("timestamp insert" ("timestamp insert" :command "timestamp insert" :captures nil :meanings ((command . "timestamp insert")))))
(tome-debugger-commands-reach-pdb-and-gdb
 ("back trace" ("back trace" :command "back trace" :captures (("customcommand" "customcommand" . "back trace")) :meanings ((command . "back trace"))))
 ("debug restart" ("debug restart" :command "debug restart" :captures (("customcommand" "customcommand" . "debug restart")) :meanings ((command . "debug restart"))))
 ("list break points" ("list break points" :command "list break points" :captures (("customcommand" "customcommand" . "list break points")) :meanings ((command . "list break points"))))
 ("back trace" ("back trace" :command "back trace" :captures (("customcommand" "customcommand" . "back trace")) :meanings ((command . "back trace"))))
 ("debug restart" ("debug restart" :command "debug restart" :captures (("customcommand" "customcommand" . "debug restart")) :meanings ((command . "debug restart")))))
(tome-debugger-commands-refuse-other-debuggers
 ("back trace" ("back trace" :command "back trace" :captures (("customcommand" "customcommand" . "back trace")) :meanings ((command . "back trace")))))
(tome-debugger-sets-and-clears-break-points
 ("break point row two" ("break point row two" :action "break point" :captures (("action" "action" . "break point") ("target" "target" ("span" ("primitive" ("line" ("row" . "row") ("small" . 2)))))) :meanings ((action . "break point") (targets "target"))))
 ("clear break point row two" ("clear break point row two" :action "clear break point" :captures (("action" "action" . "clear break point") ("target" "target" ("span" ("primitive" ("line" ("row" . "row") ("small" . 2)))))) :meanings ((action . "clear break point") (targets "target")))))
(tome-debugger-words-are-heard-only-while-debugging
 ("step over two")
 ("step over two" ("step over two" :command "step over" :count 2 :captures (("customcount" "customcount" . "step over") ("small" "small" . 2)) :meanings ((command . "step over") (fields (count . "small")))))
 ("step over" ("step over" :command "step over" :captures (("customcount" "customcount" . "step over")) :meanings ((command . "step over")))))
(tome-define-goes-to-the-definition-at-the-target
 ("define blue bomb" ("define blue bomb" :action "define" :captures (("action" "action" . "define") ("target" "target" ("span" ("primitive" ("color" . "blue") ("hat" ("hatletter" . "bomb")))))) :meanings ((action . "define") (targets "target")))))
(tome-describe-function-shows-an-exact-name-at-once
 ("describe function save buffer" ("describe function save buffer" :command "describe function" :text "save buffer" :captures (("lookup" "lookup" . "describe function") ("text" "text" . "save buffer")) :meanings ((command . "describe function") (fields (text . "text"))))))
(tome-describe-symbol-and-customize-face-take-the-name
 ("describe symbol fill column" ("describe symbol fill column" :command "describe symbol" :text "fill column" :captures (("lookup" "lookup" . "describe symbol") ("text" "text" . "fill column")) :meanings ((command . "describe symbol") (fields (text . "text")))))
 ("customize face bold" ("customize face bold" :command "customize face" :text "bold" :captures (("lookup" "lookup" . "customize face") ("text" "text" . "bold")) :meanings ((command . "customize face") (fields (text . "text"))))))
(tome-dictate-fills-as-typing-does
 ("say one two three four five six seven eight" ("say one two three four five six seven eight" :command "dictate" :formatter "say" :text "one two three four five six seven eight" :captures (("formatter" "formatter" . "say") ("text" "text" . "one two three four five six seven eight")) :meanings ((command . "dictate") (fields (formatter . "formatter") (text . "text")))))
 ("snake nine ten eleven twelve" ("snake nine ten eleven twelve" :command "dictate" :formatter "snake" :text "nine ten eleven twelve" :captures (("formatter" "formatter" . "snake") ("text" "text" . "nine ten eleven twelve")) :meanings ((command . "dictate") (fields (formatter . "formatter") (text . "text")))))
 ("dictation mode" ("dictation mode" :command "dictation mode" :captures nil :meanings ((command . "dictation mode"))))
 ("one two three four five six" ("one two three four five six" :command "prose" :text "one two three four five six" :captures (("text" "text" . "one two three four five six")) :meanings ((command . "prose") (fields (text . "text"))))))
(tome-dictate-formatters
 ("say hello world" ("say hello world" :command "dictate" :formatter "say" :text "hello world" :captures (("formatter" "formatter" . "say") ("text" "text" . "hello world")) :meanings ((command . "dictate") (fields (formatter . "formatter") (text . "text")))))
 ("sentence hello world" ("sentence hello world" :command "dictate" :formatter "sentence" :text "hello world" :captures (("formatter" "formatter" . "sentence") ("text" "text" . "hello world")) :meanings ((command . "dictate") (fields (formatter . "formatter") (text . "text")))))
 ("title the old man" ("title the old man" :command "dictate" :formatter "title" :text "the old man" :captures (("formatter" "formatter" . "title") ("text" "text" . "the old man")) :meanings ((command . "dictate") (fields (formatter . "formatter") (text . "text")))))
 ("snake get user name" ("snake get user name" :command "dictate" :formatter "snake" :text "get user name" :captures (("formatter" "formatter" . "snake") ("text" "text" . "get user name")) :meanings ((command . "dictate") (fields (formatter . "formatter") (text . "text")))))
 ("dash get user name" ("dash get user name" :command "dictate" :formatter "dash" :text "get user name" :captures (("formatter" "formatter" . "dash") ("text" "text" . "get user name")) :meanings ((command . "dictate") (fields (formatter . "formatter") (text . "text")))))
 ("camel get user name" ("camel get user name" :command "dictate" :formatter "camel" :text "get user name" :captures (("formatter" "formatter" . "camel") ("text" "text" . "get user name")) :meanings ((command . "dictate") (fields (formatter . "formatter") (text . "text")))))
 ("pascal get user name" ("pascal get user name" :command "dictate" :formatter "pascal" :text "get user name" :captures (("formatter" "formatter" . "pascal") ("text" "text" . "get user name")) :meanings ((command . "dictate") (fields (formatter . "formatter") (text . "text")))))
 ("constant max size" ("constant max size" :command "dictate" :formatter "constant" :text "max size" :captures (("formatter" "formatter" . "constant") ("text" "text" . "max size")) :meanings ((command . "dictate") (fields (formatter . "formatter") (text . "text"))))))
(tome-dictate-is-one-voice-undo-step
 ("say one two three" ("say one two three" :command "dictate" :formatter "say" :text "one two three" :captures (("formatter" "formatter" . "say") ("text" "text" . "one two three")) :meanings ((command . "dictate") (fields (formatter . "formatter") (text . "text")))))
 ("scratch that" ("scratch that" :command "scratch that" :captures nil :meanings ((command . "scratch that")))))
(tome-dictate-replaces-the-selection
 ("say delta" ("say delta" :command "dictate" :formatter "say" :text "delta" :captures (("formatter" "formatter" . "say") ("text" "text" . "delta")) :meanings ((command . "dictate") (fields (formatter . "formatter") (text . "text"))))))
(tome-dictate-spaces-from-neighboring-words
 ("say beta" ("say beta" :command "dictate" :formatter "say" :text "beta" :captures (("formatter" "formatter" . "say") ("text" "text" . "beta")) :meanings ((command . "dictate") (fields (formatter . "formatter") (text . "text")))))
 ("say beta" ("say beta" :command "dictate" :formatter "say" :text "beta" :captures (("formatter" "formatter" . "say") ("text" "text" . "beta")) :meanings ((command . "dictate") (fields (formatter . "formatter") (text . "text")))))
 ("sentence next one" ("sentence next one" :command "dictate" :formatter "sentence" :text "next one" :captures (("formatter" "formatter" . "sentence") ("text" "text" . "next one")) :meanings ((command . "dictate") (fields (formatter . "formatter") (text . "text")))))
 ("snake a b" ("snake a b" :command "dictate" :formatter "snake" :text "a b" :captures (("formatter" "formatter" . "snake") ("text" "text" . "a b")) :meanings ((command . "dictate") (fields (formatter . "formatter") (text . "text")))))
 ("snake a b" ("snake a b" :command "dictate" :formatter "snake" :text "a b" :captures (("formatter" "formatter" . "snake") ("text" "text" . "a b")) :meanings ((command . "dictate") (fields (formatter . "formatter") (text . "text")))))
 ("say beta" ("say beta" :command "dictate" :formatter "say" :text "beta" :captures (("formatter" "formatter" . "say") ("text" "text" . "beta")) :meanings ((command . "dictate") (fields (formatter . "formatter") (text . "text"))))))
(tome-dictate-that-is-the-inserted-text
 ("snake new name" ("snake new name" :command "dictate" :formatter "snake" :text "new name" :captures (("formatter" "formatter" . "snake") ("text" "text" . "new name")) :meanings ((command . "dictate") (fields (formatter . "formatter") (text . "text")))))
 ("take that" ("take that" :action "take" :captures (("action" "action" . "take") ("target" "target" ("span" ("primitive" ("mark" . "that"))))) :meanings ((action . "take") (targets "target")))))
(tome-dictation-cap-and-space-for-the-next-word
 ("dictation mode" ("dictation mode" :command "dictation mode" :captures nil :meanings ((command . "dictation mode"))))
 ("no space" ("no space" :command "no space" :captures nil :meanings ((command . "no space"))))
 ("berry" ("berry" :command "prose" :text "berry" :captures (("text" "text" . "berry")) :meanings ((command . "prose") (fields (text . "text")))))
 ("dictation mode" ("dictation mode" :command "dictation mode" :captures nil :meanings ((command . "dictation mode"))))
 ("capital" ("capital" :command "capital" :captures nil :meanings ((command . "capital"))))
 ("hello" ("hello" :command "prose" :text "hello" :captures (("text" "text" . "hello")) :meanings ((command . "prose") (fields (text . "text")))))
 ("dictation mode" ("dictation mode" :command "dictation mode" :captures nil :meanings ((command . "dictation mode"))))
 ("no cap" ("no cap" :command "no cap" :captures nil :meanings ((command . "no cap"))))
 ("hello" ("hello" :command "prose" :text "hello" :captures (("text" "text" . "hello")) :meanings ((command . "prose") (fields (text . "text")))))
 ("dictation mode" ("dictation mode" :command "dictation mode" :captures nil :meanings ((command . "dictation mode"))))
 ("hello capital world no space wide" ("hello capital world no space wide" :command "prose" :text "hello capital world no space wide" :captures (("text" "text" . "hello capital world no space wide")) :meanings ((command . "prose") (fields (text . "text"))))))
(tome-dictation-formats-and-spells
 ("dictation mode" ("dictation mode" :command "dictation mode" :captures nil :meanings ((command . "dictation mode"))))
 ("select left one word" ("select left one word" :command "select" :count 1 :name "left" :unit "word" :captures (("horizontal" "horizontal" . "left") ("small" "small" . 1) ("textunit" "textunit" . "word")) :meanings ((command . "select") (fields (count . "small") (name . "horizontal") (unit . "textunit")))))
 ("format selection snake" ("format selection snake" :command "format selection" :formatter "snake" :captures (("formatter" "formatter" . "snake")) :meanings ((command . "format selection") (fields (formatter . "formatter")))))
 ("dictation mode" ("dictation mode" :command "dictation mode" :captures nil :meanings ((command . "dictation mode"))))
 ("spell that air bomb" ("spell that air bomb" :command "spell that" :text (("letter" . "a") ("letter" . "b")) :captures (("letters" "letters" ("letter" . "a") ("letter" . "b"))) :meanings ((command . "spell that") (fields (text . "letters")))))
 ("dictation mode" ("dictation mode" :command "dictation mode" :captures nil :meanings ((command . "dictation mode"))))
 ("spell that all cap air bomb" ("spell that all cap air bomb" :command "spell that" :formatter "all cap" :text (("letter" . "a") ("letter" . "b")) :captures (("formatter" "formatter" . "all cap") ("letters" "letters" ("letter" . "a") ("letter" . "b"))) :meanings ((command . "spell that") (fields (formatter . "formatter") (text . "letters")))))
 ("dictation mode" ("dictation mode" :command "dictation mode" :captures nil :meanings ((command . "dictation mode"))))
 ("formatted snake max size" ("formatted snake max size" :command "dictate" :formatter "snake" :text "max size" :captures (("formatter" "formatter" . "snake") ("text" "text" . "max size")) :meanings ((command . "dictate") (fields (formatter . "formatter") (text . "text"))))))
(tome-dictation-learns-replacements
 ("dictation mode" ("dictation mode" :command "dictation mode" :captures nil :meanings ((command . "dictation mode"))))
 ("go left two words" ("go left two words" :command "go" :count 2 :name "left" :unit "words" :captures (("horizontal" "horizontal" . "left") ("small" "small" . 2) ("textunit" "textunit" . "words")) :meanings ((command . "go") (fields (count . "small") (name . "horizontal") (unit . "textunit")))))
 ("select right one word" ("select right one word" :command "select" :count 1 :name "right" :unit "word" :captures (("horizontal" "horizontal" . "right") ("small" "small" . 1) ("textunit" "textunit" . "word")) :meanings ((command . "select") (fields (count . "small") (name . "horizontal") (unit . "textunit")))))
 ("copy to vocabulary" ("copy to vocabulary" :command "copy to vocabulary" :captures nil :meanings ((command . "copy to vocabulary"))))
 ("copy to replacements as cooper netties" ("copy to replacements as cooper netties" :command "copy to replacements" :text "cooper netties" :captures (("text" "text" . "cooper netties")) :meanings ((command . "copy to replacements") (fields (text . "text")))))
 ("go line end" ("go line end" :command "go line end" :captures nil :meanings ((command . "go line end"))))
 ("kubernetes or cooper netties" ("kubernetes or cooper netties" :command "prose" :text "kubernetes or cooper netties" :captures (("text" "text" . "kubernetes or cooper netties")) :meanings ((command . "prose") (fields (text . "text"))))))
(tome-dictation-moves-before-the-last-phrase
 ("dictation mode" ("dictation mode" :command "dictation mode" :captures nil :meanings ((command . "dictation mode"))))
 ("hello there" ("hello there" :command "prose" :text "hello there" :captures (("text" "text" . "hello there")) :meanings ((command . "prose") (fields (text . "text")))))
 ("before that" ("before that" :command "before that" :captures nil :meanings ((command . "before that")))))
(tome-dictation-moves-selects-and-clears
 ("dictation mode" ("dictation mode" :command "dictation mode" :captures nil :meanings ((command . "dictation mode"))))
 ("go left two words" ("go left two words" :command "go" :count 2 :name "left" :unit "words" :captures (("horizontal" "horizontal" . "left") ("small" "small" . 2) ("textunit" "textunit" . "words")) :meanings ((command . "go") (fields (count . "small") (name . "horizontal") (unit . "textunit")))))
 ("go up one line" ("go up one line" :command "go" :count 1 :name "up" :unit "line" :captures (("vertical" "vertical" . "up") ("small" "small" . 1) ("lineunit" "lineunit" . "line")) :meanings ((command . "go") (fields (count . "small") (name . "vertical") (unit . "lineunit")))))
 ("go line end" ("go line end" :command "go line end" :captures nil :meanings ((command . "go line end"))))
 ("select left one word" ("select left one word" :command "select" :count 1 :name "left" :unit "word" :captures (("horizontal" "horizontal" . "left") ("small" "small" . 1) ("textunit" "textunit" . "word")) :meanings ((command . "select") (fields (count . "small") (name . "horizontal") (unit . "textunit")))))
 ("clear left four characters" ("clear left four characters" :command "clear" :count 4 :name "left" :unit "characters" :captures (("horizontal" "horizontal" . "left") ("small" "small" . 4) ("textunit" "textunit" . "characters")) :meanings ((command . "clear") (fields (count . "small") (name . "horizontal") (unit . "textunit")))))
 ("go line start" ("go line start" :command "go line start" :captures nil :meanings ((command . "go line start"))))
 ("go right two characters" ("go right two characters" :command "go" :count 2 :name "right" :unit "characters" :captures (("horizontal" "horizontal" . "right") ("small" "small" . 2) ("textunit" "textunit" . "characters")) :meanings ((command . "go") (fields (count . "small") (name . "horizontal") (unit . "textunit")))))
 ("go down one line" ("go down one line" :command "go" :count 1 :name "down" :unit "line" :captures (("vertical" "vertical" . "down") ("small" "small" . 1) ("lineunit" "lineunit" . "line")) :meanings ((command . "go") (fields (count . "small") (name . "vertical") (unit . "lineunit")))))
 ("select right two characters" ("select right two characters" :command "select" :count 2 :name "right" :unit "characters" :captures (("horizontal" "horizontal" . "right") ("small" "small" . 2) ("textunit" "textunit" . "characters")) :meanings ((command . "select") (fields (count . "small") (name . "horizontal") (unit . "textunit")))))
 ("scratch selection" ("scratch selection" :command "scratch selection" :captures nil :meanings ((command . "scratch selection")))))
(tome-dictation-needs-the-model
 ("dictation mode" ("dictation mode" :command "dictation mode" :captures nil :meanings ((command . "dictation mode"))))
 ("hello"))
(tome-dictation-recent-phrases
 ("dictation mode" ("dictation mode" :command "dictation mode" :captures nil :meanings ((command . "dictation mode"))))
 ("first one period" ("first one period" :command "prose" :text "first one period" :captures (("text" "text" . "first one period")) :meanings ((command . "prose") (fields (text . "text")))))
 ("second one period" ("second one period" :command "prose" :text "second one period" :captures (("text" "text" . "second one period")) :meanings ((command . "prose") (fields (text . "text")))))
 ("recent repeat two" ("recent repeat two" :command "recent repeat" :count 2 :captures (("small" "small" . 2)) :meanings ((command . "recent repeat") (fields (count . "small")))))
 ("recent copy one" ("recent copy one" :command "recent copy" :count 1 :captures (("small" "small" . 1)) :meanings ((command . "recent copy") (fields (count . "small"))))))
(tome-dictation-reformats-the-last-phrase
 ("dictation mode" ("dictation mode" :command "dictation mode" :captures nil :meanings ((command . "dictation mode"))))
 ("hello there" ("hello there" :command "prose" :text "hello there" :captures (("text" "text" . "hello there")) :meanings ((command . "prose") (fields (text . "text")))))
 ("capital that" ("capital that" :command "capital that" :captures nil :meanings ((command . "capital that"))))
 ("dictation mode" ("dictation mode" :command "dictation mode" :captures nil :meanings ((command . "dictation mode"))))
 ("hello there" ("hello there" :command "prose" :text "hello there" :captures (("text" "text" . "hello there")) :meanings ((command . "prose") (fields (text . "text")))))
 ("no cap that" ("no cap that" :command "no cap that" :captures nil :meanings ((command . "no cap that"))))
 ("dictation mode" ("dictation mode" :command "dictation mode" :captures nil :meanings ((command . "dictation mode"))))
 ("berry" ("berry" :command "prose" :text "berry" :captures (("text" "text" . "berry")) :meanings ((command . "prose") (fields (text . "text")))))
 ("no space that" ("no space that" :command "no space that" :captures nil :meanings ((command . "no space that")))))
(tome-dictation-scratch-that-removes-the-last-phrase
 ("dictation mode" ("dictation mode" :command "dictation mode" :captures nil :meanings ((command . "dictation mode"))))
 ("one two" ("one two" :command "prose" :text "one two" :captures (("text" "text" . "one two")) :meanings ((command . "prose") (fields (text . "text")))))
 ("three four" ("three four" :command "prose" :text "three four" :captures (("text" "text" . "three four")) :meanings ((command . "prose") (fields (text . "text")))))
 ("scratch that" ("scratch that" :command "scratch that" :captures nil :meanings ((command . "scratch that")))))
(tome-dictation-survives-sleep
 ("dictation mode" ("dictation mode" :command "dictation mode" :captures nil :meanings ((command . "dictation mode"))))
 ("sleep now" ("sleep now" :command "sleep now" :captures nil :meanings ((command . "sleep now"))))
 ("hello")
 ("wake up" ("wake up" :command "wake" :captures nil :meanings ((command . "wake"))))
 ("hello" ("hello" :command "prose" :text "hello" :captures (("text" "text" . "hello")) :meanings ((command . "prose") (fields (text . "text"))))))
(tome-dictation-takes-commands-only-alone
 ("dictation mode" ("dictation mode" :command "dictation mode" :captures nil :meanings ((command . "dictation mode"))))
 ("chuck air" ("chuck air" :command "prose" :text "chuck air" :captures (("text" "text" . "chuck air")) :meanings ((command . "prose") (fields (text . "text")))))
 ("say hello" ("say hello" :command "prose" :text "say hello" :captures (("text" "text" . "say hello")) :meanings ((command . "prose") (fields (text . "text")))))
 ("dictation mode" ("dictation mode" :command "dictation mode" :captures nil :meanings ((command . "dictation mode"))))
 ("escape command mode" ("escape command mode" :command "prose" :text "command mode" :captures (("text" "text" . "command mode")) :meanings ((command . "prose") (fields (text . "text")))))
 ("dictation mode" ("dictation mode" :command "dictation mode" :captures nil :meanings ((command . "dictation mode"))))
 ("first" ("first" :command "prose" :text "first" :captures (("text" "text" . "first")) :meanings ((command . "prose") (fields (text . "text")))))
 ("command mode" ("command mode" :command "command mode" :captures nil :meanings ((command . "command mode"))))
 ("second"))
(tome-dictation-types-prose-like-talon
 ("dictation mode" ("dictation mode" :command "dictation mode" :captures nil :meanings ((command . "dictation mode"))))
 ("the meeting moved comma i think period" ("the meeting moved comma i think period" :command "prose" :text "the meeting moved comma i think period" :captures (("text" "text" . "the meeting moved comma i think period")) :meanings ((command . "prose") (fields (text . "text")))))
 ("see you then" ("see you then" :command "prose" :text "see you then" :captures (("text" "text" . "see you then")) :meanings ((command . "prose") (fields (text . "text")))))
 ("dictation mode" ("dictation mode" :command "dictation mode" :captures nil :meanings ((command . "dictation mode"))))
 ("and more question mark" ("and more question mark" :command "prose" :text "and more question mark" :captures (("text" "text" . "and more question mark")) :meanings ((command . "prose") (fields (text . "text")))))
 ("dictation mode" ("dictation mode" :command "dictation mode" :captures nil :meanings ((command . "dictation mode"))))
 ("aside" ("aside" :command "prose" :text "aside" :captures (("text" "text" . "aside")) :meanings ((command . "prose") (fields (text . "text")))))
 ("dictation mode" ("dictation mode" :command "dictation mode" :captures nil :meanings ((command . "dictation mode"))))
 ("new paragraph two" ("new paragraph two" :command "prose" :text "new paragraph two" :captures (("text" "text" . "new paragraph two")) :meanings ((command . "prose") (fields (text . "text"))))))
(tome-drag-moves-a-range-of-lines
 ("drag down air past blue bomb" ("drag down air past blue bomb" :action "drag down" :captures (("drag" "drag" . "drag down") ("target" "target" ("span" ("primitive" ("hat" ("hatletter" . "air"))) ("connective" ("range" . "past")) ("primitive" ("color" . "blue") ("hat" ("hatletter" . "bomb")))))) :meanings ((action . "drag down") (targets "target")))))
(tome-drag-moves-lines-with-point
 ("drag down air" ("drag down air" :action "drag down" :captures (("drag" "drag" . "drag down") ("target" "target" ("span" ("primitive" ("hat" ("hatletter" . "air")))))) :meanings ((action . "drag down") (targets "target"))))
 ("drag up" ("drag up" :action "drag up" :captures (("drag" "drag" . "drag up")) :meanings ((action . "drag up")))))
(tome-drag-up-on-the-first-line-fails
 ("drag up" ("drag up" :action "drag up" :captures (("drag" "drag" . "drag up")) :meanings ((action . "drag up")))))
(tome-drink-and-pour-open-a-line
 ("drink gust" ("drink gust" :action "drink" :captures (("action" "action" . "drink") ("target" "target" ("span" ("primitive" ("hat" ("hatletter" . "gust")))))) :meanings ((action . "drink") (targets "target"))))
 ("pour air" ("pour air" :action "pour" :captures (("action" "action" . "pour") ("target" "target" ("span" ("primitive" ("hat" ("hatletter" . "air")))))) :meanings ((action . "pour") (targets "target")))))
(tome-drop-float-and-puff-add-blank-lines
 ("float air" ("float air" :action "float" :captures (("action" "action" . "float") ("target" "target" ("span" ("primitive" ("hat" ("hatletter" . "air")))))) :meanings ((action . "float") (targets "target"))))
 ("drop air" ("drop air" :action "drop" :captures (("action" "action" . "drop") ("target" "target" ("span" ("primitive" ("hat" ("hatletter" . "air")))))) :meanings ((action . "drop") (targets "target"))))
 ("puff blue bomb" ("puff blue bomb" :action "puff" :captures (("action" "action" . "puff") ("target" "target" ("span" ("primitive" ("color" . "blue") ("hat" ("hatletter" . "bomb")))))) :meanings ((action . "puff") (targets "target")))))
(tome-edits-a-target-in-another-window-in-place
 ("chuck blue bomb" ("chuck blue bomb" :action "chuck" :captures (("action" "action" . "chuck") ("target" "target" ("span" ("primitive" ("color" . "blue") ("hat" ("hatletter" . "bomb")))))) :meanings ((action . "chuck") (targets "target")))))
(tome-elements-and-tags
 ("take element" ("take element" :action "take" :captures (("action" "action" . "take") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("kind" ("scope" . "element")))))))) :meanings ((action . "take") (targets "target"))))
 ("take start tag" ("take start tag" :action "take" :captures (("action" "action" . "take") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("kind" ("scope" . "start tag")))))))) :meanings ((action . "take") (targets "target"))))
 ("take end tag" ("take end tag" :action "take" :captures (("action" "action" . "take") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("kind" ("scope" . "end tag")))))))) :meanings ((action . "take") (targets "target"))))
 ("take every element" ("take every element" :action "take" :captures (("action" "action" . "take") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("every" . "every") ("kind" ("scope" . "element")))))))) :meanings ((action . "take") (targets "target"))))
 ("take grand element" ("take grand element" :action "take" :captures (("action" "action" . "take") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("grand" . "grand") ("kind" ("scope" . "element")))))))) :meanings ((action . "take") (targets "target"))))
 ("chuck tags" ("chuck tags" :action "chuck" :captures (("action" "action" . "chuck") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("kind" ("scope" . "tags")))))))) :meanings ((action . "chuck") (targets "target")))))
(tome-escaped-delimiters
 ("take escaped round" ("take escaped round" :action "take" :captures (("action" "action" . "take") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("kind" ("scope" . "escaped round")))))))) :meanings ((action . "take") (targets "target"))))
 ("take grand escaped round" ("take grand escaped round" :action "take" :captures (("action" "action" . "take") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("grand" . "grand") ("kind" ("scope" . "escaped round")))))))) :meanings ((action . "take") (targets "target"))))
 ("take every escaped round" ("take every escaped round" :action "take" :captures (("action" "action" . "take") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("every" . "every") ("kind" ("scope" . "escaped round")))))))) :meanings ((action . "take") (targets "target"))))
 ("take escaped quad" ("take escaped quad" :action "take" :captures (("action" "action" . "take") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("kind" ("scope" . "escaped quad")))))))) :meanings ((action . "take") (targets "target"))))
 ("take inside escaped quad" ("take inside escaped quad" :action "take" :captures (("action" "action" . "take") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("modifier" . "inside")) ("mod" ("kind" ("scope" . "escaped quad")))))))) :meanings ((action . "take") (targets "target"))))
 ("take escaped twin" ("take escaped twin" :action "take" :captures (("action" "action" . "take") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("kind" ("scope" . "escaped twin")))))))) :meanings ((action . "take") (targets "target"))))
 ("take escaped box" ("take escaped box" :action "take" :captures (("action" "action" . "take") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("kind" ("scope" . "escaped box")))))))) :meanings ((action . "take") (targets "target"))))
 ("chuck inside escaped box" ("chuck inside escaped box" :action "chuck" :captures (("action" "action" . "chuck") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("modifier" . "inside")) ("mod" ("kind" ("scope" . "escaped box")))))))) :meanings ((action . "chuck") (targets "target")))))
(tome-every-arg-around-point
 ("take every arg" ("take every arg" :action "take" :captures (("action" "action" . "take") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("every" . "every") ("kind" ("codescope" . "arg")))))))) :meanings ((action . "take") (targets "target"))))
 ("chuck every arg blue bomb" ("chuck every arg blue bomb" :action "chuck" :captures (("action" "action" . "chuck") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("every" . "every") ("kind" ("codescope" . "arg")))) ("color" . "blue") ("hat" ("hatletter" . "bomb")))))) :meanings ((action . "chuck") (targets "target"))))
 ("chuck every arg" ("chuck every arg" :action "chuck" :captures (("action" "action" . "chuck") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("every" . "every") ("kind" ("codescope" . "arg")))))))) :meanings ((action . "chuck") (targets "target")))))
(tome-every-arg-without-tree-sitter-uses-sexps
 ("take every arg blue lamp" ("take every arg blue lamp" :action "take" :captures (("action" "action" . "take") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("every" . "every") ("kind" ("codescope" . "arg")))) ("color" . "blue") ("hat" ("hatletter" . "lamp")))))) :meanings ((action . "take") (targets "target")))))
(tome-every-funk-in-the-buffer
 ("take every funk" ("take every funk" :action "take" :captures (("action" "action" . "take") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("every" . "every") ("kind" ("codescope" . "funk")))))))) :meanings ((action . "take") (targets "target")))))
(tome-every-in-the-awake-vocabulary
 ("take every token" ("take every token" :action "take" :captures (("action" "action" . "take") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("every" . "every") ("kind" ("scope" . "token")))))))) :meanings ((action . "take") (targets "target")))))
(tome-every-line-in-a-paragraph-or-a-scope
 ("front every line" ("front every line" :action "front" :captures (("action" "action" . "front") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("every" . "every") ("kind" ("scope" . "line")))))))) :meanings ((action . "front") (targets "target"))))
 ("chuck every line funk blue lamp" ("chuck every line funk blue lamp" :action "chuck" :captures (("action" "action" . "chuck") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("every" . "every") ("kind" ("scope" . "line"))) ("mod" ("kind" ("codescope" . "funk")))) ("color" . "blue") ("hat" ("hatletter" . "lamp")))))) :meanings ((action . "chuck") (targets "target")))))
(tome-every-over-a-range
 ("take every line air past blue bomb" ("take every line air past blue bomb" :action "take" :captures (("action" "action" . "take") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("every" . "every") ("kind" ("scope" . "line")))) ("hat" ("hatletter" . "air"))) ("connective" ("range" . "past")) ("primitive" ("color" . "blue") ("hat" ("hatletter" . "bomb")))))) :meanings ((action . "take") (targets "target")))))
(tome-every-statement-in-a-block
 ("take every statement blue air" ("take every statement blue air" :action "take" :captures (("action" "action" . "take") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("every" . "every") ("kind" ("codescope" . "statement")))) ("color" . "blue") ("hat" ("hatletter" . "air")))))) :meanings ((action . "take") (targets "target")))))
(tome-extend-adds-to-the-cursors
 ("take air" ("take air" :action "take" :captures (("action" "action" . "take") ("target" "target" ("span" ("primitive" ("hat" ("hatletter" . "air")))))) :meanings ((action . "take") (targets "target"))))
 ("extend blue bomb" ("extend blue bomb" :action "extend" :captures (("action" "action" . "extend") ("target" "target" ("span" ("primitive" ("color" . "blue") ("hat" ("hatletter" . "bomb")))))) :meanings ((action . "extend") (targets "target"))))
 ("take air" ("take air" :action "take" :captures (("action" "action" . "take") ("target" "target" ("span" ("primitive" ("hat" ("hatletter" . "air")))))) :meanings ((action . "take") (targets "target"))))
 ("extend post blue bomb" ("extend post blue bomb" :action "extend post" :captures (("action" "action" . "extend post") ("target" "target" ("span" ("primitive" ("color" . "blue") ("hat" ("hatletter" . "bomb")))))) :meanings ((action . "extend post") (targets "target")))))
(tome-family-says-the-commands-of-a-modes-keymap
 ("merge keep lower" ("merge keep lower" :command "merge keep lower" :captures (("customcommand" "customcommand" . "merge keep lower")) :meanings ((command . "merge keep lower")))))
(tome-family-takes-commands-for-a-mode-without-a-keymap
 ("loud shout" ("loud shout" :command "loud shout" :captures (("customcommand" "customcommand" . "loud shout")) :meanings ((command . "loud shout")))))
(tome-flash-and-highlight-mark-the-targets
 ("flash air" ("flash air" :action "flash" :captures (("action" "action" . "flash") ("target" "target" ("span" ("primitive" ("hat" ("hatletter" . "air")))))) :meanings ((action . "flash") (targets "target"))))
 ("highlight air and gust" ("highlight air and gust" :action "highlight" :captures (("action" "action" . "highlight") ("target" "target" ("span" ("primitive" ("hat" ("hatletter" . "air")))) ("span" ("primitive" ("hat" ("hatletter" . "gust")))))) :meanings ((action . "highlight") (targets "target"))))
 ("highlight blue bomb" ("highlight blue bomb" :action "highlight" :captures (("action" "action" . "highlight") ("target" "target" ("span" ("primitive" ("color" . "blue") ("hat" ("hatletter" . "bomb")))))) :meanings ((action . "highlight") (targets "target"))))
 ("highlight blue bomb" ("highlight blue bomb" :action "highlight" :captures (("action" "action" . "highlight") ("target" "target" ("span" ("primitive" ("color" . "blue") ("hat" ("hatletter" . "bomb")))))) :meanings ((action . "highlight") (targets "target")))))
(tome-flash-then-chuck-each-as-one-undo-step
 ("chuck air" ("chuck air" :action "chuck" :captures (("action" "action" . "chuck") ("target" "target" ("span" ("primitive" ("hat" ("hatletter" . "air")))))) :meanings ((action . "chuck") (targets "target"))))
 ("chuck gust" ("chuck gust" :action "chuck" :captures (("action" "action" . "chuck") ("target" "target" ("span" ("primitive" ("hat" ("hatletter" . "gust")))))) :meanings ((action . "chuck") (targets "target")))))
(tome-follow-opens-the-file-named-at-the-target
 ("follow air" ("follow air" :action "follow" :captures (("action" "action" . "follow") ("target" "target" ("span" ("primitive" ("hat" ("hatletter" . "air")))))) :meanings ((action . "follow") (targets "target")))))
(tome-force-language
 ("force python" ("force python" :command "force" :language "python" :captures (("language" "language" . "python")) :meanings ((command . "force") (fields (language . "language")))))
 ("take funk" ("take funk" :action "take" :captures (("action" "action" . "take") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("kind" ("codescope" . "funk")))))))) :meanings ((action . "take") (targets "target"))))
 ("clear language mode" ("clear language mode" :command "clear language mode" :captures nil :meanings ((command . "clear language mode")))))
(tome-format-rewrites-the-target
 ("format snake at blue bomb" ("format snake at blue bomb" :action "format" :formatter "snake" :captures (("reformat" "reformat" . "format") ("formatter" "formatter" . "snake") ("target" "target" ("span" ("primitive" ("color" . "blue") ("hat" ("hatletter" . "bomb")))))) :meanings ((action . "format") (fields (formatter . "formatter")) (targets "target"))))
 ("format unformat at blue bomb" ("format unformat at blue bomb" :action "format" :formatter "unformat" :captures (("reformat" "reformat" . "format") ("reformatter" "reformatter" . "unformat") ("target" "target" ("span" ("primitive" ("color" . "blue") ("hat" ("hatletter" . "bomb")))))) :meanings ((action . "format") (fields (formatter . "reformatter")) (targets "target"))))
 ("format capital at line air" ("format capital at line air" :action "format" :formatter "capital" :captures (("reformat" "reformat" . "format") ("reformatter" "reformatter" . "capital") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("kind" ("scope" . "line")))) ("hat" ("hatletter" . "air")))))) :meanings ((action . "format") (fields (formatter . "reformatter")) (targets "target")))))
(tome-formatter-paste-types-the-last-kill-formatted
 ("snake paste" ("snake paste" :command "dictate" :formatter "snake" :captures (("formatter" "formatter" . "snake") ("pasted" "pasted" . "paste")) :meanings ((command . "dictate") (fields (formatter . "formatter")))))
 ("say paste" ("say paste" :command "dictate" :formatter "say" :captures (("formatter" "formatter" . "say") ("pasted" "pasted" . "paste")) :meanings ((command . "dictate") (fields (formatter . "formatter"))))))
(tome-front-and-post-a-list
 ("front air and gust" ("front air and gust" :action "front" :captures (("action" "action" . "front") ("target" "target" ("span" ("primitive" ("hat" ("hatletter" . "air")))) ("span" ("primitive" ("hat" ("hatletter" . "gust")))))) :meanings ((action . "front") (targets "target"))))
 ("post blue bomb" ("post blue bomb" :action "post" :captures (("action" "action" . "post") ("target" "target" ("span" ("primitive" ("color" . "blue") ("hat" ("hatletter" . "bomb")))))) :meanings ((action . "post") (targets "target")))))
(tome-front-and-post-move-point-around-the-target
 ("front blue bomb" ("front blue bomb" :action "front" :captures (("action" "action" . "front") ("target" "target" ("span" ("primitive" ("color" . "blue") ("hat" ("hatletter" . "bomb")))))) :meanings ((action . "front") (targets "target"))))
 ("post blue bomb" ("post blue bomb" :action "post" :captures (("action" "action" . "post") ("target" "target" ("span" ("primitive" ("color" . "blue") ("hat" ("hatletter" . "bomb")))))) :meanings ((action . "post") (targets "target")))))
(tome-full-line-keeps-the-indentation
 ("take line" ("take line" :action "take" :captures (("action" "action" . "take") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("kind" ("scope" . "line")))))))) :meanings ((action . "take") (targets "target"))))
 ("take full line" ("take full line" :action "take" :captures (("action" "action" . "take") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("kind" ("scope" . "full line")))))))) :meanings ((action . "take") (targets "target"))))
 ("chuck full line" ("chuck full line" :action "chuck" :captures (("action" "action" . "chuck") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("kind" ("scope" . "full line")))))))) :meanings ((action . "chuck") (targets "target")))))
(tome-fuse-is-scratched-as-one-command
 ("fuse line" ("fuse line" :action "fuse" :captures (("action" "action" . "fuse") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("kind" ("scope" . "line")))))))) :meanings ((action . "fuse") (targets "target"))))
 ("scratch that" ("scratch that" :command "scratch that" :captures nil :meanings ((command . "scratch that")))))
(tome-git-accept-keeps-the-side-of-the-target
 ("git accept this" ("git accept this" :action "git accept" :captures (("customaction" "customaction" . "git accept") ("target" "target" ("span" ("primitive" ("mark" . "this"))))) :meanings ((action . "git accept") (targets "target")))))
(tome-git-no-stage-finds-the-staged-line-below-unstaged-lines
 ("git stage this" ("git stage this" :action "git stage" :captures (("customaction" "customaction" . "git stage") ("target" "target" ("span" ("primitive" ("mark" . "this"))))) :meanings ((action . "git stage") (targets "target"))))
 ("git no stage this" ("git no stage this" :action "git no stage" :captures (("customaction" "customaction" . "git no stage") ("target" "target" ("span" ("primitive" ("mark" . "this"))))) :meanings ((action . "git no stage") (targets "target")))))
(tome-git-refuses-an-unsaved-buffer
 ("git stage this" ("git stage this" :action "git stage" :captures (("customaction" "customaction" . "git stage") ("target" "target" ("span" ("primitive" ("mark" . "this"))))) :meanings ((action . "git stage") (targets "target")))))
(tome-git-restore-keeps-a-missing-final-newline
 ("git restore this" ("git restore this" :action "git restore" :captures (("customaction" "customaction" . "git restore") ("target" "target" ("span" ("primitive" ("mark" . "this"))))) :meanings ((action . "git restore") (targets "target")))))
(tome-git-revert-puts-back-deleted-lines
 ("git restore this" ("git restore this" :action "git restore" :captures (("customaction" "customaction" . "git restore") ("target" "target" ("span" ("primitive" ("mark" . "this"))))) :meanings ((action . "git restore") (targets "target")))))
(tome-git-revert-puts-back-the-staged-lines-and-scratches
 ("git restore this" ("git restore this" :action "git restore" :captures (("customaction" "customaction" . "git restore") ("target" "target" ("span" ("primitive" ("mark" . "this"))))) :meanings ((action . "git restore") (targets "target"))))
 ("scratch that" ("scratch that" :command "scratch that" :captures nil :meanings ((command . "scratch that")))))
(tome-git-stage-and-unstage-the-hunk-at-the-target
 ("git stage this" ("git stage this" :action "git stage" :captures (("customaction" "customaction" . "git stage") ("target" "target" ("span" ("primitive" ("mark" . "this"))))) :meanings ((action . "git stage") (targets "target"))))
 ("git no stage this" ("git no stage this" :action "git no stage" :captures (("customaction" "customaction" . "git no stage") ("target" "target" ("span" ("primitive" ("mark" . "this"))))) :meanings ((action . "git no stage") (targets "target")))))
(tome-give-drops-the-selection-on-the-target
 ("take air" ("take air" :action "take" :captures (("action" "action" . "take") ("target" "target" ("span" ("primitive" ("hat" ("hatletter" . "air")))))) :meanings ((action . "take") (targets "target"))))
 ("give blue bomb" ("give blue bomb" :action "give" :captures (("action" "action" . "give") ("target" "target" ("span" ("primitive" ("color" . "blue") ("hat" ("hatletter" . "bomb")))))) :meanings ((action . "give") (targets "target"))))
 ("give air" ("give air" :action "give" :captures (("action" "action" . "give") ("target" "target" ("span" ("primitive" ("hat" ("hatletter" . "air")))))) :meanings ((action . "give") (targets "target")))))
(tome-glyphs-and-character-pairs
 ("take glyph dollar" ("take glyph dollar" :action "take" :captures (("action" "action" . "take") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("kind" ("grapheme" ("symbol" . "dollar"))))))))) :meanings ((action . "take") (targets "target"))))
 ("take every glyph dollar" ("take every glyph dollar" :action "take" :captures (("action" "action" . "take") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("every" . "every") ("kind" ("grapheme" ("symbol" . "dollar"))))))))) :meanings ((action . "take") (targets "target"))))
 ("take next glyph pipe" ("take next glyph pipe" :action "take" :captures (("action" "action" . "take") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("relative" . "next") ("kind" ("grapheme" ("symbol" . "pipe"))))))))) :meanings ((action . "take") (targets "target"))))
 ("take inside car dollar" ("take inside car dollar" :action "take" :captures (("action" "action" . "take") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("side" . "inside") ("grapheme" ("symbol" . "dollar")))))))) :meanings ((action . "take") (targets "target"))))
 ("take outside car dollar" ("take outside car dollar" :action "take" :captures (("action" "action" . "take") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("side" . "outside") ("grapheme" ("symbol" . "dollar")))))))) :meanings ((action . "take") (targets "target"))))
 ("take outside car left paren" ("take outside car left paren" :action "take" :captures (("action" "action" . "take") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("side" . "outside") ("grapheme" ("symbol" . "left paren")))))))) :meanings ((action . "take") (targets "target"))))
 ("take inside car pipe" ("take inside car pipe" :action "take" :captures (("action" "action" . "take") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("side" . "inside") ("grapheme" ("symbol" . "pipe")))))))) :meanings ((action . "take") (targets "target")))))
(tome-go-and-cancel-need-a-prompt
 ("go ahead" ("go ahead" :command "go ahead" :captures nil :meanings ((command . "go ahead"))))
 ("cancel" ("cancel" :command "cancel" :captures nil :meanings ((command . "cancel")))))
(tome-go-back-returns-to-the-mark
 ("mark" ("mark" :command "mark" :captures (("rowcommand" "rowcommand" . "mark")) :meanings ((command . "mark"))))
 ("go back" ("go back" :command "go back" :captures (("rowcommand" "rowcommand" . "go back")) :meanings ((command . "go back")))))
(tome-go-tab-selects-by-number
 ("tab open" ("tab open" :command "tab open" :captures (("rowcommand" "rowcommand" . "tab open")) :meanings ((command . "tab open"))))
 ("tab duplicate" ("tab duplicate" :command "tab duplicate" :captures (("rowcommand" "rowcommand" . "tab duplicate")) :meanings ((command . "tab duplicate"))))
 ("go tab one" ("go tab one" :command "go tab" :count 1 :captures (("small" "small" . 1)) :meanings ((command . "go tab") (fields (count . "small")))))
 ("go tab final" ("go tab final" :command "go tab final" :captures (("rowcommand" "rowcommand" . "go tab final")) :meanings ((command . "go tab final"))))
 ("go tab nine" ("go tab nine" :command "go tab" :count 9 :captures (("small" "small" . 9)) :meanings ((command . "go tab") (fields (count . "small")))))
 ("go tab zero" ("go tab zero" :command "go tab" :count 0 :captures (("small" "small" . 0)) :meanings ((command . "go tab") (fields (count . "small")))))
 ("tab close" ("tab close" :command "tab close" :captures (("rowcommand" "rowcommand" . "tab close")) :meanings ((command . "tab close"))))
 ("tab restore" ("tab restore" :command "tab restore" :captures (("rowcommand" "rowcommand" . "tab restore")) :meanings ((command . "tab restore")))))
(tome-grand-is-the-enclosing-instance
 ("take grand round" ("take grand round" :action "take" :captures (("action" "action" . "take") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("grand" . "grand") ("kind" ("scope" . "round")))))))) :meanings ((action . "take") (targets "target")))))
(tome-hats-off-leaves-hat-targets-unsaid
 ("chuck air")
 ("chuck glyph bomb" ("chuck glyph bomb" :action "chuck" :captures (("action" "action" . "chuck") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("kind" ("grapheme" ("letter" . "b"))))))))) :meanings ((action . "chuck") (targets "target"))))
 ("chuck row two" ("chuck row two" :action "chuck" :captures (("action" "action" . "chuck") ("target" "target" ("span" ("primitive" ("line" ("row" . "row") ("small" . 2)))))) :meanings ((action . "chuck") (targets "target"))))
 ("chuck air" ("chuck air" :action "chuck" :captures (("action" "action" . "chuck") ("target" "target" ("span" ("primitive" ("hat" ("hatletter" . "air")))))) :meanings ((action . "chuck") (targets "target")))))
(tome-hats-on-digits-symbols-and-special
 ("take five" ("take five" :action "take" :captures (("action" "action" . "take") ("target" "target" ("span" ("primitive" ("hat" ("hatunit" . "five")))))) :meanings ((action . "take") (targets "target"))))
 ("take blue plus" ("take blue plus" :action "take" :captures (("action" "action" . "take") ("target" "target" ("span" ("primitive" ("color" . "blue") ("hat" ("hatsymbol" . "plus")))))) :meanings ((action . "take") (targets "target"))))
 ("take red special" ("take red special" :action "take" :captures (("action" "action" . "take") ("target" "target" ("span" ("primitive" ("color" . "red") ("hat" ("hatspecial" . "special")))))) :meanings ((action . "take") (targets "target"))))
 ("take red cap" ("take red cap" :action "take" :captures (("action" "action" . "take") ("target" "target" ("span" ("primitive" ("color" . "red") ("hat" ("hatletter" . "cap")))))) :meanings ((action . "take") (targets "target")))))
(tome-head-inside-is-a-chain
 ("take head inside round blue bomb" ("take head inside round blue bomb" :action "take" :captures (("action" "action" . "take") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("modifier" . "head")) ("mod" ("modifier" . "inside")) ("mod" ("kind" ("scope" . "round")))) ("color" . "blue") ("hat" ("hatletter" . "bomb")))))) :meanings ((action . "take") (targets "target")))))
(tome-head-runs-from-the-line-start
 ("chuck head blue bomb" ("chuck head blue bomb" :action "chuck" :captures (("action" "action" . "chuck") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("modifier" . "head"))) ("color" . "blue") ("hat" ("hatletter" . "bomb")))))) :meanings ((action . "chuck") (targets "target")))))
(tome-heard-shows-each-phrase-and-links-commands
 ("chuck air" ("chuck air" :action "chuck" :captures (("action" "action" . "chuck") ("target" "target" ("span" ("primitive" ("hat" ("hatletter" . "air")))))) :meanings ((action . "chuck") (targets "target"))))
 ("not a command at all"))
(tome-help-lists-code-words-with-what-they-type-here
 ("help operators" ("help operators" :command "help operators" :captures (("rowcommand" "rowcommand" . "help operators")) :meanings ((command . "help operators"))))
 ("help reserved" ("help reserved" :command "help reserved" :captures (("rowcommand" "rowcommand" . "help reserved")) :meanings ((command . "help reserved"))))
 ("help pairs" ("help pairs" :command "help pairs" :captures (("rowcommand" "rowcommand" . "help pairs")) :meanings ((command . "help pairs")))))
(tome-help-lists-say-each-word-and-what-it-stands-for
 ("help alphabet" ("help alphabet" :command "help alphabet" :captures (("rowcommand" "rowcommand" . "help alphabet")) :meanings ((command . "help alphabet"))))
 ("help formatters" ("help formatters" :command "help formatters" :captures (("rowcommand" "rowcommand" . "help formatters")) :meanings ((command . "help formatters")))))
(tome-help-names-the-language-only-for-code-words
 ("help alphabet" ("help alphabet" :command "help alphabet" :captures (("rowcommand" "rowcommand" . "help alphabet")) :meanings ((command . "help alphabet"))))
 ("help operators" ("help operators" :command "help operators" :captures (("rowcommand" "rowcommand" . "help operators")) :meanings ((command . "help operators")))))
(tome-help-search-lists-the-sayings-with-the-words
 ("help search scratch" ("help search scratch" :command "help search" :text "scratch" :captures (("lookup" "lookup" . "help search") ("text" "text" . "scratch")) :meanings ((command . "help search") (fields (text . "text"))))))
(tome-help-snip-shows-the-language-snippets-it-would-insert
 ("help snip" ("help snip" :command "help snip" :captures (("rowcommand" "rowcommand" . "help snip")) :meanings ((command . "help snip")))))
(tome-increment-and-decrement-change-numbers
 ("increment air" ("increment air" :action "increment" :captures (("action" "action" . "increment") ("target" "target" ("span" ("primitive" ("hat" ("hatletter" . "air")))))) :meanings ((action . "increment") (targets "target"))))
 ("decrement line air" ("decrement line air" :action "decrement" :captures (("action" "action" . "decrement") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("kind" ("scope" . "line")))) ("hat" ("hatletter" . "air")))))) :meanings ((action . "decrement") (targets "target")))))
(tome-increment-fails-without-a-number
 ("increment air" ("increment air" :action "increment" :captures (("action" "action" . "increment") ("target" "target" ("span" ("primitive" ("hat" ("hatletter" . "air")))))) :meanings ((action . "increment") (targets "target")))))
(tome-increment-leaves-hyphens-and-decimals-alone
 ("increment line air" ("increment line air" :action "increment" :captures (("action" "action" . "increment") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("kind" ("scope" . "line")))) ("hat" ("hatletter" . "air")))))) :meanings ((action . "increment") (targets "target")))))
(tome-indent-and-dedent-shift-lines
 ("indent air past blue bomb" ("indent air past blue bomb" :action "indent" :captures (("action" "action" . "indent") ("target" "target" ("span" ("primitive" ("hat" ("hatletter" . "air"))) ("connective" ("range" . "past")) ("primitive" ("color" . "blue") ("hat" ("hatletter" . "bomb")))))) :meanings ((action . "indent") (targets "target"))))
 ("dedent blue bomb" ("dedent blue bomb" :action "dedent" :captures (("action" "action" . "dedent") ("target" "target" ("span" ("primitive" ("color" . "blue") ("hat" ("hatletter" . "bomb")))))) :meanings ((action . "dedent") (targets "target")))))
(tome-inside-and-bounds
 ("chuck inside round blue bomb" ("chuck inside round blue bomb" :action "chuck" :captures (("action" "action" . "chuck") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("modifier" . "inside")) ("mod" ("kind" ("scope" . "round")))) ("color" . "blue") ("hat" ("hatletter" . "bomb")))))) :meanings ((action . "chuck") (targets "target"))))
 ("chuck bounds blue bomb" ("chuck bounds blue bomb" :action "chuck" :captures (("action" "action" . "chuck") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("modifier" . "bounds"))) ("color" . "blue") ("hat" ("hatletter" . "bomb")))))) :meanings ((action . "chuck") (targets "target"))))
 ("chuck round air" ("chuck round air" :action "chuck" :captures (("action" "action" . "chuck") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("kind" ("scope" . "round")))) ("hat" ("hatletter" . "air")))))) :meanings ((action . "chuck") (targets "target")))))
(tome-instances-of-the-target-text
 ("take every instance air" ("take every instance air" :action "take" :captures (("action" "action" . "take") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("every" . "every") ("kind" ("scope" . "instance")))) ("hat" ("hatletter" . "air")))))) :meanings ((action . "take") (targets "target"))))
 ("change next instance air" ("change next instance air" :action "change" :captures (("action" "action" . "change") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("relative" . "next") ("kind" ("scope" . "instance")))) ("hat" ("hatletter" . "air")))))) :meanings ((action . "change") (targets "target")))))
(tome-its-takes-the-mark-before-it
 ("bring air after its line" ("bring air after its line" :action "bring" :position "after" :captures (("transfer" "transfer" . "bring") ("target_1" "target" ("span" ("primitive" ("hat" ("hatletter" . "air"))))) ("position" "position" . "after") ("target_2" "target" ("span" ("primitive" ("chain" ("mod" ("modifier" . "its")) ("mod" ("kind" ("scope" . "line")))))))) :meanings ((action . "bring") (fields (position . "position")) (targets "target_1" "target_2"))))
 ("take its" ("take its" :action "take" :captures (("action" "action" . "take") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("modifier" . "its"))))))) :meanings ((action . "take") (targets "target")))))
(tome-join-joins-a-line-with-the-next
 ("join air" ("join air" :action "join" :captures (("action" "action" . "join") ("target" "target" ("span" ("primitive" ("hat" ("hatletter" . "air")))))) :meanings ((action . "join") (targets "target")))))
(tome-join-joins-the-lines-of-a-range
 ("join air past blue bomb" ("join air past blue bomb" :action "join" :captures (("action" "action" . "join") ("target" "target" ("span" ("primitive" ("hat" ("hatletter" . "air"))) ("connective" ("range" . "past")) ("primitive" ("color" . "blue") ("hat" ("hatletter" . "bomb")))))) :meanings ((action . "join") (targets "target")))))
(tome-just-leaves-the-whitespace
 ("chuck just air" ("chuck just air" :action "chuck" :captures (("action" "action" . "chuck") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("modifier" . "just"))) ("hat" ("hatletter" . "air")))))) :meanings ((action . "chuck") (targets "target")))))
(tome-key-presses
 ("control air" ("control air" :command "key" :keys (("mods" ("modkey" . "control")) ("unmodified" ("letter" . "a"))) :captures (("chord" "chord" ("mods" ("modkey" . "control")) ("unmodified" ("letter" . "a")))) :meanings ((command . "key") (fields (keys . "chord")))))
 ("meta fine" ("meta fine" :command "key" :keys (("mods" ("modkey" . "meta")) ("unmodified" ("letter" . "f"))) :captures (("chord" "chord" ("mods" ("modkey" . "meta")) ("unmodified" ("letter" . "f")))) :meanings ((command . "key") (fields (keys . "chord")))))
 ("shift air" ("shift air" :command "key" :keys (("mods" ("modkey" . "shift")) ("unmodified" ("letter" . "a"))) :captures (("chord" "chord" ("mods" ("modkey" . "shift")) ("unmodified" ("letter" . "a")))) :meanings ((command . "key") (fields (keys . "chord")))))
 ("dot" ("dot" :command "key" :keys "dot" :captures (("symbol" "symbol" . "dot")) :meanings ((command . "key") (fields (keys . "symbol")))))
 ("press space right paren" ("press space right paren" :command "key" :keys (("key" ("unmodified" ("specialkey" . "space"))) ("key" ("unmodified" ("symbol" . "right paren")))) :captures (("press" "press" . "press") ("keys" "keys" ("key" ("unmodified" ("specialkey" . "space"))) ("key" ("unmodified" ("symbol" . "right paren"))))) :meanings ((command . "key") (fields (keys . "keys"))))))
(tome-language-server-actions-need-eglot
 ("relabel air" ("relabel air" :action "relabel" :captures (("action" "action" . "relabel") ("target" "target" ("span" ("primitive" ("hat" ("hatletter" . "air")))))) :meanings ((action . "relabel") (targets "target"))))
 ("quick fix air" ("quick fix air" :action "quick fix" :captures (("action" "action" . "quick fix") ("target" "target" ("span" ("primitive" ("hat" ("hatletter" . "air")))))) :meanings ((action . "quick fix") (targets "target")))))
(tome-language-server-actions-run-a-command-remapped-in-place-of-eglot
 ("relabel air" ("relabel air" :action "relabel" :captures (("action" "action" . "relabel") ("target" "target" ("span" ("primitive" ("hat" ("hatletter" . "air")))))) :meanings ((action . "relabel") (targets "target")))))
(tome-latex-scopes
 ("take sub section" ("take sub section" :action "take" :captures (("action" "action" . "take") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("kind" ("scope" . "sub section")))))))) :meanings ((action . "take") (targets "target"))))
 ("take section" ("take section" :action "take" :captures (("action" "action" . "take") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("kind" ("scope" . "section")))))))) :meanings ((action . "take") (targets "target"))))
 ("take environment" ("take environment" :action "take" :captures (("action" "action" . "take") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("kind" ("scope" . "environment")))))))) :meanings ((action . "take") (targets "target"))))
 ("take grand environment" ("take grand environment" :action "take" :captures (("action" "action" . "take") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("grand" . "grand") ("kind" ("scope" . "environment")))))))) :meanings ((action . "take") (targets "target"))))
 ("take chapter" ("take chapter" :action "take" :captures (("action" "action" . "take") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("kind" ("scope" . "chapter")))))))) :meanings ((action . "take") (targets "target"))))
 ("take command" ("take command" :action "take" :captures (("action" "action" . "take") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("kind" ("scope" . "command")))))))) :meanings ((action . "take") (targets "target"))))
 ("take every section" ("take every section" :action "take" :captures (("action" "action" . "take") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("every" . "every") ("kind" ("scope" . "section")))))))) :meanings ((action . "take") (targets "target"))))
 ("take every section" ("take every section" :action "take" :captures (("action" "action" . "take") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("every" . "every") ("kind" ("scope" . "section")))))))) :meanings ((action . "take") (targets "target")))))
(tome-leading-and-trailing
 ("chuck trailing air" ("chuck trailing air" :action "chuck" :captures (("action" "action" . "chuck") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("modifier" . "trailing"))) ("hat" ("hatletter" . "air")))))) :meanings ((action . "chuck") (targets "target"))))
 ("chuck leading air" ("chuck leading air" :action "chuck" :captures (("action" "action" . "chuck") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("modifier" . "leading"))) ("hat" ("hatletter" . "air")))))) :meanings ((action . "chuck") (targets "target")))))
(tome-left-and-right-paint-and-trim
 ("take left paint" ("take left paint" :action "take" :captures (("action" "action" . "take") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("kind" ("scope" . "left paint")))))))) :meanings ((action . "take") (targets "target"))))
 ("take right paint" ("take right paint" :action "take" :captures (("action" "action" . "take") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("kind" ("scope" . "right paint")))))))) :meanings ((action . "take") (targets "target"))))
 ("take trim inside round air" ("take trim inside round air" :action "take" :captures (("action" "action" . "take") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("modifier" . "trim")) ("mod" ("modifier" . "inside")) ("mod" ("kind" ("scope" . "round")))) ("hat" ("hatletter" . "air")))))) :meanings ((action . "take") (targets "target")))))
(tome-line-marks
 ("take long row two" ("take long row two" :action "take" :captures (("action" "action" . "take") ("target" "target" ("span" ("primitive" ("line" ("longrow" . "long row") ("number" . "2")))))) :meanings ((action . "take") (targets "target"))))
 ("take up one" ("take up one" :action "take" :captures (("action" "action" . "take") ("target" "target" ("span" ("primitive" ("line" ("row" . "up") ("small" . 1)))))) :meanings ((action . "take") (targets "target"))))
 ("take down two" ("take down two" :action "take" :captures (("action" "action" . "take") ("target" "target" ("span" ("primitive" ("line" ("row" . "down") ("small" . 2)))))) :meanings ((action . "take") (targets "target"))))
 ("take row four" ("take row four" :action "take" :captures (("action" "action" . "take") ("target" "target" ("span" ("primitive" ("line" ("row" . "row") ("small" . 4)))))) :meanings ((action . "take") (targets "target"))))
 ("take long row two past four" ("take long row two past four" :action "take" :captures (("action" "action" . "take") ("target" "target" ("span" ("line" ("longrow" . "long row") ("number" . "2")) ("connective" ("range" . "past")) ("number" . "4")))) :meanings ((action . "take") (targets "target"))))
 ("take up two until down one" ("take up two until down one" :action "take" :captures (("action" "action" . "take") ("target" "target" ("span" ("primitive" ("line" ("row" . "up") ("small" . 2))) ("connective" ("range" . "until")) ("primitive" ("line" ("row" . "down") ("small" . 1)))))) :meanings ((action . "take") (targets "target"))))
 ("take last token row three" ("take last token row three" :action "take" :captures (("action" "action" . "take") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("last" . "last") ("kind" ("scope" . "token")))) ("line" ("row" . "row") ("small" . 3)))))) :meanings ((action . "take") (targets "target"))))
 ("take long row nine" ("take long row nine" :action "take" :captures (("action" "action" . "take") ("target" "target" ("span" ("primitive" ("line" ("longrow" . "long row") ("number" . "9")))))) :meanings ((action . "take") (targets "target"))))
 ("chuck long row two" ("chuck long row two" :action "chuck" :captures (("action" "action" . "chuck") ("target" "target" ("span" ("primitive" ("line" ("longrow" . "long row") ("number" . "2")))))) :meanings ((action . "chuck") (targets "target")))))
(tome-literal-targets
 ("bring car dot after blue bomb" ("bring car dot after blue bomb" :action "bring" :position "after" :captures (("transfer" "transfer" . "bring") ("target_1" "target" ("span" ("primitive" ("car" . "car") ("grapheme" ("symbol" . "dot"))))) ("position" "position" . "after") ("target_2" "target" ("span" ("primitive" ("color" . "blue") ("hat" ("hatletter" . "bomb")))))) :meanings ((action . "bring") (fields (position . "position")) (targets "target_1" "target_2"))))
 ("bring number forty two before air" ("bring number forty two before air" :action "bring" :position "before" :captures (("transfer" "transfer" . "bring") ("target_1" "target" ("span" ("primitive" ("numb" . "number") ("number" . "42")))) ("position" "position" . "before") ("target_2" "target" ("span" ("primitive" ("hat" ("hatletter" . "air")))))) :meanings ((action . "bring") (fields (position . "position")) (targets "target_1" "target_2"))))
 ("take car comma" ("take car comma" :action "take" :captures (("action" "action" . "take") ("target" "target" ("span" ("primitive" ("car" . "car") ("grapheme" ("symbol" . "comma")))))) :meanings ((action . "take") (targets "target"))))
 ("take token car dot" ("take token car dot" :action "take" :captures (("action" "action" . "take") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("kind" ("scope" . "token")))) ("car" . "car") ("grapheme" ("symbol" . "dot")))))) :meanings ((action . "take") (targets "target"))))
 ("take car seven" ("take car seven" :action "take" :captures (("action" "action" . "take") ("target" "target" ("span" ("primitive" ("car" . "car") ("grapheme" ("unit" . 7)))))) :meanings ((action . "take") (targets "target")))))
(tome-macros-record-keys-and-phrases
 ("macro record" ("macro record" :command "macro record" :captures nil :meanings ((command . "macro record"))))
 ("number five" ("number five" :command "number" :text "5" :captures (("numb" "numb" . "number") ("number" "number" . "5")) :meanings ((command . "number") (fields (text . "number")))))
 ("macro stop" ("macro stop" :command "macro stop" :captures nil :meanings ((command . "macro stop"))))
 ("macro play" ("macro play" :command "macro play" :captures nil :meanings ((command . "macro play")))))
(tome-macros-replay-a-phrase-with-the-hats-there-now
 ("macro record" ("macro record" :command "macro record" :captures nil :meanings ((command . "macro record"))))
 ("chuck blue bomb" ("chuck blue bomb" :action "chuck" :captures (("action" "action" . "chuck") ("target" "target" ("span" ("primitive" ("color" . "blue") ("hat" ("hatletter" . "bomb")))))) :meanings ((action . "chuck") (targets "target"))))
 ("macro stop" ("macro stop" :command "macro stop" :captures nil :meanings ((command . "macro stop")))))
(tome-macros-save-and-load
 ("macro record" ("macro record" :command "macro record" :captures nil :meanings ((command . "macro record"))))
 ("number five" ("number five" :command "number" :text "5" :captures (("numb" "numb" . "number") ("number" "number" . "5")) :meanings ((command . "number") (fields (text . "number")))))
 ("macro stop" ("macro stop" :command "macro stop" :captures nil :meanings ((command . "macro stop"))))
 ("macro save as twice over" ("macro save as twice over" :command "macro save" :text "twice over" :captures (("text" "text" . "twice over")) :meanings ((command . "macro save") (fields (text . "text")))))
 ("number one" ("number one" :command "number" :text "1" :captures (("numb" "numb" . "number") ("number" "number" . "1")) :meanings ((command . "number") (fields (text . "number")))))
 ("macro play twice over" ("macro play twice over" :command "macro play" :text "twice over" :captures (("macro" "macro" . "twice over")) :meanings ((command . "macro play") (fields (text . "macro")))))
 ("macro play twice over" ("macro play twice over" :command "macro play" :text "twice over" :captures (("macro" "macro" . "twice over")) :meanings ((command . "macro play") (fields (text . "macro")))))
 ("macro play older" ("macro play older" :command "macro play" :text "older" :captures (("macro" "macro" . "older")) :meanings ((command . "macro play") (fields (text . "macro"))))))
(tome-mark-is-the-emacs-mark
 ("take this past mark" ("take this past mark" :action "take" :captures (("action" "action" . "take") ("target" "target" ("span" ("primitive" ("mark" . "this")) ("connective" ("range" . "past")) ("primitive" ("mark" . "mark"))))) :meanings ((action . "take") (targets "target"))))
 ("take mark" ("take mark" :action "take" :captures (("action" "action" . "take") ("target" "target" ("span" ("primitive" ("mark" . "mark"))))) :meanings ((action . "take") (targets "target")))))
(tome-markdown-prose-is-not-code
 ("take string" ("take string" :action "take" :captures (("action" "action" . "take") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("kind" ("scope" . "string")))))))) :meanings ((action . "take") (targets "target")))))
(tome-markdown-sections-and-code-blocks
 ("take funk" ("take funk" :action "take" :captures (("action" "action" . "take") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("kind" ("codescope" . "funk")))))))) :meanings ((action . "take") (targets "target"))))
 ("take funk name" ("take funk name" :action "take" :captures (("action" "action" . "take") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("kind" ("codescope" . "funk name")))))))) :meanings ((action . "take") (targets "target"))))
 ("take section" ("take section" :action "take" :captures (("action" "action" . "take") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("kind" ("scope" . "section")))))))) :meanings ((action . "take") (targets "target"))))
 ("take string" ("take string" :action "take" :captures (("action" "action" . "take") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("kind" ("scope" . "string")))))))) :meanings ((action . "take") (targets "target"))))
 ("take every section" ("take every section" :action "take" :captures (("action" "action" . "take") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("every" . "every") ("kind" ("scope" . "section")))))))) :meanings ((action . "take") (targets "target"))))
 ("take section" ("take section" :action "take" :captures (("action" "action" . "take") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("kind" ("scope" . "section")))))))) :meanings ((action . "take") (targets "target")))))
(tome-match-is-the-nearest-match-of-the-last-search
 ("take match" ("take match" :action "take" :captures (("action" "action" . "take") ("target" "target" ("span" ("primitive" ("mark" . "match"))))) :meanings ((action . "take") (targets "target"))))
 ("take match" ("take match" :action "take" :captures (("action" "action" . "take") ("target" "target" ("span" ("primitive" ("mark" . "match"))))) :meanings ((action . "take") (targets "target")))))
(tome-missing-destination-changes-nothing
 ("bring air after pink gust" ("bring air after pink gust" :action "bring" :position "after" :captures (("transfer" "transfer" . "bring") ("target_1" "target" ("span" ("primitive" ("hat" ("hatletter" . "air"))))) ("position" "position" . "after") ("target_2" "target" ("span" ("primitive" ("color" . "pink") ("hat" ("hatletter" . "gust")))))) :meanings ((action . "bring") (fields (position . "position")) (targets "target_1" "target_2"))))
 ("swap air with that" ("swap air with that" :action "swap" :captures (("exchange" "exchange" . "swap") ("span_1" "span" ("primitive" ("hat" ("hatletter" . "air")))) ("span_2" "span" ("primitive" ("mark" . "that")))) :meanings ((action . "swap") (targets "span_1" "span_2")))))
(tome-missing-scope-changes-nothing
 ("chuck round air" ("chuck round air" :action "chuck" :captures (("action" "action" . "chuck") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("kind" ("scope" . "round")))) ("hat" ("hatletter" . "air")))))) :meanings ((action . "chuck") (targets "target"))))
 ("chuck fifth token" ("chuck fifth token" :action "chuck" :captures (("action" "action" . "chuck") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("ordinal" . 5) ("kind" ("scope" . "token")))))))) :meanings ((action . "chuck") (targets "target")))))
(tome-mixed-mode-can-type-names-in-code
 ("mixed mode" ("mixed mode" :command "mixed mode" :captures nil :meanings ((command . "mixed mode"))))
 ("get user name" ("get user name" :command "prose" :text "get user name" :captures (("text" "text" . "get user name")) :meanings ((command . "prose") (fields (text . "text")))))
 ("Get user name." ("get user name." :command "prose" :text "get user name." :captures (("text" "text" . "get user name.")) :meanings ((command . "prose") (fields (text . "text")))))
 ("capital" ("capital" :command "capital" :captures nil :meanings ((command . "capital"))))
 ("don't stop" ("don't stop" :command "prose" :text "don't stop" :captures (("text" "text" . "don't stop")) :meanings ((command . "prose") (fields (text . "text")))))
 ("add the tax" ("add the tax" :command "prose" :text "add the tax" :captures (("text" "text" . "add the tax")) :meanings ((command . "prose") (fields (text . "text")))))
 ("add the tax" ("add the tax" :command "prose" :text "add the tax" :captures (("text" "text" . "add the tax")) :meanings ((command . "prose") (fields (text . "text")))))
 ("hello there" ("hello there" :command "prose" :text "hello there" :captures (("text" "text" . "hello there")) :meanings ((command . "prose") (fields (text . "text")))))
 ("get user name" ("get user name" :command "prose" :text "get user name" :captures (("text" "text" . "get user name")) :meanings ((command . "prose") (fields (text . "text")))))
 ("get user name" ("get user name" :command "prose" :text "get user name" :captures (("text" "text" . "get user name")) :meanings ((command . "prose") (fields (text . "text")))))
 ("get user name" ("get user name" :command "prose" :text "get user name" :captures (("text" "text" . "get user name")) :meanings ((command . "prose") (fields (text . "text"))))))
(tome-mixed-mode-runs-commands-and-types-the-rest
 ("mixed mode" ("mixed mode" :command "mixed mode" :captures nil :meanings ((command . "mixed mode"))))
 ("chuck air" ("chuck air" :action "chuck" :captures (("action" "action" . "chuck") ("target" "target" ("span" ("primitive" ("hat" ("hatletter" . "air")))))) :meanings ((action . "chuck") (targets "target"))))
 ("hello there" ("hello there" :command "prose" :text "hello there" :captures (("text" "text" . "hello there")) :meanings ((command . "prose") (fields (text . "text")))))
 ("take that" ("take that" :action "take" :captures (("action" "action" . "take") ("target" "target" ("span" ("primitive" ("mark" . "that"))))) :meanings ((action . "take") (targets "target"))))
 ("dictation mode" ("dictation mode" :command "dictation mode" :captures nil :meanings ((command . "dictation mode"))))
 ("chuck air" ("chuck air" :command "prose" :text "chuck air" :captures (("text" "text" . "chuck air")) :meanings ((command . "prose") (fields (text . "text"))))))
(tome-mode-line-shows-the-last-phrase-heard-for-a-while
 ("chuck air" ("chuck air" :action "chuck" :captures (("action" "action" . "chuck") ("target" "target" ("span" ("primitive" ("hat" ("hatletter" . "air")))))) :meanings ((action . "chuck") (targets "target"))))
 ("not a command at all")
 ("half done 50% done")
 ("chuck air"))
(tome-move-removes-the-source
 ("move air after gust" ("move air after gust" :action "move" :position "after" :captures (("transfer" "transfer" . "move") ("target_1" "target" ("span" ("primitive" ("hat" ("hatletter" . "air"))))) ("position" "position" . "after") ("target_2" "target" ("span" ("primitive" ("hat" ("hatletter" . "gust")))))) :meanings ((action . "move") (fields (position . "position")) (targets "target_1" "target_2"))))
 ("scratch that" ("scratch that" :command "scratch that" :captures nil :meanings ((command . "scratch that")))))
(tome-move-without-destination-goes-to-point
 ("move air" ("move air" :action "move" :captures (("transfer" "transfer" . "move") ("target" "target" ("span" ("primitive" ("hat" ("hatletter" . "air")))))) :meanings ((action . "move") (targets "target")))))
(tome-moving-the-cursor-leaves-the-mark-behind
 ("post blue bomb" ("post blue bomb" :action "post" :captures (("action" "action" . "post") ("target" "target" ("span" ("primitive" ("color" . "blue") ("hat" ("hatletter" . "bomb")))))) :meanings ((action . "post") (targets "target")))))
(tome-nope-twice-reverts-two-commands-in-order
 ("chuck air" ("chuck air" :action "chuck" :captures (("action" "action" . "chuck") ("target" "target" ("span" ("primitive" ("hat" ("hatletter" . "air")))))) :meanings ((action . "chuck") (targets "target"))))
 ("bring gust" ("bring gust" :action "bring" :captures (("transfer" "transfer" . "bring") ("target" "target" ("span" ("primitive" ("hat" ("hatletter" . "gust")))))) :meanings ((action . "bring") (targets "target"))))
 ("scratch that" ("scratch that" :command "scratch that" :captures nil :meanings ((command . "scratch that"))))
 ("scratch that" ("scratch that" :command "scratch that" :captures nil :meanings ((command . "scratch that")))))
(tome-notebook-cells
 ("take code cell" ("take code cell" :action "take" :captures (("action" "action" . "take") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("kind" ("scope" . "code cell")))))))) :meanings ((action . "take") (targets "target"))))
 ("take every code cell" ("take every code cell" :action "take" :captures (("action" "action" . "take") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("every" . "every") ("kind" ("scope" . "code cell")))))))) :meanings ((action . "take") (targets "target")))))
(tome-number-and-repeat
 ("number forty two" ("number forty two" :command "number" :text "42" :captures (("numb" "numb" . "number") ("number" "number" . "42")) :meanings ((command . "number") (fields (text . "number")))))
 ("twice" ("twice" :command "twice" :captures nil :meanings ((command . "twice"))))
 ("number zero" ("number zero" :command "number" :text "0" :captures (("numb" "numb" . "number") ("number" "number" . "0")) :meanings ((command . "number") (fields (text . "number")))))
 ("three times" ("three times" :command "times" :count 3 :captures (("small" "small" . 3)) :meanings ((command . "times") (fields (count . "small")))))
 ("repeat that two times" ("repeat that two times" :command "repeat that" :count 2 :captures (("small" "small" . 2)) :meanings ((command . "repeat that") (fields (count . "small")))))
 ("scratch that" ("scratch that" :command "scratch that" :captures nil :meanings ((command . "scratch that"))))
 ("again" ("again" :command "again" :captures nil :meanings ((command . "again")))))
(tome-ordinal-ranges
 ("take first past third token" ("take first past third token" :action "take" :captures (("action" "action" . "take") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("nth" ("ordinal" . 1)) ("range" . "past") ("nth" ("ordinal" . 3)) ("kind" ("scope" . "token")))))))) :meanings ((action . "take") (targets "target"))))
 ("take first between last token" ("take first between last token" :action "take" :captures (("action" "action" . "take") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("nth" ("ordinal" . 1)) ("range" . "between") ("nth" ("last" . "last")) ("kind" ("scope" . "token")))))))) :meanings ((action . "take") (targets "target"))))
 ("take second until last token" ("take second until last token" :action "take" :captures (("action" "action" . "take") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("nth" ("ordinal" . 2)) ("range" . "until") ("nth" ("last" . "last")) ("kind" ("scope" . "token")))))))) :meanings ((action . "take") (targets "target"))))
 ("take second last past last line" ("take second last past last line" :action "take" :captures (("action" "action" . "take") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("nth" ("ordinal" . 2) ("last" . "last")) ("range" . "past") ("nth" ("last" . "last")) ("kind" ("scope" . "line")))))))) :meanings ((action . "take") (targets "target")))))
(tome-ordinals-count-in-the-iteration-scope
 ("take second token" ("take second token" :action "take" :captures (("action" "action" . "take") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("ordinal" . 2) ("kind" ("scope" . "token")))))))) :meanings ((action . "take") (targets "target"))))
 ("take last token" ("take last token" :action "take" :captures (("action" "action" . "take") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("last" . "last") ("kind" ("scope" . "token")))))))) :meanings ((action . "take") (targets "target"))))
 ("take second last token" ("take second last token" :action "take" :captures (("action" "action" . "take") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("ordinal" . 2) ("last" . "last") ("kind" ("scope" . "token")))))))) :meanings ((action . "take") (targets "target"))))
 ("take first line" ("take first line" :action "take" :captures (("action" "action" . "take") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("ordinal" . 1) ("kind" ("scope" . "line")))))))) :meanings ((action . "take") (targets "target"))))
 ("take last line" ("take last line" :action "take" :captures (("action" "action" . "take") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("last" . "last") ("kind" ("scope" . "line")))))))) :meanings ((action . "take") (targets "target"))))
 ("take first char air" ("take first char air" :action "take" :captures (("action" "action" . "take") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("ordinal" . 1) ("kind" ("scope" . "char")))) ("hat" ("hatletter" . "air")))))) :meanings ((action . "take") (targets "target")))))
(tome-org-sections
 ("take section" ("take section" :action "take" :captures (("action" "action" . "take") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("kind" ("scope" . "section")))))))) :meanings ((action . "take") (targets "target"))))
 ("take grand section" ("take grand section" :action "take" :captures (("action" "action" . "take") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("grand" . "grand") ("kind" ("scope" . "section")))))))) :meanings ((action . "take") (targets "target"))))
 ("take every section" ("take every section" :action "take" :captures (("action" "action" . "take") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("every" . "every") ("kind" ("scope" . "section")))))))) :meanings ((action . "take") (targets "target"))))
 ("take every section" ("take every section" :action "take" :captures (("action" "action" . "take") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("every" . "every") ("kind" ("scope" . "section")))))))) :meanings ((action . "take") (targets "target"))))
 ("take next section" ("take next section" :action "take" :captures (("action" "action" . "take") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("relative" . "next") ("kind" ("scope" . "section")))))))) :meanings ((action . "take") (targets "target"))))
 ("take section" ("take section" :action "take" :captures (("action" "action" . "take") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("kind" ("scope" . "section")))))))) :meanings ((action . "take") (targets "target"))))
 ("take section" ("take section" :action "take" :captures (("action" "action" . "take") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("kind" ("scope" . "section")))))))) :meanings ((action . "take") (targets "target")))))
(tome-org-source-blocks-follow-org-src-lang-modes
 ("take funk name" ("take funk name" :action "take" :captures (("action" "action" . "take") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("kind" ("codescope" . "funk name")))))))) :meanings ((action . "take") (targets "target"))))
 ("take funk" ("take funk" :action "take" :captures (("action" "action" . "take") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("kind" ("codescope" . "funk")))))))) :meanings ((action . "take") (targets "target")))))
(tome-org-source-blocks-use-their-language
 ("take funk" ("take funk" :action "take" :captures (("action" "action" . "take") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("kind" ("codescope" . "funk")))))))) :meanings ((action . "take") (targets "target"))))
 ("take funk name" ("take funk name" :action "take" :captures (("action" "action" . "take") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("kind" ("codescope" . "funk name")))))))) :meanings ((action . "take") (targets "target"))))
 ("take every identifier" ("take every identifier" :action "take" :captures (("action" "action" . "take") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("every" . "every") ("kind" ("codescope" . "identifier")))))))) :meanings ((action . "take") (targets "target"))))
 ("take funk" ("take funk" :action "take" :captures (("action" "action" . "take") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("kind" ("codescope" . "funk")))))))) :meanings ((action . "take") (targets "target")))))
(tome-padding-and-pad
 ("padding" ("padding" :command "padding" :captures nil :meanings ((command . "padding"))))
 ("pad plus" ("pad plus" :command "pad" :keys "plus" :captures (("symbol" "symbol" . "plus")) :meanings ((command . "pad") (fields (keys . "symbol"))))))
(tome-paint-and-link
 ("take link" ("take link" :action "take" :captures (("action" "action" . "take") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("kind" ("scope" . "link")))))))) :meanings ((action . "take") (targets "target"))))
 ("take paint" ("take paint" :action "take" :captures (("action" "action" . "take") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("kind" ("scope" . "paint")))))))) :meanings ((action . "take") (targets "target")))))
(tome-paired-delimiters
 ("take quad" ("take quad" :action "take" :captures (("action" "action" . "take") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("kind" ("scope" . "quad")))))))) :meanings ((action . "take") (targets "target"))))
 ("take curly" ("take curly" :action "take" :captures (("action" "action" . "take") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("kind" ("scope" . "curly")))))))) :meanings ((action . "take") (targets "target"))))
 ("take box" ("take box" :action "take" :captures (("action" "action" . "take") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("kind" ("scope" . "box")))))))) :meanings ((action . "take") (targets "target"))))
 ("take round" ("take round" :action "take" :captures (("action" "action" . "take") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("kind" ("scope" . "round")))))))) :meanings ((action . "take") (targets "target"))))
 ("take pair" ("take pair" :action "take" :captures (("action" "action" . "take") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("kind" ("scope" . "pair")))))))) :meanings ((action . "take") (targets "target"))))
 ("take inside curly" ("take inside curly" :action "take" :captures (("action" "action" . "take") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("modifier" . "inside")) ("mod" ("kind" ("scope" . "curly")))))))) :meanings ((action . "take") (targets "target"))))
 ("take diamond" ("take diamond" :action "take" :captures (("action" "action" . "take") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("kind" ("scope" . "diamond")))))))) :meanings ((action . "take") (targets "target"))))
 ("take twin" ("take twin" :action "take" :captures (("action" "action" . "take") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("kind" ("scope" . "twin")))))))) :meanings ((action . "take") (targets "target"))))
 ("take skis" ("take skis" :action "take" :captures (("action" "action" . "take") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("kind" ("scope" . "skis")))))))) :meanings ((action . "take") (targets "target")))))
(tome-past-alone-starts-at-point
 ("take past blue bomb" ("take past blue bomb" :action "take" :captures (("action" "action" . "take") ("target" "target" ("span" ("connective" ("range" . "past")) ("primitive" ("color" . "blue") ("hat" ("hatletter" . "bomb")))))) :meanings ((action . "take") (targets "target")))))
(tome-paste-yanks-as-emacs-does
 ("paste to blue bomb" ("paste to blue bomb" :action "paste" :position "to" :captures (("paste" "paste" . "paste") ("position" "position" . "to") ("target" "target" ("span" ("primitive" ("color" . "blue") ("hat" ("hatletter" . "bomb")))))) :meanings ((action . "paste") (fields (position . "position")) (targets "target")))))
(tome-phones-swaps-each-homophone
 ("phones line" ("phones line" :action "phones" :captures (("action" "action" . "phones") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("kind" ("scope" . "line")))))))) :meanings ((action . "phones") (targets "target"))))
 ("phones line" ("phones line" :action "phones" :captures (("action" "action" . "phones") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("kind" ("scope" . "line")))))))) :meanings ((action . "phones") (targets "target"))))
 ("phones line" ("phones line" :action "phones" :captures (("action" "action" . "phones") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("kind" ("scope" . "line")))))))) :meanings ((action . "phones") (targets "target")))))
(tome-phrases-during-a-command-run-at-once-in-order
 ("chuck air" ("chuck air" :action "chuck" :captures (("action" "action" . "chuck") ("target" "target" ("span" ("primitive" ("hat" ("hatletter" . "air")))))) :meanings ((action . "chuck") (targets "target"))))
 ("chuck gust" ("chuck gust" :action "chuck" :captures (("action" "action" . "chuck") ("target" "target" ("span" ("primitive" ("hat" ("hatletter" . "gust")))))) :meanings ((action . "chuck") (targets "target")))))
(tome-phrases-that-are-not-commands-run-no-command
 ("hello there")
 ("chuck air" ("chuck air" :action "chuck" :captures (("action" "action" . "chuck") ("target" "target" ("span" ("primitive" ("hat" ("hatletter" . "air")))))) :meanings ((action . "chuck") (targets "target")))))
(tome-phrases-under-a-transient-map-run-at-once
 ("chuck air" ("chuck air" :action "chuck" :captures (("action" "action" . "chuck") ("target" "target" ("span" ("primitive" ("hat" ("hatletter" . "air")))))) :meanings ((action . "chuck") (targets "target")))))
(tome-place-sets-where-instances-are-found
 ("place round blue bomb" ("place round blue bomb" :action "place" :captures (("action" "action" . "place") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("kind" ("scope" . "round")))) ("color" . "blue") ("hat" ("hatletter" . "bomb")))))) :meanings ((action . "place") (targets "target"))))
 ("take every instance air" ("take every instance air" :action "take" :captures (("action" "action" . "take") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("every" . "every") ("kind" ("scope" . "instance")))) ("hat" ("hatletter" . "air")))))) :meanings ((action . "take") (targets "target"))))
 ("take every instance air" ("take every instance air" :action "take" :captures (("action" "action" . "take") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("every" . "every") ("kind" ("scope" . "instance")))) ("hat" ("hatletter" . "air")))))) :meanings ((action . "take") (targets "target"))))
 ("place blue bomb" ("place blue bomb" :action "place" :captures (("action" "action" . "place") ("target" "target" ("span" ("primitive" ("color" . "blue") ("hat" ("hatletter" . "bomb")))))) :meanings ((action . "place") (targets "target"))))
 ("take next instance air" ("take next instance air" :action "take" :captures (("action" "action" . "take") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("relative" . "next") ("kind" ("scope" . "instance")))) ("hat" ("hatletter" . "air")))))) :meanings ((action . "take") (targets "target"))))
 ("take next instance air" ("take next instance air" :action "take" :captures (("action" "action" . "take") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("relative" . "next") ("kind" ("scope" . "instance")))) ("hat" ("hatletter" . "air")))))) :meanings ((action . "take") (targets "target")))))
(tome-pour-and-drink-start-a-new-instance-of-the-scope
 ("pour arg blue air" ("pour arg blue air" :action "pour" :captures (("action" "action" . "pour") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("kind" ("codescope" . "arg")))) ("color" . "blue") ("hat" ("hatletter" . "air")))))) :meanings ((action . "pour") (targets "target"))))
 ("drink arg blue air" ("drink arg blue air" :action "drink" :captures (("action" "action" . "drink") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("kind" ("codescope" . "arg")))) ("color" . "blue") ("hat" ("hatletter" . "air")))))) :meanings ((action . "drink") (targets "target"))))
 ("pour arg blue air" ("pour arg blue air" :action "pour" :captures (("action" "action" . "pour") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("kind" ("codescope" . "arg")))) ("color" . "blue") ("hat" ("hatletter" . "air")))))) :meanings ((action . "pour") (targets "target"))))
 ("pour arg blue air" ("pour arg blue air" :action "pour" :captures (("action" "action" . "pour") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("kind" ("codescope" . "arg")))) ("color" . "blue") ("hat" ("hatletter" . "air")))))) :meanings ((action . "pour") (targets "target"))))
 ("drink arg blue bomb" ("drink arg blue bomb" :action "drink" :captures (("action" "action" . "drink") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("kind" ("codescope" . "arg")))) ("color" . "blue") ("hat" ("hatletter" . "bomb")))))) :meanings ((action . "drink") (targets "target"))))
 ("pour arg blue bomb" ("pour arg blue bomb" :action "pour" :captures (("action" "action" . "pour") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("kind" ("codescope" . "arg")))) ("color" . "blue") ("hat" ("hatletter" . "bomb")))))) :meanings ((action . "pour") (targets "target"))))
 ("pour item blue bomb" ("pour item blue bomb" :action "pour" :captures (("action" "action" . "pour") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("kind" ("codescope" . "item")))) ("color" . "blue") ("hat" ("hatletter" . "bomb")))))) :meanings ((action . "pour") (targets "target"))))
 ("pour item blue air" ("pour item blue air" :action "pour" :captures (("action" "action" . "pour") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("kind" ("codescope" . "item")))) ("color" . "blue") ("hat" ("hatletter" . "air")))))) :meanings ((action . "pour") (targets "target"))))
 ("pour funk blue air" ("pour funk blue air" :action "pour" :captures (("action" "action" . "pour") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("kind" ("codescope" . "funk")))) ("color" . "blue") ("hat" ("hatletter" . "air")))))) :meanings ((action . "pour") (targets "target"))))
 ("pour funk blue air" ("pour funk blue air" :action "pour" :captures (("action" "action" . "pour") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("kind" ("codescope" . "funk")))) ("color" . "blue") ("hat" ("hatletter" . "air")))))) :meanings ((action . "pour") (targets "target"))))
 ("pour token blue fine" ("pour token blue fine" :action "pour" :captures (("action" "action" . "pour") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("kind" ("scope" . "token")))) ("color" . "blue") ("hat" ("hatletter" . "fine")))))) :meanings ((action . "pour") (targets "target"))))
 ("drink token blue bomb" ("drink token blue bomb" :action "drink" :captures (("action" "action" . "drink") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("kind" ("scope" . "token")))) ("color" . "blue") ("hat" ("hatletter" . "bomb")))))) :meanings ((action . "drink") (targets "target"))))
 ("pour blue air" ("pour blue air" :action "pour" :captures (("action" "action" . "pour") ("target" "target" ("span" ("primitive" ("color" . "blue") ("hat" ("hatletter" . "air")))))) :meanings ((action . "pour") (targets "target"))))
 ("pour line blue air" ("pour line blue air" :action "pour" :captures (("action" "action" . "pour") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("kind" ("scope" . "line")))) ("color" . "blue") ("hat" ("hatletter" . "air")))))) :meanings ((action . "pour") (targets "target")))))
(tome-pour-arg-in-a-lisp-code-block
 ("pour arg blue air" ("pour arg blue air" :action "pour" :captures (("action" "action" . "pour") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("kind" ("codescope" . "arg")))) ("color" . "blue") ("hat" ("hatletter" . "air")))))) :meanings ((action . "pour") (targets "target")))))
(tome-pour-arg-in-lisp-separates-with-a-space-or-a-line
 ("pour arg blue air" ("pour arg blue air" :action "pour" :captures (("action" "action" . "pour") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("kind" ("codescope" . "arg")))) ("color" . "blue") ("hat" ("hatletter" . "air")))))) :meanings ((action . "pour") (targets "target"))))
 ("pour arg blue air" ("pour arg blue air" :action "pour" :captures (("action" "action" . "pour") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("kind" ("codescope" . "arg")))) ("color" . "blue") ("hat" ("hatletter" . "air")))))) :meanings ((action . "pour") (targets "target")))))
(tome-pour-arg-is-one-undo-step
 ("pour arg blue air" ("pour arg blue air" :action "pour" :captures (("action" "action" . "pour") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("kind" ("codescope" . "arg")))) ("color" . "blue") ("hat" ("hatletter" . "air")))))) :meanings ((action . "pour") (targets "target"))))
 ("say b" ("say b" :command "dictate" :formatter "say" :text "b" :captures (("formatter" "formatter" . "say") ("text" "text" . "b")) :meanings ((command . "dictate") (fields (formatter . "formatter") (text . "text")))))
 ("scratch that" ("scratch that" :command "scratch that" :captures nil :meanings ((command . "scratch that"))))
 ("scratch that" ("scratch that" :command "scratch that" :captures nil :meanings ((command . "scratch that")))))
(tome-pour-block-adds-a-paragraph
 ("pour block blue ox" ("pour block blue ox" :action "pour" :captures (("action" "action" . "pour") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("kind" ("scope" . "block")))) ("color" . "blue") ("hat" ("hatletter" . "ox")))))) :meanings ((action . "pour") (targets "target")))))
(tome-pour-follows-each-target-s-scope
 ("pour arg blue air and line blue cap" ("pour arg blue air and line blue cap" :action "pour" :captures (("action" "action" . "pour") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("kind" ("codescope" . "arg")))) ("color" . "blue") ("hat" ("hatletter" . "air")))) ("span" ("primitive" ("chain" ("mod" ("kind" ("scope" . "line")))) ("color" . "blue") ("hat" ("hatletter" . "cap")))))) :meanings ((action . "pour") (targets "target")))))
(tome-prefix-gives-the-next-command-its-argument
 ("prefix" ("prefix" :command "prefix" :captures nil :meanings ((command . "prefix"))))
 ("prefix three" ("prefix three" :command "prefix" :count 3 :captures (("small" "small" . 3)) :meanings ((command . "prefix") (fields (count . "small"))))))
(tome-problem-is-the-diagnostic-on-the-line
 ("chuck problem" ("chuck problem" :action "chuck" :captures (("action" "action" . "chuck") ("target" "target" ("span" ("primitive" ("mark" . "problem"))))) :meanings ((action . "chuck") (targets "target"))))
 ("chuck problem" ("chuck problem" :action "chuck" :captures (("action" "action" . "chuck") ("target" "target" ("span" ("primitive" ("mark" . "problem"))))) :meanings ((action . "chuck") (targets "target")))))
(tome-prose-paragraphs-keep-their-own-indentation
 ("bring block blue trap after block blue ox" ("bring block blue trap after block blue ox" :action "bring" :position "after" :captures (("transfer" "transfer" . "bring") ("target_1" "target" ("span" ("primitive" ("chain" ("mod" ("kind" ("scope" . "block")))) ("color" . "blue") ("hat" ("hatletter" . "trap"))))) ("position" "position" . "after") ("target_2" "target" ("span" ("primitive" ("chain" ("mod" ("kind" ("scope" . "block")))) ("color" . "blue") ("hat" ("hatletter" . "ox")))))) :meanings ((action . "bring") (fields (position . "position")) (targets "target_1" "target_2"))))
 ("pour block blue ox" ("pour block blue ox" :action "pour" :captures (("action" "action" . "pour") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("kind" ("scope" . "block")))) ("color" . "blue") ("hat" ("hatletter" . "ox")))))) :meanings ((action . "pour") (targets "target")))))
(tome-prose-scopes-work-outside-code
 ("take char" ("take char" :action "take" :captures (("action" "action" . "take") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("kind" ("scope" . "char")))))))) :meanings ((action . "take") (targets "target"))))
 ("take sub" ("take sub" :action "take" :captures (("action" "action" . "take") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("kind" ("scope" . "sub")))))))) :meanings ((action . "take") (targets "target"))))
 ("take token" ("take token" :action "take" :captures (("action" "action" . "take") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("kind" ("scope" . "token")))))))) :meanings ((action . "take") (targets "target"))))
 ("take sentence" ("take sentence" :action "take" :captures (("action" "action" . "take") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("kind" ("scope" . "sentence")))))))) :meanings ((action . "take") (targets "target"))))
 ("take file" ("take file" :action "take" :captures (("action" "action" . "take") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("kind" ("scope" . "file")))))))) :meanings ((action . "take") (targets "target")))))
(tome-provides-phony-stdlib-interfaces
 ("monogram bomb" ("monogram bomb" :phony t :rule tome-test-spell :words "monogram bomb"))
 ("rank twelfth" ("rank twelfth" :phony t :rule tome-test-rank :words "rank twelfth")))
(tome-range-end-takes-the-start-scope
 ("chuck line air past blue bomb" ("chuck line air past blue bomb" :action "chuck" :captures (("action" "action" . "chuck") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("kind" ("scope" . "line")))) ("hat" ("hatletter" . "air"))) ("connective" ("range" . "past")) ("primitive" ("color" . "blue") ("hat" ("hatletter" . "bomb")))))) :meanings ((action . "chuck") (targets "target")))))
(tome-ranges-and-line-ends
 ("chuck air past blue bomb" ("chuck air past blue bomb" :action "chuck" :captures (("action" "action" . "chuck") ("target" "target" ("span" ("primitive" ("hat" ("hatletter" . "air"))) ("connective" ("range" . "past")) ("primitive" ("color" . "blue") ("hat" ("hatletter" . "bomb")))))) :meanings ((action . "chuck") (targets "target"))))
 ("chuck tail blue bomb" ("chuck tail blue bomb" :action "chuck" :captures (("action" "action" . "chuck") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("modifier" . "tail"))) ("color" . "blue") ("hat" ("hatletter" . "bomb")))))) :meanings ((action . "chuck") (targets "target"))))
 ("bring air past blue bomb after gust" ("bring air past blue bomb after gust" :action "bring" :position "after" :captures (("transfer" "transfer" . "bring") ("target_1" "target" ("span" ("primitive" ("hat" ("hatletter" . "air"))) ("connective" ("range" . "past")) ("primitive" ("color" . "blue") ("hat" ("hatletter" . "bomb"))))) ("position" "position" . "after") ("target_2" "target" ("span" ("primitive" ("hat" ("hatletter" . "gust")))))) :meanings ((action . "bring") (fields (position . "position")) (targets "target_1" "target_2")))))
(tome-ranges-stay-in-one-buffer
 ("chuck air past blue bomb" ("chuck air past blue bomb" :action "chuck" :captures (("action" "action" . "chuck") ("target" "target" ("span" ("primitive" ("hat" ("hatletter" . "air"))) ("connective" ("range" . "past")) ("primitive" ("color" . "blue") ("hat" ("hatletter" . "bomb")))))) :meanings ((action . "chuck") (targets "target")))))
(tome-rectangle-kill-cuts-the-selected-columns
 ("rectangle kill" ("rectangle kill" :command "rectangle kill" :captures (("rowcommand" "rowcommand" . "rectangle kill")) :meanings ((command . "rectangle kill")))))
(tome-redo-that-undoes-scratch-that
 ("chuck blue bomb" ("chuck blue bomb" :action "chuck" :captures (("action" "action" . "chuck") ("target" "target" ("span" ("primitive" ("color" . "blue") ("hat" ("hatletter" . "bomb")))))) :meanings ((action . "chuck") (targets "target"))))
 ("scratch that" ("scratch that" :command "scratch that" :captures nil :meanings ((command . "scratch that"))))
 ("redo that" ("redo that" :command "redo that" :captures nil :meanings ((command . "redo that"))))
 ("scratch that" ("scratch that" :command "scratch that" :captures nil :meanings ((command . "scratch that"))))
 ("chuck air" ("chuck air" :action "chuck" :captures (("action" "action" . "chuck") ("target" "target" ("span" ("primitive" ("hat" ("hatletter" . "air")))))) :meanings ((action . "chuck") (targets "target"))))
 ("redo that" ("redo that" :command "redo that" :captures nil :meanings ((command . "redo that")))))
(tome-registers-hold-text-by-letter
 ("bring blue bomb to register cap" ("bring blue bomb to register cap" :action "bring" :position "to" :captures (("transfer" "transfer" . "bring") ("target_1" "target" ("span" ("primitive" ("color" . "blue") ("hat" ("hatletter" . "bomb"))))) ("position" "position" . "to") ("target_2" "target" ("span" ("primitive" ("register" . "register") ("letter" . "c"))))) :meanings ((action . "bring") (fields (position . "position")) (targets "target_1" "target_2"))))
 ("bring register cap after air" ("bring register cap after air" :action "bring" :position "after" :captures (("transfer" "transfer" . "bring") ("target_1" "target" ("span" ("primitive" ("register" . "register") ("letter" . "c")))) ("position" "position" . "after") ("target_2" "target" ("span" ("primitive" ("hat" ("hatletter" . "air")))))) :meanings ((action . "bring") (fields (position . "position")) (targets "target_1" "target_2"))))
 ("bring register drum after air" ("bring register drum after air" :action "bring" :position "after" :captures (("transfer" "transfer" . "bring") ("target_1" "target" ("span" ("primitive" ("register" . "register") ("letter" . "d")))) ("position" "position" . "after") ("target_2" "target" ("span" ("primitive" ("hat" ("hatletter" . "air")))))) :meanings ((action . "bring") (fields (position . "position")) (targets "target_1" "target_2")))))
(tome-relative-scopes
 ("take next token" ("take next token" :action "take" :captures (("action" "action" . "take") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("relative" . "next") ("kind" ("scope" . "token")))))))) :meanings ((action . "take") (targets "target"))))
 ("take previous token blue bomb" ("take previous token blue bomb" :action "take" :captures (("action" "action" . "take") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("relative" . "previous") ("kind" ("scope" . "token")))) ("color" . "blue") ("hat" ("hatletter" . "bomb")))))) :meanings ((action . "take") (targets "target"))))
 ("take third previous token blue bomb" ("take third previous token blue bomb" :action "take" :captures (("action" "action" . "take") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("ordinal" . 3) ("relative" . "previous") ("kind" ("scope" . "token")))) ("color" . "blue") ("hat" ("hatletter" . "bomb")))))) :meanings ((action . "take") (targets "target"))))
 ("take next line air" ("take next line air" :action "take" :captures (("action" "action" . "take") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("relative" . "next") ("kind" ("scope" . "line")))) ("hat" ("hatletter" . "air")))))) :meanings ((action . "take") (targets "target"))))
 ("take next block" ("take next block" :action "take" :captures (("action" "action" . "take") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("relative" . "next") ("kind" ("scope" . "block")))))))) :meanings ((action . "take") (targets "target")))))
(tome-repack-keeps-an-escaped-backslash
 ("round repack air" ("round repack air" :action "repack" :name "round" :captures (("pair" "pair" . "round") ("wrap" "wrap" . "repack") ("target" "target" ("span" ("primitive" ("hat" ("hatletter" . "air")))))) :meanings ((action . "repack") (fields (name . "pair")) (targets "target")))))
(tome-repack-knows-string-delimiters
 ("round repack air" ("round repack air" :action "repack" :name "round" :captures (("pair" "pair" . "round") ("wrap" "wrap" . "repack") ("target" "target" ("span" ("primitive" ("hat" ("hatletter" . "air")))))) :meanings ((action . "repack") (fields (name . "pair")) (targets "target"))))
 ("box repack blue bomb" ("box repack blue bomb" :action "repack" :name "box" :captures (("pair" "pair" . "box") ("wrap" "wrap" . "repack") ("target" "target" ("span" ("primitive" ("color" . "blue") ("hat" ("hatletter" . "bomb")))))) :meanings ((action . "repack") (fields (name . "pair")) (targets "target")))))
(tome-repack-swaps-the-delimiters-around-the-target
 ("box repack air" ("box repack air" :action "repack" :name "box" :captures (("pair" "pair" . "box") ("wrap" "wrap" . "repack") ("target" "target" ("span" ("primitive" ("hat" ("hatletter" . "air")))))) :meanings ((action . "repack") (fields (name . "pair")) (targets "target"))))
 ("curly repack box blue bomb" ("curly repack box blue bomb" :action "repack" :name "curly" :captures (("pair" "pair" . "curly") ("wrap" "wrap" . "repack") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("kind" ("scope" . "box")))) ("color" . "blue") ("hat" ("hatletter" . "bomb")))))) :meanings ((action . "repack") (fields (name . "pair")) (targets "target")))))
(tome-repack-takes-each-item-of-a-list
 ("curly repack air and blue bomb" ("curly repack air and blue bomb" :action "repack" :name "curly" :captures (("pair" "pair" . "curly") ("wrap" "wrap" . "repack") ("target" "target" ("span" ("primitive" ("hat" ("hatletter" . "air")))) ("span" ("primitive" ("color" . "blue") ("hat" ("hatletter" . "bomb")))))) :meanings ((action . "repack") (fields (name . "pair")) (targets "target")))))
(tome-replace-asks-for-what-replaces-the-dictated-text
 ("replace one" ("replace one" :command "replace" :text "one" :captures (("lookup" "lookup" . "replace") ("text" "text" . "one")) :meanings ((command . "replace") (fields (text . "text"))))))
(tome-reverse-swaps-the-texts-of-targets
 ("reverse air and blue bomb" ("reverse air and blue bomb" :action "reverse" :captures (("action" "action" . "reverse") ("target" "target" ("span" ("primitive" ("hat" ("hatletter" . "air")))) ("span" ("primitive" ("color" . "blue") ("hat" ("hatletter" . "bomb")))))) :meanings ((action . "reverse") (targets "target")))))
(tome-run-fills-m-x-and-go-ahead-runs-it
 ("run tome test ping" ("run tome test ping" :command "run" :name "tome test ping" :captures (("emacs" "emacs" . "tome test ping")) :meanings ((command . "run") (fields (name . "emacs")))))
 ("go ahead" ("go ahead" :command "go ahead" :captures nil :meanings ((command . "go ahead")))))
(tome-run-only-knows-commands-with-plain-word-names
 ("run tome test ping v")
 ("run tome test internal")
 ("run tome test ping" ("run tome test ping" :command "run" :name "tome test ping" :captures (("emacs" "emacs" . "tome test ping")) :meanings ((command . "run") (fields (name . "emacs"))))))
(tome-run-refuses-inside-a-prompt
 ("run tome test ping" ("run tome test ping" :command "run" :name "tome test ping" :captures (("emacs" "emacs" . "tome test ping")) :meanings ((command . "run") (fields (name . "emacs")))))
 ("run tome test ping" ("run tome test ping" :command "run" :name "tome test ping" :captures (("emacs" "emacs" . "tome test ping")) :meanings ((command . "run") (fields (name . "emacs")))))
 ("cancel" ("cancel" :command "cancel" :captures nil :meanings ((command . "cancel")))))
(tome-run-says-capitalized-names-in-lower-case
 ("run tome test shout" ("run tome test shout" :command "run" :name "tome test shout" :captures (("emacs" "emacs" . "tome test shout")) :meanings ((command . "run") (fields (name . "emacs"))))))
(tome-run-uses-spellings
 ("run tome test bell" ("run tome test bell" :command "run" :name "tome test bell" :captures (("emacs" "emacs" . "tome test bell")) :meanings ((command . "run") (fields (name . "emacs"))))))
(tome-run-waits-for-confirmation
 ("run tome test ping" ("run tome test ping" :command "run" :name "tome test ping" :captures (("emacs" "emacs" . "tome test ping")) :meanings ((command . "run") (fields (name . "emacs"))))))
(tome-say-commands-run-from-m-x
 ("spell air" ("spell air" :command "spell" :text (("letter" . "a")) :captures (("letters" "letters" ("letter" . "a"))) :meanings ((command . "spell") (fields (text . "letters"))))))
(tome-saying-seek-again-moves-on
 ("front seek total" ("front seek total" :action "front" :captures (("action" "action" . "front") ("found" "found" ("search" . "seek")) ("text" "text" . "total")) :meanings ((action . "front") (targets "found"))))
 ("front seek total" ("front seek total" :action "front" :captures (("action" "action" . "front") ("found" "found" ("search" . "seek")) ("text" "text" . "total")) :meanings ((action . "front") (targets "found"))))
 ("take seek back total" ("take seek back total" :action "take" :captures (("action" "action" . "take") ("found" "found" ("searchback" . "seek back")) ("text" "text" . "total")) :meanings ((action . "take") (targets "found"))))
 ("take seek back total" ("take seek back total" :action "take" :captures (("action" "action" . "take") ("found" "found" ("searchback" . "seek back")) ("text" "text" . "total")) :meanings ((action . "take") (targets "found")))))
(tome-scope-alone-means-around-point
 ("chuck line" ("chuck line" :action "chuck" :captures (("action" "action" . "chuck") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("kind" ("scope" . "line")))))))) :meanings ((action . "chuck") (targets "target"))))
 ("take funk this" ("take funk this" :action "take" :captures (("action" "action" . "take") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("kind" ("codescope" . "funk")))) ("mark" . "this"))))) :meanings ((action . "take") (targets "target")))))
(tome-scope-arg-without-tree-sitter-uses-sexp
 ("bring arg bomb" ("bring arg bomb" :action "bring" :captures (("transfer" "transfer" . "bring") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("kind" ("codescope" . "arg")))) ("hat" ("hatletter" . "bomb")))))) :meanings ((action . "bring") (targets "target")))))
(tome-scope-chuck-first-arg-takes-its-comma
 ("take arg blue air" ("take arg blue air" :action "take" :captures (("action" "action" . "take") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("kind" ("codescope" . "arg")))) ("color" . "blue") ("hat" ("hatletter" . "air")))))) :meanings ((action . "take") (targets "target"))))
 ("chuck arg blue air" ("chuck arg blue air" :action "chuck" :captures (("action" "action" . "chuck") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("kind" ("codescope" . "arg")))) ("color" . "blue") ("hat" ("hatletter" . "air")))))) :meanings ((action . "chuck") (targets "target")))))
(tome-scope-funk-with-tree-sitter
 ("chuck arg green bomb" ("chuck arg green bomb" :action "chuck" :captures (("action" "action" . "chuck") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("kind" ("codescope" . "arg")))) ("color" . "green") ("hat" ("hatletter" . "bomb")))))) :meanings ((action . "chuck") (targets "target"))))
 ("chuck funk blue ram" ("chuck funk blue ram" :action "chuck" :captures (("action" "action" . "chuck") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("kind" ("codescope" . "funk")))) ("color" . "blue") ("hat" ("hatletter" . "ram")))))) :meanings ((action . "chuck") (targets "target")))))
(tome-scope-funk-without-tree-sitter-uses-defun
 ("chuck funk blue lamp" ("chuck funk blue lamp" :action "chuck" :captures (("action" "action" . "chuck") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("kind" ("codescope" . "funk")))) ("color" . "blue") ("hat" ("hatletter" . "lamp")))))) :meanings ((action . "chuck") (targets "target")))))
(tome-scope-is-one-undo-step-for-nope
 ("chuck funk blue lamp" ("chuck funk blue lamp" :action "chuck" :captures (("action" "action" . "chuck") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("kind" ("codescope" . "funk")))) ("color" . "blue") ("hat" ("hatletter" . "lamp")))))) :meanings ((action . "chuck") (targets "target"))))
 ("scratch that" ("scratch that" :command "scratch that" :captures nil :meanings ((command . "scratch that")))))
(tome-scope-line-selects-the-line
 ("take line pink lamp" ("take line pink lamp" :action "take" :captures (("action" "action" . "take") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("kind" ("scope" . "line")))) ("color" . "pink") ("hat" ("hatletter" . "lamp")))))) :meanings ((action . "take") (targets "target")))))
(tome-scope-node-types-apply-to-take-and-every
 ("take name blue fine" ("take name blue fine" :action "take" :captures (("action" "action" . "take") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("kind" ("codescope" . "name")))) ("color" . "blue") ("hat" ("hatletter" . "fine")))))) :meanings ((action . "take") (targets "target"))))
 ("take every arg green crunch" ("take every arg green crunch" :action "take" :captures (("action" "action" . "take") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("every" . "every") ("kind" ("codescope" . "arg")))) ("color" . "green") ("hat" ("hatletter" . "crunch")))))) :meanings ((action . "take") (targets "target")))))
(tome-scope-node-types-per-language
 ("take every unit" ("take every unit" :action "take" :captures (("action" "action" . "take") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("every" . "every") ("kind" ("codescope" . "unit")))))))) :meanings ((action . "take") (targets "target"))))
 ("take class blue ram" ("take class blue ram" :action "take" :captures (("action" "action" . "take") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("kind" ("codescope" . "class")))) ("color" . "blue") ("hat" ("hatletter" . "ram")))))) :meanings ((action . "take") (targets "target"))))
 ("take every funk" ("take every funk" :action "take" :captures (("action" "action" . "take") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("every" . "every") ("kind" ("codescope" . "funk")))))))) :meanings ((action . "take") (targets "target")))))
(tome-scope-statement-with-tree-sitter
 ("chuck statement blue air" ("chuck statement blue air" :action "chuck" :captures (("action" "action" . "chuck") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("kind" ("codescope" . "statement")))) ("color" . "blue") ("hat" ("hatletter" . "air")))))) :meanings ((action . "chuck") (targets "target")))))
(tome-scope-statement-without-tree-sitter-uses-the-line
 ("take statement pink lamp" ("take statement pink lamp" :action "take" :captures (("action" "action" . "take") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("kind" ("codescope" . "statement")))) ("color" . "pink") ("hat" ("hatletter" . "lamp")))))) :meanings ((action . "take") (targets "target")))))
(tome-scopes-are-not-in-the-default-vocabulary
 ("chuck funk blue lamp"))
(tome-scopes-inside-a-list-command
 ("chuck air and round and blue bomb" ("chuck air and round and blue bomb" :action "chuck" :captures (("action" "action" . "chuck") ("target" "target" ("span" ("primitive" ("hat" ("hatletter" . "air")))) ("span" ("primitive" ("chain" ("mod" ("kind" ("scope" . "round")))))) ("span" ("primitive" ("color" . "blue") ("hat" ("hatletter" . "bomb")))))) :meanings ((action . "chuck") (targets "target")))))
(tome-scopes-work-in-programming-modes-by-default
 ("chuck funk blue lamp" ("chuck funk blue lamp" :action "chuck" :captures (("action" "action" . "chuck") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("kind" ("codescope" . "funk")))) ("color" . "blue") ("hat" ("hatletter" . "lamp")))))) :meanings ((action . "chuck") (targets "target")))))
(tome-scout-searches-for-the-target-text
 ("scout blue bomb" ("scout blue bomb" :action "scout" :captures (("action" "action" . "scout") ("target" "target" ("span" ("primitive" ("color" . "blue") ("hat" ("hatletter" . "bomb")))))) :meanings ((action . "scout") (targets "target")))))
(tome-scratch-in-a-user-commands-prompt-undoes-the-prompts-command
 ("chuck air" ("chuck air" :action "chuck" :captures (("action" "action" . "chuck") ("target" "target" ("span" ("primitive" ("hat" ("hatletter" . "air")))))) :meanings ((action . "chuck") (targets "target"))))
 ("ask me" ("ask me" :phony t :rule tome-test-ask :words "ask me"))
 ("say beta" ("say beta" :command "dictate" :formatter "say" :text "beta" :captures (("formatter" "formatter" . "say") ("text" "text" . "beta")) :meanings ((command . "dictate") (fields (formatter . "formatter") (text . "text")))))
 ("scratch that" ("scratch that" :command "scratch that" :captures nil :meanings ((command . "scratch that")))))
(tome-scratch-that-undoes-a-command-while-a-region-is-active
 ("chuck air" ("chuck air" :action "chuck" :captures (("action" "action" . "chuck") ("target" "target" ("span" ("primitive" ("hat" ("hatletter" . "air")))))) :meanings ((action . "chuck") (targets "target"))))
 ("take gust" ("take gust" :action "take" :captures (("action" "action" . "take") ("target" "target" ("span" ("primitive" ("hat" ("hatletter" . "gust")))))) :meanings ((action . "take") (targets "target"))))
 ("scratch that" ("scratch that" :command "scratch that" :captures nil :meanings ((command . "scratch that")))))
(tome-scratch-that-undoes-change-and-restores-point
 ("change gust" ("change gust" :action "change" :captures (("action" "action" . "change") ("target" "target" ("span" ("primitive" ("hat" ("hatletter" . "gust")))))) :meanings ((action . "change") (targets "target"))))
 ("scratch that" ("scratch that" :command "scratch that" :captures nil :meanings ((command . "scratch that")))))
(tome-scroll-moves-the-window-and-refuses-at-the-top
 ("scroll up" ("scroll up" :command "scroll up" :captures nil :meanings ((command . "scroll up"))))
 ("scroll down three" ("scroll down three" :command "scroll down" :count 3 :captures (("small" "small" . 3)) :meanings ((command . "scroll down") (fields (count . "small"))))))
(tome-search-finds-dictated-text-and-again
 ("find two" ("find two" :command "find" :text "two" :captures (("lookup" "lookup" . "find") ("text" "text" . "two")) :meanings ((command . "find") (fields (text . "text")))))
 ("find next" ("find next" :command "find next" :captures (("rowcommand" "rowcommand" . "find next")) :meanings ((command . "find next"))))
 ("find next" ("find next" :command "find next" :captures (("rowcommand" "rowcommand" . "find next")) :meanings ((command . "find next"))))
 ("find back one" ("find back one" :command "find back" :text "one" :captures (("lookup" "lookup" . "find back") ("text" "text" . "one")) :meanings ((command . "find back") (fields (text . "text")))))
 ("find last" ("find last" :command "find last" :captures (("rowcommand" "rowcommand" . "find last")) :meanings ((command . "find last")))))
(tome-seek-back-targets-the-match-before-the-cursor
 ("chuck seek back alpha" ("chuck seek back alpha" :action "chuck" :captures (("action" "action" . "chuck") ("found" "found" ("searchback" . "seek back")) ("text" "text" . "alpha")) :meanings ((action . "chuck") (targets "found"))))
 ("bring seek back gamma" ("bring seek back gamma" :action "bring" :captures (("transfer" "transfer" . "bring") ("found" "found" ("searchback" . "seek back")) ("text" "text" . "gamma")) :meanings ((action . "bring") (targets "found")))))
(tome-seek-finds-the-match-around-the-cursor
 ("take seek total" ("take seek total" :action "take" :captures (("action" "action" . "take") ("found" "found" ("search" . "seek")) ("text" "text" . "total")) :meanings ((action . "take") (targets "found"))))
 ("take seek back total" ("take seek back total" :action "take" :captures (("action" "action" . "take") ("found" "found" ("searchback" . "seek back")) ("text" "text" . "total")) :meanings ((action . "take") (targets "found")))))
(tome-seek-matches-whole-words
 ("chuck seek total" ("chuck seek total" :action "chuck" :captures (("action" "action" . "chuck") ("found" "found" ("search" . "seek")) ("text" "text" . "total")) :meanings ((action . "chuck") (targets "found"))))
 ("chuck seek a" ("chuck seek a" :action "chuck" :captures (("action" "action" . "chuck") ("found" "found" ("search" . "seek")) ("text" "text" . "a")) :meanings ((action . "chuck") (targets "found")))))
(tome-seek-refuses-text-not-in-the-buffer
 ("chuck seek delta" ("chuck seek delta" :action "chuck" :captures (("action" "action" . "chuck") ("found" "found" ("search" . "seek")) ("text" "text" . "delta")) :meanings ((action . "chuck") (targets "found")))))
(tome-seek-targets-the-next-match-after-the-cursor
 ("take seek get user" ("take seek get user" :action "take" :captures (("action" "action" . "take") ("found" "found" ("search" . "seek")) ("text" "text" . "get user")) :meanings ((action . "take") (targets "found"))))
 ("take seek get user" ("take seek get user" :action "take" :captures (("action" "action" . "take") ("found" "found" ("search" . "seek")) ("text" "text" . "get user")) :meanings ((action . "take") (targets "found"))))
 ("take seek get user" ("take seek get user" :action "take" :captures (("action" "action" . "take") ("found" "found" ("search" . "seek")) ("text" "text" . "get user")) :meanings ((action . "take") (targets "found"))))
 ("chuck line seek back total" ("chuck line seek back total" :action "chuck" :captures (("action" "action" . "chuck") ("found" "found" ("chain" ("mod" ("kind" ("scope" . "line")))) ("searchback" . "seek back")) ("text" "text" . "total")) :meanings ((action . "chuck") (targets "found")))))
(tome-shaped-hats-are-separate-hats
 ("chuck blue fox air" ("chuck blue fox air" :action "chuck" :captures (("action" "action" . "chuck") ("target" "target" ("span" ("primitive" ("color" . "blue") ("shape" . "fox") ("hat" ("hatletter" . "air")))))) :meanings ((action . "chuck") (targets "target"))))
 ("chuck blue air" ("chuck blue air" :action "chuck" :captures (("action" "action" . "chuck") ("target" "target" ("span" ("primitive" ("color" . "blue") ("hat" ("hatletter" . "air")))))) :meanings ((action . "chuck") (targets "target")))))
(tome-short-paint-and-short-block-stop-at-the-pair
 ("take paint" ("take paint" :action "take" :captures (("action" "action" . "take") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("kind" ("scope" . "paint")))))))) :meanings ((action . "take") (targets "target"))))
 ("take short paint" ("take short paint" :action "take" :captures (("action" "action" . "take") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("kind" ("scope" . "short paint")))))))) :meanings ((action . "take") (targets "target"))))
 ("take short block" ("take short block" :action "take" :captures (("action" "action" . "take") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("kind" ("scope" . "short block")))))))) :meanings ((action . "take") (targets "target")))))
(tome-shuffle-keeps-the-lines
 ("shuffle air past line this" ("shuffle air past line this" :action "shuffle" :captures (("action" "action" . "shuffle") ("target" "target" ("span" ("primitive" ("hat" ("hatletter" . "air"))) ("connective" ("range" . "past")) ("primitive" ("chain" ("mod" ("kind" ("scope" . "line")))) ("mark" . "this"))))) :meanings ((action . "shuffle") (targets "target")))))
(tome-slice-takes-a-connective
 ("take air slice past blue bomb" ("take air slice past blue bomb" :action "take" :captures (("action" "action" . "take") ("target" "target" ("span" ("primitive" ("hat" ("hatletter" . "air"))) ("connective" ("slice" . "slice") ("range" . "past")) ("primitive" ("color" . "blue") ("hat" ("hatletter" . "bomb")))))) :meanings ((action . "take") (targets "target"))))
 ("take air slice until blue bomb" ("take air slice until blue bomb" :action "take" :captures (("action" "action" . "take") ("target" "target" ("span" ("primitive" ("hat" ("hatletter" . "air"))) ("connective" ("slice" . "slice") ("range" . "until")) ("primitive" ("color" . "blue") ("hat" ("hatletter" . "bomb")))))) :meanings ((action . "take") (targets "target"))))
 ("take air slice between blue bomb" ("take air slice between blue bomb" :action "take" :captures (("action" "action" . "take") ("target" "target" ("span" ("primitive" ("hat" ("hatletter" . "air"))) ("connective" ("slice" . "slice") ("range" . "between")) ("primitive" ("color" . "blue") ("hat" ("hatletter" . "bomb")))))) :meanings ((action . "take") (targets "target")))))
(tome-slice-takes-each-line-in-the-start-columns
 ("take air slice blue bomb" ("take air slice blue bomb" :action "take" :captures (("action" "action" . "take") ("target" "target" ("span" ("primitive" ("hat" ("hatletter" . "air"))) ("connective" ("slice" . "slice")) ("primitive" ("color" . "blue") ("hat" ("hatletter" . "bomb")))))) :meanings ((action . "take") (targets "target")))))
(tome-snip-inserts-and-wraps-a-snippet
 ("snip loop" ("snip loop" :action "snip" :snippet "loop" :captures (("snip" "snip" . "snip") ("snippet" "snippet" . "loop")) :meanings ((action . "snip") (fields (snippet . "snippet")))))
 ("scratch that" ("scratch that" :command "scratch that" :captures nil :meanings ((command . "scratch that"))))
 ("guard wrap line" ("guard wrap line" :action "wrap" :snippet "guard" :captures (("snippet" "snippet" . "guard") ("snipwrap" "snipwrap" . "wrap") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("kind" ("scope" . "line")))))))) :meanings ((action . "wrap") (fields (snippet . "snippet")) (targets "target"))))
 ("snip loop after line" ("snip loop after line" :action "snip" :position "after" :snippet "loop" :captures (("snip" "snip" . "snip") ("snippet" "snippet" . "loop") ("position" "position" . "after") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("kind" ("scope" . "line")))))))) :meanings ((action . "snip") (fields (position . "position") (snippet . "snippet")) (targets "target")))))
(tome-snip-make-takes-the-target-text
 ("snip make line" ("snip make line" :action "snip make" :captures (("action" "action" . "snip make") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("kind" ("scope" . "line")))))))) :meanings ((action . "snip make") (targets "target")))))
(tome-snippets-are-heard-only-when-the-buffer-has-them
 ("snip loop"))
(tome-source-nothing-and-clip
 ("bring air after blue bomb" ("bring air after blue bomb" :action "bring" :position "after" :captures (("transfer" "transfer" . "bring") ("target_1" "target" ("span" ("primitive" ("hat" ("hatletter" . "air"))))) ("position" "position" . "after") ("target_2" "target" ("span" ("primitive" ("color" . "blue") ("hat" ("hatletter" . "bomb")))))) :meanings ((action . "bring") (fields (position . "position")) (targets "target_1" "target_2"))))
 ("take source" ("take source" :action "take" :captures (("action" "action" . "take") ("target" "target" ("span" ("primitive" ("mark" . "source"))))) :meanings ((action . "take") (targets "target"))))
 ("take source" ("take source" :action "take" :captures (("action" "action" . "take") ("target" "target" ("span" ("primitive" ("mark" . "source"))))) :meanings ((action . "take") (targets "target"))))
 ("take nothing" ("take nothing" :action "take" :captures (("action" "action" . "take") ("target" "target" ("span" ("primitive" ("mark" . "nothing"))))) :meanings ((action . "take") (targets "target"))))
 ("bring blue bomb to clip" ("bring blue bomb to clip" :action "bring" :position "to" :captures (("transfer" "transfer" . "bring") ("target_1" "target" ("span" ("primitive" ("color" . "blue") ("hat" ("hatletter" . "bomb"))))) ("position" "position" . "to") ("target_2" "target" ("span" ("primitive" ("mark" . "clip"))))) :meanings ((action . "bring") (fields (position . "position")) (targets "target_1" "target_2"))))
 ("move air to clip" ("move air to clip" :action "move" :position "to" :captures (("transfer" "transfer" . "move") ("target_1" "target" ("span" ("primitive" ("hat" ("hatletter" . "air"))))) ("position" "position" . "to") ("target_2" "target" ("span" ("primitive" ("mark" . "clip"))))) :meanings ((action . "move") (fields (position . "position")) (targets "target_1" "target_2"))))
 ("bring clip after blue bomb" ("bring clip after blue bomb" :action "bring" :position "after" :captures (("transfer" "transfer" . "bring") ("target_1" "target" ("span" ("primitive" ("mark" . "clip")))) ("position" "position" . "after") ("target_2" "target" ("span" ("primitive" ("color" . "blue") ("hat" ("hatletter" . "bomb")))))) :meanings ((action . "bring") (fields (position . "position")) (targets "target_1" "target_2")))))
(tome-spelling-symbols-and-pairs
 ("spell air bomb" ("spell air bomb" :command "spell" :text (("letter" . "a") ("letter" . "b")) :captures (("letters" "letters" ("letter" . "a") ("letter" . "b"))) :meanings ((command . "spell") (fields (text . "letters")))))
 ("ship cap" ("ship cap" :command "ship" :text (("letter" . "c")) :captures (("letters" "letters" ("letter" . "c"))) :meanings ((command . "ship") (fields (text . "letters")))))
 ("dub arrow" ("dub arrow" :command "typed" :text "dub arrow" :captures (("typed" "typed" . "dub arrow")) :meanings ((command . "typed") (fields (text . "typed")))))
 ("round" ("round" :command "pair" :name "round" :captures (("pair" "pair" . "round")) :meanings ((command . "pair") (fields (name . "pair")))))
 ("escaped quad" ("escaped quad" :command "pair" :name "escaped quad" :captures (("pair" "pair" . "escaped quad")) :meanings ((command . "pair") (fields (name . "pair")))))
 ("scratch that" ("scratch that" :command "scratch that" :captures nil :meanings ((command . "scratch that")))))
(tome-split-clear-and-flip
 ("split flip" ("split flip" :command "split flip" :captures (("rowcommand" "rowcommand" . "split flip")) :meanings ((command . "split flip"))))
 ("split clear" ("split clear" :command "split clear" :captures (("rowcommand" "rowcommand" . "split clear")) :meanings ((command . "split clear")))))
(tome-split-commands-manage-windows
 ("split right" ("split right" :command "split right" :captures (("rowcommand" "rowcommand" . "split right")) :meanings ((command . "split right"))))
 ("go split one" ("go split one" :command "go split" :count 1 :captures (("small" "small" . 1)) :meanings ((command . "go split") (fields (count . "small")))))
 ("split next" ("split next" :command "split next" :captures (("rowcommand" "rowcommand" . "split next")) :meanings ((command . "split next"))))
 ("split down" ("split down" :command "split down" :captures (("rowcommand" "rowcommand" . "split down")) :meanings ((command . "split down"))))
 ("split solo" ("split solo" :command "split solo" :captures (("rowcommand" "rowcommand" . "split solo")) :meanings ((command . "split solo"))))
 ("go split four" ("go split four" :command "go split" :count 4 :captures (("small" "small" . 4)) :meanings ((command . "go split") (fields (count . "small"))))))
(tome-split-grow-and-shrink-resize
 ("split grow two" ("split grow two" :command "split grow" :count 2 :captures (("countcommand" "countcommand" . "split grow") ("small" "small" . 2)) :meanings ((command . "split grow") (fields (count . "small")))))
 ("split shrink" ("split shrink" :command "split shrink" :captures (("countcommand" "countcommand" . "split shrink")) :meanings ((command . "split shrink")))))
(tome-split-widen-and-narrow-resize-columns
 ("split widen two" ("split widen two" :command "split widen" :count 2 :captures (("countcommand" "countcommand" . "split widen") ("small" "small" . 2)) :meanings ((command . "split widen") (fields (count . "small")))))
 ("split narrow" ("split narrow" :command "split narrow" :captures (("countcommand" "countcommand" . "split narrow")) :meanings ((command . "split narrow")))))
(tome-start-of-and-end-of-are-positions
 ("take end of air" ("take end of air" :action "take" :captures (("action" "action" . "take") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("modifier" . "end of"))) ("hat" ("hatletter" . "air")))))) :meanings ((action . "take") (targets "target"))))
 ("bring air before start of blue bomb" ("bring air before start of blue bomb" :action "bring" :position "before" :captures (("transfer" "transfer" . "bring") ("target_1" "target" ("span" ("primitive" ("hat" ("hatletter" . "air"))))) ("position" "position" . "before") ("target_2" "target" ("span" ("primitive" ("chain" ("mod" ("modifier" . "start of"))) ("color" . "blue") ("hat" ("hatletter" . "bomb")))))) :meanings ((action . "bring") (fields (position . "position")) (targets "target_1" "target_2")))))
(tome-sub-splits-snake-and-capitals
 ("take every sub" ("take every sub" :action "take" :captures (("action" "action" . "take") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("every" . "every") ("kind" ("scope" . "sub")))))))) :meanings ((action . "take") (targets "target")))))
(tome-swap-exchanges-two-targets
 ("swap air with gust" ("swap air with gust" :action "swap" :captures (("exchange" "exchange" . "swap") ("span_1" "span" ("primitive" ("hat" ("hatletter" . "air")))) ("span_2" "span" ("primitive" ("hat" ("hatletter" . "gust"))))) :meanings ((action . "swap") (targets "span_1" "span_2")))))
(tome-switch-buffer-goes-to-an-exact-name
 ("switch buffer tome other" ("switch buffer tome other" :command "switch buffer" :text "tome other" :captures (("lookup" "lookup" . "switch buffer") ("text" "text" . "tome other")) :meanings ((command . "switch buffer") (fields (text . "text"))))))
(tome-tab-commands-manage-tabs
 ("tab open" ("tab open" :command "tab open" :captures (("rowcommand" "rowcommand" . "tab open")) :meanings ((command . "tab open"))))
 ("tab close" ("tab close" :command "tab close" :captures (("rowcommand" "rowcommand" . "tab close")) :meanings ((command . "tab close")))))
(tome-take-a-list-makes-a-cursor-for-each
 ("take air and gust" ("take air and gust" :action "take" :captures (("action" "action" . "take") ("target" "target" ("span" ("primitive" ("hat" ("hatletter" . "air")))) ("span" ("primitive" ("hat" ("hatletter" . "gust")))))) :meanings ((action . "take") (targets "target"))))
 ("chuck this" ("chuck this" :action "chuck" :captures (("action" "action" . "chuck") ("target" "target" ("span" ("primitive" ("mark" . "this"))))) :meanings ((action . "chuck") (targets "target")))))
(tome-take-in-another-window-selects-it
 ("take blue bomb" ("take blue bomb" :action "take" :captures (("action" "action" . "take") ("target" "target" ("span" ("primitive" ("color" . "blue") ("hat" ("hatletter" . "bomb")))))) :meanings ((action . "take") (targets "target")))))
(tome-take-leaves-active-region
 ("take gust" ("take gust" :action "take" :captures (("action" "action" . "take") ("target" "target" ("span" ("primitive" ("hat" ("hatletter" . "gust")))))) :meanings ((action . "take") (targets "target")))))
(tome-talon-formatters
 ("all cap hello world" ("all cap hello world" :command "dictate" :formatter "all cap" :text "hello world" :captures (("formatter" "formatter" . "all cap") ("text" "text" . "hello world")) :meanings ((command . "dictate") (fields (formatter . "formatter") (text . "text")))))
 ("dotted foo bar" ("dotted foo bar" :command "dictate" :formatter "dotted" :text "foo bar" :captures (("formatter" "formatter" . "dotted") ("text" "text" . "foo bar")) :meanings ((command . "dictate") (fields (formatter . "formatter") (text . "text")))))
 ("dub string hi there" ("dub string hi there" :command "dictate" :formatter "dub string" :text "hi there" :captures (("formatter" "formatter" . "dub string") ("text" "text" . "hi there")) :meanings ((command . "dictate") (fields (formatter . "formatter") (text . "text")))))
 ("dunder a b" ("dunder a b" :command "dictate" :formatter "dunder" :text "a b" :captures (("formatter" "formatter" . "dunder") ("text" "text" . "a b")) :meanings ((command . "dictate") (fields (formatter . "formatter") (text . "text")))))
 ("slasher a b" ("slasher a b" :command "dictate" :formatter "slasher" :text "a b" :captures (("formatter" "formatter" . "slasher") ("text" "text" . "a b")) :meanings ((command . "dictate") (fields (formatter . "formatter") (text . "text")))))
 ("proud word" ("proud word" :command "dictate" :formatter "proud" :text "word" :captures (("formatter" "formatter" . "proud") ("text" "text" . "word")) :meanings ((command . "dictate") (fields (formatter . "formatter") (text . "text"))))))
(tome-term-and-transpose-move-and-swap-balanced-expressions
 ("term right two" ("term right two" :command "term right" :count 2 :captures (("countcommand" "countcommand" . "term right") ("small" "small" . 2)) :meanings ((command . "term right") (fields (count . "small")))))
 ("transpose term" ("transpose term" :command "transpose term" :captures (("countcommand" "countcommand" . "transpose term")) :meanings ((command . "transpose term")))))
(tome-that-after-bring-is-the-copy
 ("bring blue bomb" ("bring blue bomb" :action "bring" :captures (("transfer" "transfer" . "bring") ("target" "target" ("span" ("primitive" ("color" . "blue") ("hat" ("hatletter" . "bomb")))))) :meanings ((action . "bring") (targets "target"))))
 ("take that" ("take that" :action "take" :captures (("action" "action" . "take") ("target" "target" ("span" ("primitive" ("mark" . "that"))))) :meanings ((action . "take") (targets "target")))))
(tome-that-before-any-command-fails
 ("chuck that" ("chuck that" :action "chuck" :captures (("action" "action" . "chuck") ("target" "target" ("span" ("primitive" ("mark" . "that"))))) :meanings ((action . "chuck") (targets "target")))))
(tome-that-follows-a-target-into-another-buffer
 ("clone blue bomb" ("clone blue bomb" :action "clone" :captures (("action" "action" . "clone") ("target" "target" ("span" ("primitive" ("color" . "blue") ("hat" ("hatletter" . "bomb")))))) :meanings ((action . "clone") (targets "target"))))
 ("chuck that" ("chuck that" :action "chuck" :captures (("action" "action" . "chuck") ("target" "target" ("span" ("primitive" ("mark" . "that"))))) :meanings ((action . "chuck") (targets "target")))))
(tome-that-is-every-copy-of-a-list
 ("clone air and gust" ("clone air and gust" :action "clone" :captures (("action" "action" . "clone") ("target" "target" ("span" ("primitive" ("hat" ("hatletter" . "air")))) ("span" ("primitive" ("hat" ("hatletter" . "gust")))))) :meanings ((action . "clone") (targets "target"))))
 ("chuck that" ("chuck that" :action "chuck" :captures (("action" "action" . "chuck") ("target" "target" ("span" ("primitive" ("mark" . "that"))))) :meanings ((action . "chuck") (targets "target")))))
(tome-that-is-the-copy-a-bring-made
 ("bring air after gust" ("bring air after gust" :action "bring" :position "after" :captures (("transfer" "transfer" . "bring") ("target_1" "target" ("span" ("primitive" ("hat" ("hatletter" . "air"))))) ("position" "position" . "after") ("target_2" "target" ("span" ("primitive" ("hat" ("hatletter" . "gust")))))) :meanings ((action . "bring") (fields (position . "position")) (targets "target_1" "target_2"))))
 ("chuck that" ("chuck that" :action "chuck" :captures (("action" "action" . "chuck") ("target" "target" ("span" ("primitive" ("mark" . "that"))))) :meanings ((action . "chuck") (targets "target")))))
(tome-that-is-the-last-target
 ("post blue bomb" ("post blue bomb" :action "post" :captures (("action" "action" . "post") ("target" "target" ("span" ("primitive" ("color" . "blue") ("hat" ("hatletter" . "bomb")))))) :meanings ((action . "post") (targets "target"))))
 ("chuck that" ("chuck that" :action "chuck" :captures (("action" "action" . "chuck") ("target" "target" ("span" ("primitive" ("mark" . "that"))))) :meanings ((action . "chuck") (targets "target")))))
(tome-this-between-words-is-only-a-position
 ("take this" ("take this" :action "take" :captures (("action" "action" . "take") ("target" "target" ("span" ("primitive" ("mark" . "this"))))) :meanings ((action . "take") (targets "target"))))
 ("chuck this" ("chuck this" :action "chuck" :captures (("action" "action" . "chuck") ("target" "target" ("span" ("primitive" ("mark" . "this"))))) :meanings ((action . "chuck") (targets "target"))))
 ("change this" ("change this" :action "change" :captures (("action" "action" . "change") ("target" "target" ("span" ("primitive" ("mark" . "this"))))) :meanings ((action . "change") (targets "target")))))
(tome-this-is-the-selection
 ("change this" ("change this" :action "change" :captures (("action" "action" . "change") ("target" "target" ("span" ("primitive" ("mark" . "this"))))) :meanings ((action . "change") (targets "target")))))
(tome-this-is-the-word-at-point
 ("chuck this" ("chuck this" :action "chuck" :captures (("action" "action" . "chuck") ("target" "target" ("span" ("primitive" ("mark" . "this"))))) :meanings ((action . "chuck") (targets "target"))))
 ("take this" ("take this" :action "take" :captures (("action" "action" . "take") ("target" "target" ("span" ("primitive" ("mark" . "this"))))) :meanings ((action . "take") (targets "target")))))
(tome-tutorial-bring-exercise
 ("bring gust" ("bring gust" :action "bring" :captures (("transfer" "transfer" . "bring") ("target" "target" ("span" ("primitive" ("hat" ("hatletter" . "gust")))))) :meanings ((action . "bring") (targets "target")))))
(tome-tutorial-chuck-exercise
 ("chuck sun" ("chuck sun" :action "chuck" :captures (("action" "action" . "chuck") ("target" "target" ("span" ("primitive" ("hat" ("hatletter" . "sun")))))) :meanings ((action . "chuck") (targets "target"))))
 ("chuck elm" ("chuck elm" :action "chuck" :captures (("action" "action" . "chuck") ("target" "target" ("span" ("primitive" ("hat" ("hatletter" . "elm")))))) :meanings ((action . "chuck") (targets "target"))))
 ("chuck red imp" ("chuck red imp" :action "chuck" :captures (("action" "action" . "chuck") ("target" "target" ("span" ("primitive" ("color" . "red") ("hat" ("hatletter" . "imp")))))) :meanings ((action . "chuck") (targets "target")))))
(tome-tutorial-code-exercises
 ("chuck arg red drum" ("chuck arg red drum" :action "chuck" :captures (("action" "action" . "chuck") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("kind" ("codescope" . "arg")))) ("color" . "red") ("hat" ("hatletter" . "drum")))))) :meanings ((action . "chuck") (targets "target"))))
 ("chuck funk mike" ("chuck funk mike" :action "chuck" :captures (("action" "action" . "chuck") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("kind" ("codescope" . "funk")))) ("hat" ("hatletter" . "mike")))))) :meanings ((action . "chuck") (targets "target"))))
 ("take statement blue mike" ("take statement blue mike" :action "take" :captures (("action" "action" . "take") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("kind" ("codescope" . "statement")))) ("color" . "blue") ("hat" ("hatletter" . "mike")))))) :meanings ((action . "take") (targets "target"))))
 ("chuck block green cap" ("chuck block green cap" :action "chuck" :captures (("action" "action" . "chuck") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("kind" ("scope" . "block")))) ("color" . "green") ("hat" ("hatletter" . "cap")))))) :meanings ((action . "chuck") (targets "target")))))
(tome-tutorial-dictate-exercise
 ("say thanks for the quick reply" ("say thanks for the quick reply" :command "dictate" :formatter "say" :text "thanks for the quick reply" :captures (("formatter" "formatter" . "say") ("text" "text" . "thanks for the quick reply")) :meanings ((command . "dictate") (fields (formatter . "formatter") (text . "text")))))
 ("take that" ("take that" :action "take" :captures (("action" "action" . "take") ("target" "target" ("span" ("primitive" ("mark" . "that"))))) :meanings ((action . "take") (targets "target"))))
 ("sentence see you soon" ("sentence see you soon" :command "dictate" :formatter "sentence" :text "see you soon" :captures (("formatter" "formatter" . "sentence") ("text" "text" . "see you soon")) :meanings ((command . "dictate") (fields (formatter . "formatter") (text . "text")))))
 ("say all done over take that" ("say all done" :command "dictate" :formatter "say" :text "all done" :captures (("formatter" "formatter" . "say") ("text" "text" . "all done")) :meanings ((command . "dictate") (fields (formatter . "formatter") (text . "text")))) ("take that" :action "take" :captures (("action" "action" . "take") ("target" "target" ("span" ("primitive" ("mark" . "that"))))) :meanings ((action . "take") (targets "target")))))
(tome-tutorial-every-exercise
 ("take every arg hush" ("take every arg hush" :action "take" :captures (("action" "action" . "take") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("every" . "every") ("kind" ("codescope" . "arg")))) ("hat" ("hatletter" . "hush")))))) :meanings ((action . "take") (targets "target")))))
(tome-tutorial-front-post-change-exercise
 ("post cap" ("post cap" :action "post" :captures (("action" "action" . "post") ("target" "target" ("span" ("primitive" ("hat" ("hatletter" . "cap")))))) :meanings ((action . "post") (targets "target"))))
 ("front web" ("front web" :action "front" :captures (("action" "action" . "front") ("target" "target" ("span" ("primitive" ("hat" ("hatletter" . "web")))))) :meanings ((action . "front") (targets "target"))))
 ("change cap" ("change cap" :action "change" :captures (("action" "action" . "change") ("target" "target" ("span" ("primitive" ("hat" ("hatletter" . "cap")))))) :meanings ((action . "change") (targets "target")))))
(tome-tutorial-lists-its-steps-and-goes-to-one
 ("tutorial list" ("tutorial list" :command "tutorial list" :captures (("rowcommand" "rowcommand" . "tutorial list")) :meanings ((command . "tutorial list"))))
 ("tutorial three" ("tutorial three" :command "tutorial" :count 3 :captures (("small" "small" . 3)) :meanings ((command . "tutorial") (fields (count . "small")))))
 ("tutorial one" ("tutorial one" :command "tutorial" :count 1 :captures (("small" "small" . 1)) :meanings ((command . "tutorial") (fields (count . "small"))))))
(tome-tutorial-numbers-exercise
 ("number forty two" ("number forty two" :command "number" :text "42" :captures (("numb" "numb" . "number") ("number" "number" . "42")) :meanings ((command . "number") (fields (text . "number")))))
 ("twice" ("twice" :command "twice" :captures nil :meanings ((command . "twice"))))
 ("scratch that" ("scratch that" :command "scratch that" :captures nil :meanings ((command . "scratch that"))))
 ("scratch that" ("scratch that" :command "scratch that" :captures nil :meanings ((command . "scratch that")))))
(tome-tutorial-ranges-and-lists-exercise
 ("take pit past fine" ("take pit past fine" :action "take" :captures (("action" "action" . "take") ("target" "target" ("span" ("primitive" ("hat" ("hatletter" . "pit"))) ("connective" ("range" . "past")) ("primitive" ("hat" ("hatletter" . "fine")))))) :meanings ((action . "take") (targets "target"))))
 ("chuck air and drum" ("chuck air and drum" :action "chuck" :captures (("action" "action" . "chuck") ("target" "target" ("span" ("primitive" ("hat" ("hatletter" . "air")))) ("span" ("primitive" ("hat" ("hatletter" . "drum")))))) :meanings ((action . "chuck") (targets "target"))))
 ("take ox and hush" ("take ox and hush" :action "take" :captures (("action" "action" . "take") ("target" "target" ("span" ("primitive" ("hat" ("hatletter" . "ox")))) ("span" ("primitive" ("hat" ("hatletter" . "hush")))))) :meanings ((action . "take") (targets "target"))))
 ("chuck this" ("chuck this" :action "chuck" :captures (("action" "action" . "chuck") ("target" "target" ("span" ("primitive" ("mark" . "this"))))) :meanings ((action . "chuck") (targets "target"))))
 ("chuck head pit" ("chuck head pit" :action "chuck" :captures (("action" "action" . "chuck") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("modifier" . "head"))) ("hat" ("hatletter" . "pit")))))) :meanings ((action . "chuck") (targets "target")))))
(tome-tutorial-steps-by-voice-and-resumes
 ("tutorial next" ("tutorial next" :command "tutorial next" :captures (("customcommand" "customcommand" . "tutorial next")) :meanings ((command . "tutorial next"))))
 ("tutorial next" ("tutorial next" :command "tutorial next" :captures (("customcommand" "customcommand" . "tutorial next")) :meanings ((command . "tutorial next"))))
 ("tutorial previous" ("tutorial previous" :command "tutorial previous" :captures (("customcommand" "customcommand" . "tutorial previous")) :meanings ((command . "tutorial previous"))))
 ("tutorial next" ("tutorial next" :command "tutorial next" :captures (("customcommand" "customcommand" . "tutorial next")) :meanings ((command . "tutorial next"))))
 ("tutorial resume" ("tutorial resume" :command "tutorial resume" :captures (("rowcommand" "rowcommand" . "tutorial resume")) :meanings ((command . "tutorial resume")))))
(tome-tutorial-this-and-that-exercise
 ("chuck this" ("chuck this" :action "chuck" :captures (("action" "action" . "chuck") ("target" "target" ("span" ("primitive" ("mark" . "this"))))) :meanings ((action . "chuck") (targets "target"))))
 ("take crunch" ("take crunch" :action "take" :captures (("action" "action" . "take") ("target" "target" ("span" ("primitive" ("hat" ("hatletter" . "crunch")))))) :meanings ((action . "take") (targets "target"))))
 ("post that" ("post that" :action "post" :captures (("action" "action" . "post") ("target" "target" ("span" ("primitive" ("mark" . "that"))))) :meanings ((action . "post") (targets "target"))))
 ("change that" ("change that" :action "change" :captures (("action" "action" . "change") ("target" "target" ("span" ("primitive" ("mark" . "that"))))) :meanings ((action . "change") (targets "target")))))
(tome-tutorial-two-targets-exercise
 ("swap trap with web" ("swap trap with web" :action "swap" :captures (("exchange" "exchange" . "swap") ("span_1" "span" ("primitive" ("hat" ("hatletter" . "trap")))) ("span_2" "span" ("primitive" ("hat" ("hatletter" . "web"))))) :meanings ((action . "swap") (targets "span_1" "span_2"))))
 ("bring ox after hush" ("bring ox after hush" :action "bring" :position "after" :captures (("transfer" "transfer" . "bring") ("target_1" "target" ("span" ("primitive" ("hat" ("hatletter" . "ox"))))) ("position" "position" . "after") ("target_2" "target" ("span" ("primitive" ("hat" ("hatletter" . "hush")))))) :meanings ((action . "bring") (fields (position . "position")) (targets "target_1" "target_2"))))
 ("move air after bomb" ("move air after bomb" :action "move" :position "after" :captures (("transfer" "transfer" . "move") ("target_1" "target" ("span" ("primitive" ("hat" ("hatletter" . "air"))))) ("position" "position" . "after") ("target_2" "target" ("span" ("primitive" ("hat" ("hatletter" . "bomb")))))) :meanings ((action . "move") (fields (position . "position")) (targets "target_1" "target_2"))))
 ("clone air" ("clone air" :action "clone" :captures (("action" "action" . "clone") ("target" "target" ("span" ("primitive" ("hat" ("hatletter" . "air")))))) :meanings ((action . "clone") (targets "target"))))
 ("pour bomb" ("pour bomb" :action "pour" :captures (("action" "action" . "pour") ("target" "target" ("span" ("primitive" ("hat" ("hatletter" . "bomb")))))) :meanings ((action . "pour") (targets "target")))))
(tome-tutorial-undo-exercise
 ("chuck web" ("chuck web" :action "chuck" :captures (("action" "action" . "chuck") ("target" "target" ("span" ("primitive" ("hat" ("hatletter" . "web")))))) :meanings ((action . "chuck") (targets "target"))))
 ("scratch that" ("scratch that" :command "scratch that" :captures nil :meanings ((command . "scratch that"))))
 ("redo that" ("redo that" :command "redo that" :captures nil :meanings ((command . "redo that"))))
 ("scratch that" ("scratch that" :command "scratch that" :captures nil :meanings ((command . "scratch that")))))
(tome-two-commands-are-two-undo-steps
 ("chuck air" ("chuck air" :action "chuck" :captures (("action" "action" . "chuck") ("target" "target" ("span" ("primitive" ("hat" ("hatletter" . "air")))))) :meanings ((action . "chuck") (targets "target"))))
 ("chuck gust" ("chuck gust" :action "chuck" :captures (("action" "action" . "chuck") ("target" "target" ("span" ("primitive" ("hat" ("hatletter" . "gust")))))) :meanings ((action . "chuck") (targets "target")))))
(tome-two-target-commands-cross-buffers
 ("bring air to blue bomb" ("bring air to blue bomb" :action "bring" :position "to" :captures (("transfer" "transfer" . "bring") ("target_1" "target" ("span" ("primitive" ("hat" ("hatletter" . "air"))))) ("position" "position" . "to") ("target_2" "target" ("span" ("primitive" ("color" . "blue") ("hat" ("hatletter" . "bomb")))))) :meanings ((action . "bring") (fields (position . "position")) (targets "target_1" "target_2"))))
 ("swap air with green drum" ("swap air with green drum" :action "swap" :captures (("exchange" "exchange" . "swap") ("span_1" "span" ("primitive" ("hat" ("hatletter" . "air")))) ("span_2" "span" ("primitive" ("color" . "green") ("hat" ("hatletter" . "drum"))))) :meanings ((action . "swap") (targets "span_1" "span_2")))))
(tome-typed-command-on-a-hatty-hat-in-another-window
 ("chuck zone" ("chuck zone" :action "chuck" :captures (("action" "action" . "chuck") ("target" "target" ("span" ("primitive" ("hat" ("hatletter" . "zone")))))) :meanings ((action . "chuck") (targets "target")))))
(tome-typed-command-on-hatty-hats
 ("chuck bomb" ("chuck bomb" :action "chuck" :captures (("action" "action" . "chuck") ("target" "target" ("span" ("primitive" ("hat" ("hatletter" . "bomb")))))) :meanings ((action . "chuck") (targets "target")))))
(tome-typed-phrases-run-as-voice-commands
 ("chuck air" ("chuck air" :action "chuck" :captures (("action" "action" . "chuck") ("target" "target" ("span" ("primitive" ("hat" ("hatletter" . "air")))))) :meanings ((action . "chuck") (targets "target")))))
(tome-typed-prefix-argument-reaches-the-emacs-command
 ("shout here" ("shout here" :command "shout here" :captures (("customcommand" "customcommand" . "shout here")) :meanings ((command . "shout here"))))
 ("shout here" ("shout here" :command "shout here" :captures (("customcommand" "customcommand" . "shout here")) :meanings ((command . "shout here"))))
 ("push down this" ("push down this" :action "push down" :captures (("customaction" "customaction" . "push down") ("target" "target" ("span" ("primitive" ("mark" . "this"))))) :meanings ((action . "push down") (targets "target")))))
(tome-unknown-command-changes-nothing
 ("chuck blue")
 ("chuck purple air")
 ("chuck pink air" ("chuck pink air" :action "chuck" :captures (("action" "action" . "chuck") ("target" "target" ("span" ("primitive" ("color" . "pink") ("hat" ("hatletter" . "air")))))) :meanings ((action . "chuck") (targets "target")))))
(tome-until-and-between
 ("take air until blue bomb" ("take air until blue bomb" :action "take" :captures (("action" "action" . "take") ("target" "target" ("span" ("primitive" ("hat" ("hatletter" . "air"))) ("connective" ("range" . "until")) ("primitive" ("color" . "blue") ("hat" ("hatletter" . "bomb")))))) :meanings ((action . "take") (targets "target"))))
 ("take air between blue bomb" ("take air between blue bomb" :action "take" :captures (("action" "action" . "take") ("target" "target" ("span" ("primitive" ("hat" ("hatletter" . "air"))) ("connective" ("range" . "between")) ("primitive" ("color" . "blue") ("hat" ("hatletter" . "bomb")))))) :meanings ((action . "take") (targets "target")))))
(tome-user-colors-name-their-hats
 ("chuck user color three air" ("chuck user color three air" :action "chuck" :captures (("action" "action" . "chuck") ("target" "target" ("span" ("primitive" ("color" . "user color three") ("hat" ("hatletter" . "air")))))) :meanings ((action . "chuck") (targets "target")))))
(tome-user-hat-names-are-said-and-resolve
 ("chuck teal spike air" ("chuck teal spike air" :action "chuck" :captures (("action" "action" . "chuck") ("target" "target" ("span" ("primitive" ("color" . "teal") ("shape" . "spike") ("hat" ("hatletter" . "air")))))) :meanings ((action . "chuck") (targets "target"))))
 ("chuck azure air" ("chuck azure air" :action "chuck" :captures (("action" "action" . "chuck") ("target" "target" ("span" ("primitive" ("color" . "azure") ("hat" ("hatletter" . "air")))))) :meanings ((action . "chuck") (targets "target")))))
(tome-user-letter-provider-wins
 ("monogram alef" ("monogram alef" :phony t :rule tome-test-spell :words "monogram alef")))
(tome-user-phony-rule-error-stops-the-chain
 ("fail now then chuck air" ("fail now" :phony t :rule tome-test-fail :words "fail now") ("chuck air" :action "chuck" :captures (("action" "action" . "chuck") ("target" "target" ("span" ("primitive" ("hat" ("hatletter" . "air")))))) :meanings ((action . "chuck") (targets "target")))))
(tome-user-phony-rule-is-said-only-where-it-is-interactive
 ("chuck air" ("chuck air" :action "chuck" :captures (("action" "action" . "chuck") ("target" "target" ("span" ("primitive" ("hat" ("hatletter" . "air")))))) :meanings ((action . "chuck") (targets "target"))))
 ("chuck air" ("chuck air" :phony t :rule tome-test-chuck :words "chuck air")))
(tome-user-phony-rule-is-scratched
 ("greet bob" ("greet bob" :phony t :rule tome-test-greet :words "greet bob"))
 ("scratch that" ("scratch that" :command "scratch that" :captures nil :meanings ((command . "scratch that")))))
(tome-user-phony-rule-on-a-missing-target-is-refused
 ("frob red cap then chuck air" ("frob red cap" :phony t :rule tome-test-frob :words "frob red cap") ("chuck air" :action "chuck" :captures (("action" "action" . "chuck") ("target" "target" ("span" ("primitive" ("hat" ("hatletter" . "air")))))) :meanings ((action . "chuck") (targets "target")))))
(tome-user-phony-rule-on-targets
 ("frob air" ("frob air" :phony t :rule tome-test-frob :words "frob air"))
 ("scratch that" ("scratch that" :command "scratch that" :captures nil :meanings ((command . "scratch that"))))
 ("frob air and blue bomb" ("frob air and blue bomb" :phony t :rule tome-test-frob :words "frob air and blue bomb")))
(tome-user-phony-rule-overrides-command-set-words
 ("take air" ("take air" :phony t :rule tome-test-take :words "take air")))
(tome-user-phony-rule-repeats
 ("ticks tick" ("ticks tick" :phony t :rule tome-test-ticks :words "ticks tick"))
 ("ticks tick tick tick tick tick tick tick tick tick tick tick tick tick tick tick tick tick tick tick tick" ("ticks tick tick tick tick tick tick tick tick tick tick tick tick tick tick tick tick tick tick tick tick" :phony t :rule tome-test-ticks :words "ticks tick tick tick tick tick tick tick tick tick tick tick tick tick tick tick tick tick tick tick tick"))
 ("pause now" ("pause now" :phony t :rule tome-test-pause :words "pause now"))
 ("pause tick tick now" ("pause tick tick now" :phony t :rule tome-test-pause :words "pause tick tick now")))
(tome-user-phony-rule-runs
 ("greet sue ellen" ("greet sue ellen" :phony t :rule tome-test-greet :words "greet sue ellen")))
(tome-user-phony-rule-takes-a-number
 ("stars twenty three" ("stars twenty three" :phony t :rule tome-test-stars :words "stars twenty three")))
(tome-user-phony-rule-takes-an-open-rule
 ("plant apple" ("plant apple" :phony t :rule tome-test-plant :words "plant apple"))
 ("plant pear tree" ("plant pear tree" :phony t :rule tome-test-plant :words "plant pear tree")))
(tome-user-phony-rule-takes-free-words-anywhere
 ("echo banana twice" ("echo banana twice" :phony t :rule tome-test-echo :words "echo banana twice"))
 ("hunt the cat backward" ("hunt the cat backward" :phony t :rule tome-test-hunt :words "hunt the cat backward")))
(tome-user-phony-rule-takes-free-words-in-optional-parts-and-rules
 ("maybe done" ("maybe done" :phony t :rule tome-test-maybe :words "maybe done"))
 ("maybe the cat done" ("maybe the cat done" :phony t :rule tome-test-maybe :words "maybe the cat done"))
 ("ring call sue please" ("ring call sue please" :phony t :rule tome-test-ring :words "ring call sue please"))
 ("ring nobody please" ("ring nobody please" :phony t :rule tome-test-ring :words "ring nobody please")))
(tome-user-phony-rule-using-another-runs
 ("twice greet bob" ("twice greet bob" :phony t :rule tome-test-twice :words "twice greet bob")))
(tome-user-phony-rule-with-many-alternatives-runs
 ("many h g f e" ("many h g f e" :phony t :rule tome-test-many :words "many h g f e")))
(tome-user-phony-rules-chain
 ("chuck air then greet bob" ("chuck air" :action "chuck" :captures (("action" "action" . "chuck") ("target" "target" ("span" ("primitive" ("hat" ("hatletter" . "air")))))) :meanings ((action . "chuck") (targets "target"))) ("greet bob" :phony t :rule tome-test-greet :words "greet bob"))
 ("greet sue ellen then chuck air" ("greet sue ellen" :phony t :rule tome-test-greet :words "greet sue ellen") ("chuck air" :action "chuck" :captures (("action" "action" . "chuck") ("target" "target" ("span" ("primitive" ("hat" ("hatletter" . "air")))))) :meanings ((action . "chuck") (targets "target")))))
(tome-user-phony-rules-chain-together
 ("greet bob greet sue ellen" ("greet bob" :phony t :rule tome-test-greet :words "greet bob") ("greet sue ellen" :phony t :rule tome-test-greet :words "greet sue ellen")))
(tome-user-phony-rules-use-the-cursorless-api
 ("parrot air and blue bomb" ("parrot air and blue bomb" :phony t :rule tome-test-parrot :words "parrot air and blue bomb"))
 ("count air and blue bomb" ("count air and blue bomb" :phony t :rule tome-test-count :words "count air and blue bomb"))
 ("scrap blue bomb" ("scrap blue bomb" :phony t :rule tome-test-scrap :words "scrap blue bomb"))
 ("scratch that" ("scratch that" :command "scratch that" :captures nil :meanings ((command . "scratch that"))))
 ("stamp after air" ("stamp after air" :phony t :rule tome-test-stamp :words "stamp after air"))
 ("shout blue bomb" ("shout blue bomb" :phony t :rule tome-test-shout :words "shout blue bomb"))
 ("scratch that" ("scratch that" :command "scratch that" :captures nil :meanings ((command . "scratch that"))))
 ("scratch that" ("scratch that" :command "scratch that" :captures nil :meanings ((command . "scratch that")))))
(tome-user-rules-chain-with-free-words
 ("greet bob hunt the cat backward" ("greet bob" :phony t :rule tome-test-greet :words "greet bob") ("hunt the cat backward" :phony t :rule tome-test-hunt :words "hunt the cat backward")))
(tome-user-rules-with-the-same-words-run-in-their-modes
 ("zork run" ("zork run" :phony t :rule tome-test-prog-run :words "zork run"))
 ("zork run" ("zork run" :phony t :rule tome-test-text-run :words "zork run")))
(tome-user-target-provider-replaces-tome-s
 ("chuck whole line here" ("chuck whole line here" :action "chuck" :captures (("action" "action" . "chuck") ("target" "target" :provided :modifiers ((:type "containing" :scope "line")) :mark "this")) :meanings ((action . "chuck") (targets "target"))))
 ("scratch that" ("scratch that" :command "scratch that" :captures nil :meanings ((command . "scratch that"))))
 ("scrap whole word there" ("scrap whole word there" :phony t :rule tome-test-scrap :words "scrap whole word there"))
 ("scrap air" ("scrap air" :phony t :rule tome-test-scrap :words "scrap air")))
(tome-visible-is-the-window
 ("take visible" ("take visible" :action "take" :captures (("action" "action" . "take") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("modifier" . "visible"))))))) :meanings ((action . "take") (targets "target")))))
(tome-voice-command-counts-as-its-command
 ("spell air bomb" ("spell air bomb" :command "spell" :text (("letter" . "a") ("letter" . "b")) :captures (("letters" "letters" ("letter" . "a") ("letter" . "b"))) :meanings ((command . "spell") (fields (text . "letters")))))
 ("spell air bomb" ("spell air bomb" :command "spell" :text (("letter" . "a") ("letter" . "b")) :captures (("letters" "letters" ("letter" . "a") ("letter" . "b"))) :meanings ((command . "spell") (fields (text . "letters"))))))
(tome-voice-commands-run-command-hooks
 ("chuck air" ("chuck air" :action "chuck" :captures (("action" "action" . "chuck") ("target" "target" ("span" ("primitive" ("hat" ("hatletter" . "air")))))) :meanings ((action . "chuck") (targets "target")))))
(tome-voice-commands-run-once-with-multiple-cursors
 ("take air and gust" ("take air and gust" :action "take" :captures (("action" "action" . "take") ("target" "target" ("span" ("primitive" ("hat" ("hatletter" . "air")))) ("span" ("primitive" ("hat" ("hatletter" . "gust")))))) :meanings ((action . "take") (targets "target"))))
 ("chuck blue bomb" ("chuck blue bomb" :action "chuck" :captures (("action" "action" . "chuck") ("target" "target" ("span" ("primitive" ("color" . "blue") ("hat" ("hatletter" . "bomb")))))) :meanings ((action . "chuck") (targets "target")))))
(tome-void-wrap-puts-spaces-around-the-target
 ("void wrap air" ("void wrap air" :action "wrap" :name "void" :captures (("void" "void" . "void") ("wrap" "wrap" . "wrap") ("target" "target" ("span" ("primitive" ("hat" ("hatletter" . "air")))))) :meanings ((action . "wrap") (fields (name . "void")) (targets "target")))))
(tome-window-mark-names-another-windows-selection
 ("bring this split two" ("bring this split two" :action "bring" :captures (("transfer" "transfer" . "bring") ("target" "target" ("span" ("primitive" ("split" . "split") ("small" . 2))))) :meanings ((action . "bring") (targets "target"))))
 ("bring split two" ("bring split two" :action "bring" :captures (("transfer" "transfer" . "bring") ("target" "target" ("span" ("primitive" ("split" . "split") ("small" . 2))))) :meanings ((action . "bring") (targets "target")))))
(tome-window-mark-takes-modifiers
 ("chuck line split two" ("chuck line split two" :action "chuck" :captures (("action" "action" . "chuck") ("target" "target" ("span" ("primitive" ("chain" ("mod" ("kind" ("scope" . "line")))) ("split" . "split") ("small" . 2))))) :meanings ((action . "chuck") (targets "target"))))
 ("chuck split three" ("chuck split three" :action "chuck" :captures (("action" "action" . "chuck") ("target" "target" ("span" ("primitive" ("split" . "split") ("small" . 3))))) :meanings ((action . "chuck") (targets "target")))))
(tome-wrap-puts-delimiters-around-the-target
 ("round wrap air" ("round wrap air" :action "wrap" :name "round" :captures (("pair" "pair" . "round") ("wrap" "wrap" . "wrap") ("target" "target" ("span" ("primitive" ("hat" ("hatletter" . "air")))))) :meanings ((action . "wrap") (fields (name . "pair")) (targets "target"))))
 ("escaped quad wrap blue bomb" ("escaped quad wrap blue bomb" :action "wrap" :name "escaped quad" :captures (("pair" "pair" . "escaped quad") ("wrap" "wrap" . "wrap") ("target" "target" ("span" ("primitive" ("color" . "blue") ("hat" ("hatletter" . "bomb")))))) :meanings ((action . "wrap") (fields (name . "pair")) (targets "target")))))
(tome-yank-is-the-nearest-yanked-text
 ("chuck yank" ("chuck yank" :action "chuck" :captures (("action" "action" . "chuck") ("target" "target" ("span" ("primitive" ("mark" . "yank"))))) :meanings ((action . "chuck") (targets "target")))))
