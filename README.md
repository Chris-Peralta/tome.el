# Tome

Emacs native voice editing and dictation based on [Cursorless](https://www.cursorless.org/) and
[Talon](https://talonvoice.com/): the command set, its words and what
they do. It hears through [incant.el](https://github.com/Chris-Peralta/incant.el),
which connects [phony.el](https://github.com/ErikPrantare/phony.el) rules to
[Incant](https://github.com/Chris-Peralta/incant), a speech engine in Go.

Hats come from [hatty.el](https://github.com/ErikPrantare/hatty.el);
actions from [cursorfree.el](https://github.com/ErikPrantare/cursorfree.el);
several cursors from [multiple-cursors.el](https://github.com/magnars/multiple-cursors.el);
the grammar is phony.el rules.
`M-x tome-tutorial` to get started.

Status: prototype. Runs on Linux and macOS (macOS not yet tried on a real Mac), not Windows.

## Who should use this?

People who can't use Cursorless or Talon. People who want something mostly
Emacs native.

## How it works

1. Incant listens to the microphone and recognizes whole commands,
   restricted to the grammar Emacs sends it, and parses each phrase into
   commands: the template each matched, its words and values, and what
   the grammar's meanings make of them. incant.el runs and talks to it
   (Incant's README says how).
2. Tome reads each command's targets, resolves the hats, and makes
   each edit one undo step. incant.el runs each phrase as an Emacs command,
   so command hooks run and keyboard macros record it. While another command waits for input, as
   `query-replace` does, a key sequence is half typed or a transient
   menu is open, the phrase runs right away instead.

The grammar is phony.el rules in `tome-vocabulary.el`. incant.el
builds from them the grammar it sends Incant, which is the only parser.
`tools/phony-export.sh` writes the same grammar to
`grammar/vocabulary.json`, which Incant's measurement tools read;
`grammar/conformance.json` holds the commands its phrases mean.

## Commands

`M-x tome-tutorial` walks through everything below, with
practice text.

- `incant-on`: start listening (awake). `incant-off`: disconnect from
  Incant, which closes the microphone. The daemon exits after 30 minutes
  with no client, and when you log out.
- `incant-sleep` / `incant-wake`, or say "sleep now" and the wake phrase.
  Incant hears both itself, so they work whatever Emacs is doing.
- `incant-mute` closes the microphone, so not even the wake phrase is
  heard, and `incant-unmute` opens it again (`incant-toggle-mute` does
  either).
- Push to talk: bind `incant-hold` and `incant-release` to keys. Once
  you hold, Incant hears only while held, and releasing ends what
  you said at once. `incant-listen-always` goes back to always hearing.
- `incant-select-microphone` picks the microphone. Incant keeps the
  choice for later starts.
- With `incant-explain-rejections` on, *incant-log* names, for speech
  that was no command, the command it came closest to and the first
  word that did not fit.
- Say several commands at once: "chuck air take bomb". Put "then" before
  and after a command that can be one word, such as a key or a letter
  ("chuck air then bomb"). Dictated text runs to the end of the
  utterance unless "over" ends it before a command that can't be one
  word ("snake user name over take air"). Each runs as its own command, so "scratch
  that" undoes the last; if one is refused the rest are dropped, and
  "cancel cancel" at the end drops them all.
- Say "dictation mode" to type everything you say, "mixed mode" to run
  commands and type everything else, and "command mode" to go back. Both
  need the dictation model. With `tome-mixed-code-names`, mixed mode
  types what isn't a command in code as a name in the language's style
  (get_user_name in Python, getUserName in JavaScript).
- Hats come in more shapes and two more colors ("chuck blue fox air") once
  you set `tome-hat-shapes` and `tome-hat-extra-colors`, and in
  fewer colors with `tome-hat-colors`. Turn them off with `tome-hats`
  and name targets by scope, row and marks instead.
- Name hat colors and shapes your way, as Cursorless's hat_color.csv and
  hat_shape.csv do: `tome-hat-color-names` and
  `tome-hat-shape-names` add a name for any of hatty's styles,
  `(("azure" . blue))`, or remove one of Tome's, `(("navy"))`.
  Tome's names were measured; yours were not, and may be heard less
  well. Its names cover blue, green, red, pink, yellow, navy, apricot,
  user colors three and four, and every shape hatty draws.
- Name a target by its text: "take seek total" selects the next "total"
  after the cursor, "chuck seek back total" deletes the one before.
- Rename words, letters and commands with `incant-spoken-forms`. Call
  any Emacs command at a target with `tome-custom-actions`, or with
  no target with `tome-custom-commands`. Teach a code scope a
  language's tree-sitter nodes with `tome-scopes-node-types`, or add
  a scope that a regexp matches with `tome-custom-scopes`.
  [docs/example-config.el](docs/example-config.el) shows them and the
  hat settings.
- Add your own commands with `phony-defun`:

  ```elisp
  (phony-define-dictionary my-greeting
    '(("morning" . "Good morning") ("evening" . "Good evening")))
  (phony-defun my-salute ("salute" my-greeting) :interactive t
    (insert my-greeting))
  ```

  "salute morning" then types "Good morning", alone or in a chain like
  any other command ("chuck air then salute morning then salute
  evening"). Rules may use anything phony's Talon export can: words,
  dictionaries, other rules, open rules and interfaces, `(| ...)`, `(?
  ...)`, `(+ ...)` and `(* ...)`, one free word (`phony--builtin-word`)
  and free words (`phony--builtin-phrase`) anywhere. A rule that refers
  to itself is left out with a warning, as phony refuses it too. Nobody
  has measured your words, so the recognizer may confuse them with
  its own, and free words before more words keep the recognizer's
  spelling rather than the dictation model's. While `incant-mode` is
  on, incant.el is phony's recognition engine.

  A command of yours that takes the same words as one of Tome's runs
  instead of it, and incant.el warns of it, naming both.

  Commands on targets work as with Cursorless's public Talon API. The
  phony interface `tome-target` is a target, said as Tome's
  actions say theirs, and `tome-destination` is "to", "before" or
  "after" one. These take their values:

  | Tome | Cursorless |
  | --- | --- |
  | `(tome-command ACTION TARGET)` | `user.cursorless_command` |
  | `(tome-get-text TARGET)` | `user.cursorless_get_text` |
  | `(tome-get-text-list TARGET)` | `user.cursorless_get_text_list` |
  | `(tome-insert DESTINATION TEXT)` | `user.cursorless_insert` |
  | `(tome-reformat TARGET FORMATTER)` | `user.cursorless_reformat` |
  | `(tome-regions TARGET)` | |

  ACTION is a Tome action's words, such as "chuck", and FORMATTER a
  formatter's, such as "snake". `tome-regions` gives a list of (BEG
  . END), one per target.

  ```elisp
  (phony-defun my-scout ("scout" (target tome-target)) :interactive t
    (browse-url (concat "https://duckduckgo.com/?q="
                        (url-hexify-string (tome-get-text target)))))
  (phony-defun my-shout ("shout" (target tome-target)) :interactive t
    (dolist (region (tome-regions target))
      (upcase-region (car region) (cdr region))))
  ```

  "shout air and blue bomb" upcases both tokens, as one command that
  "scratch that" undoes (with leyline, however many buffers it changes).
  A target that names nothing refuses the command. `(funcall
  tome-undo-function)` and `(funcall tome-redo-function)` do what
  "scratch that" and "redo that" do, as Talon's `edit.undo` and
  `edit.redo`.

  Provide `tome-target` yourself and your targets replace Tome's,
  in its actions too, as a capture of yours replaces community's in
  Talon. Its value is a target as Tome reads one, such as `(:modifiers
  ((:type "containing" :scope "line")) :mark "this")`:

  ```elisp
  (phony-defun my-target ("whole" "line") :provides tome-target :interactive nil
    '(:modifiers ((:type "containing" :scope "line")) :mark "this"))
  ```

  "chuck whole line" then deletes the line at the cursor, and "chuck
  air" is no longer said. Tome's targets were measured; yours were
  not. A provider whose value is not a target, or that refers to
  `tome-target` itself, is left out with a warning: Tome's actions
  keep their targets, and your commands that take `tome-target` are
  left out too, as phony would give them that provider. `tome-destination` can be
  provided the same way.

  While incant.el is phony's engine, phony-stdlib's `letter`, `digit`,
  `number` and `ordinal` are said with Tome's words ("air", "twenty
  three", "third"), unless you provide them yourself.
  cursorfree-phony.el's commands are said too, but most take Tome's
  words and would replace Tome's commands, so leave its module off
  and write the commands you miss on `tome-target`.

  If you already use phony with Talon, turning on `incant-mode` takes
  phony away from Talon: phony stops updating Talon's files, but Talon
  keeps the commands it already has and still runs them while it is
  open, so quit Talon too. To keep Talon instead, set this before
  `incant-mode` turns on:

  ```elisp
  (setopt incant-phony-engine nil)
  ```

  Talon then keeps your phony commands, and incant.el hears only Tome's.
- In Python, Emacs Lisp, JavaScript, TypeScript, Go, Rust, C, C++,
  Java, Ruby, Lua, C#, CSS, HTML, Markdown, Kotlin, PHP, Scala, Elixir,
  R and SQL, and in their Org and Markdown code blocks,
  "math plus", "is equal", "put return", "type integer", "returns string",
  "is type integer", "funky get user", "funk print", "dot append",
  "import jason", "anno property", "raise value error", "self dot",
  "block comment" and snippets such as "snip if" type code.
  `tome-define-language` adds a language, and
  `tome-define-formatter` a formatter.
- `incant-run-command`: type a command instead of speaking it.
- `tome-help`: what to say for every action and command, with your
  renames and custom rows ([docs/commands.md](docs/commands.md) has the
  defaults). Each is also an Emacs command, `tome-say-chuck` for
  "chuck", which C-x z repeats after you say it.
- `incant-heard`: each phrase heard and how it went, linked to the
  command's documentation. The mode line shows the last phrase for a few
  seconds, what a command changed is highlighted, and a change out of
  view says which line it was on.
- "macro record" and "macro stop" record an Emacs keyboard macro of
  what you say and type; "again" repeats the last command, typed or
  spoken.
- `incant-record-session`: record audio and events of a session, to turn a
  failure into a test clip.
- `incant-check-microphone`: measure speech level, background noise and
  clipping while you talk for five seconds. Incant also measures its
  first five seconds and says if the microphone is quiet, clips or is
  noisy. Quiet and clipping speech is brought to a normal level unless
  `incant-normalize-microphone` is nil.

### Differences from Cursorless and Talon

See [docs/differences.md](docs/differences.md).

## Installing

Everything happens in Emacs (30+): no clone, build or shell commands.
hatty, cursorfree, multiple-cursors and phony (4.2.0 or later) come from
[MELPA](https://melpa.org/#/getting-started), so add it to your archives
and run `M-x package-refresh-contents` first.

1. Install incant.el and Tome with your package manager.

   ```elisp
   ;; straight.el, with or without use-package
   (straight-use-package '(incant :host github :repo "Chris-Peralta/incant.el"))
   (straight-use-package
    '(tome :host github :repo "Chris-Peralta/tome.el" :files ("*.el" "tome-tutorial.*" ("grammar" "grammar/vocabulary.json"))))

   ;; elpaca
   (elpaca (incant :host github :repo "Chris-Peralta/incant.el"))
   (elpaca (tome :host github :repo "Chris-Peralta/tome.el" :files ("*.el" "tome-tutorial.*" ("grammar" "grammar/vocabulary.json"))))

   ;; use-package with :vc (Emacs 30+)
   (use-package incant :vc (:url "https://github.com/Chris-Peralta/incant.el" :rev :newest))
   (use-package tome :vc (:url "https://github.com/Chris-Peralta/tome.el" :rev :newest))

   ;; package-vc
   (package-vc-install "https://github.com/Chris-Peralta/incant.el")
   (package-vc-install "https://github.com/Chris-Peralta/tome.el")
   ```

   `:rev :newest` installs the latest commit. Without it, use-package
   installs the last commit that changed the version, which predates
   the packages' current names and does not load.

2. `M-x incant-install-helper` downloads Incant and its models
   (incant.el's README says what it checks), and approves this Emacs. It
   asks whether to add the optional dictation model (480 MB, 1 GB of
   memory).

3. Name Tome as the command set incant.el hears:

   ```elisp
   (setopt incant-command-set 'tome)
   ```

4. `M-x incant-mode` starts listening.

5. `M-x tome-tutorial`.

### leyline, if you want it

[leyline](https://github.com/Chris-Peralta/leyline.el) runs each voice
command the way a typed command runs (its
[Why use this](https://github.com/Chris-Peralta/leyline.el#why-use-this)
says what that fixes). Without it Tome uses Emacs's own undo and
prompts. Any line may be left out, the rest keeping Emacs's own
behaviour, except that the undo pair undoes only what
`tome-edit-function` records, so keep the three together:

```elisp
(use-package leyline :vc (:url "https://github.com/Chris-Peralta/leyline.el" :rev :newest))
(setq tome-call-function           #'leyline-call            ; calls run as commands, in order
      tome-prompt-function         #'leyline-prompt          ; "run" opens M-x before the rest runs
      tome-keys-function           #'leyline-next            ; "key" presses go ahead of what waits
      tome-call-with-text-function #'leyline-call-with-text  ; dictated text typed into a prompt
      tome-edit-function           #'leyline-undoable        ; an edit is one step in every buffer
      tome-undo-function           #'leyline-undo            ; "scratch that" undoes it everywhere
      tome-redo-function           #'leyline-redo)           ; "redo that" redoes it
(add-hook 'leyline-command-functions #'tome-run-once)       ; multiple cursors run them once
(setopt incant-run-function #'leyline-run)                  ; Incant hears done once a prompt is answered
```

Incant's README covers its commands from the shell, where it keeps its
config and log, and what Linux and macOS ask of it.

## Layout

- the package: `tome*.el`, `tome-tutorial.*`.
- `grammar/`: its vocabulary and conformance cases.
- `testdata/`: its scripts, session specs, the CI subset and the gates,
  the measurement directory Incant's tools take.
- `tools/scripts/`: the Go that writes the scripts of its sets that are
  not sampled.
- `docs/`: its commands and differences.
- `test/`: ERT tests and `commands.eld`, the commands incant.el handed
  Tome for each phrase they say, which they replay; `test/incant/`
  holds the tests of Tome with incant.el, and `parses.eld`, the parses
  they replay.

## Building and testing

```sh
tools/check.sh    # Tome's own tests, then its compatibility with incant.el and Incant
tools/ert.sh      # its own ERT suite, which loads neither incant.el nor Incant
tools/compat.sh   # every test through incant.el and the Incant it pins; -record rewrites the records
```

Tome's own tests need only its dependencies: each phrase a test says
runs the commands `test/commands.eld` records through `tome-run`.
`tools/compat.sh` runs Tome as incant.el's command set, with the
incant.el checkout `INCANT_EL_SOURCE` names, and through it the Incant
release incant.el pins (`tools/incant-source.sh` fetches its source,
or name a checkout in `INCANT_SOURCE`), checking both records. The recognizer regression on the committed
clips runs with Incant's tools: `"$(tools/incant-source.sh)"/tools/regression.sh .`.
The end to end sessions and the bake-off are Incant's tools too, run
on this directory.

`tools/anki.py` writes `docs/tome.apkg`, an Anki deck of the default
words, with [uv](https://docs.astral.sh/uv/): `uv run tools/anki.py`.

## Dependencies

- [Emacs](https://www.gnu.org/software/emacs/) 30+, for built-in tree-sitter.
- [incant.el](https://github.com/Chris-Peralta/incant.el) (to hear it; not a dependency of the package): hears the commands through Incant.
- [phony.el](https://github.com/ErikPrantare/phony.el): the grammar and user commands.
- [hatty.el](https://github.com/ErikPrantare/hatty.el): allocates and draws the hats.
- [cursorfree.el](https://github.com/ErikPrantare/cursorfree.el) (cursorfree-core only): the editing actions, such as take, chuck, bring, move and swap.
- [multiple-cursors.el](https://github.com/magnars/multiple-cursors.el): a cursor per target for lists and "every", as in "take air and bomb".
- Go (tests only): Tome's script writers, on Incant's packages.
- Python 3 (tests only): runs incant.el's fake helper for the bridge tests.

## License

AGPL-3.0-or-later (`LICENSE`), as hatty.el, cursorfree.el and phony.el
require.
