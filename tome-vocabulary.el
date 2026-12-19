;;; tome-vocabulary.el --- The Tome grammar -*- lexical-binding: t -*-

;; SPDX-License-Identifier: AGPL-3.0-or-later

;;; Commentary:

;; Every word, rule and template Tome recognizes, as phony rules
;; (see `tome-define.el').  grammar/vocabulary.json is written from
;; these by tools/phony-export.sh; edit them here, then run it.
;;
;; A slot is a list of words; a rule names alternatives of slots, other
;; rules and plain words; a template is a command.  In a template, a
;; string is a renamable literal unless :plain lists it; `text' stands
;; for any words and ends a template.  Meanings (:action, :command,
;; :field, :target) say what the words a slot or rule matches mean.

;;; Code:

(require 'tome-define)

(tome-vocabulary-data
 :version 1
 :parts (awake code-scopes dictation)
 :text (:command "prose" :field "text")
 :drop "cancel cancel"
 :sleep "sleep now"
 :chain (:separator "then" :ender "over"
         :vocabularies (awake code mixed mixed-code)
         :ends ("{dictation mode}" "{mixed mode}" "{command mode}"))
 :mixes ((code code-scopes awake)
         (mixed awake dictation)
         (mixed-code code-scopes awake dictation))
 :wake (:phrase "wake up"
        :candidates ("hey voxmacs" "voxmacs resume" "wake up"))
 :letters (("air" . "a") ("bomb" . "b") ("cap" . "c") ("drum" . "d")
            ("elm" . "e") ("fine" . "f") ("gust" . "g") ("hush" . "h")
            ("imp" . "i") ("joy" . "j") ("crunch" . "k") ("lamp" . "l")
            ("mike" . "m") ("north" . "n") ("ox" . "o") ("pit" . "p")
            ("queen" . "q") ("ram" . "r") ("sun" . "s") ("trap" . "t")
            ("urge" . "u") ("van" . "v") ("web" . "w") ("lex" . "x")
            ("yard" . "y") ("zone" . "z"))
 :ordinals (("first" . 1) ("second" . 2) ("third" . 3) ("fourth" . 4)
            ("fifth" . 5) ("sixth" . 6) ("seventh" . 7) ("eighth" . 8)
            ("ninth" . 9) ("tenth" . 10) ("eleventh" . 11) ("twelfth" . 12)
            ("thirteenth" . 13) ("fourteenth" . 14) ("fifteenth" . 15)
            ("sixteenth" . 16) ("seventeenth" . 17) ("eighteenth" . 18)
            ("nineteenth" . 19) ("twentieth" . 20))
 :numbers (("zero" . 0) ("one" . 1) ("two" . 2) ("three" . 3) ("four" . 4)
            ("five" . 5) ("six" . 6) ("seven" . 7) ("eight" . 8) ("nine" . 9)
            ("ten" . 10) ("eleven" . 11) ("twelve" . 12) ("thirteen" . 13)
            ("fourteen" . 14) ("fifteen" . 15) ("sixteen" . 16)
            ("seventeen" . 17) ("eighteen" . 18) ("nineteen" . 19)
            ("twenty" . 20) ("thirty" . 30) ("forty" . 40) ("fifty" . 50)
            ("sixty" . 60) ("seventy" . 70) ("eighty" . 80) ("ninety" . 90)))

;;;; Slots

(tome-slot action :action t
  "take" "chuck" "front" "post" "change" "clone" "drink" "pour" "place"
  "copy" "carve" "comment" "indent" "dedent" "join" "break" "drop" "float"
  "puff" "clone up" "give" "increment" "decrement" "arrange" "shuffle"
  "reverse" "extend" "extend front" "extend post" "crown" "center" "bottom"
  "collapse" "unfold" "flash" "highlight" "follow" "scout" "scout all"
  "define" "reference" "hover" "type deaf" "relabel" "quick fix" "extract"
  "narrow" "tidy" "fuse" "break point" "clear break point" "snip make"
  "phones")
(tome-slot transfer :action t
  "bring" "move")
(tome-slot exchange :action t
  "swap")
(tome-slot paste :action t
  "paste")
(tome-slot drag :action t
  "drag up" "drag down")
(tome-slot wrap :action t
  "wrap" "repack")
(tome-slot snipwrap :action t
  "wrap")
(tome-slot snip :action t
  "snip")
(tome-slot snippet :field "snippet")
(tome-slot operator :field "name"
  "address of" "and" "bit and" "bit ex or" "bit not" "bit or" "decrement"
  "dereference" "divide" "divide equals" "equals" "floor divide" "increment"
  "lambda" "left shift" "minus" "minus equals" "mod" "mod equals" "not" "or"
  "pipe" "plus" "plus equals" "power" "right shift" "subscript" "times"
  "times equals")
(tome-slot comparison :field "name"
  "equal" "greater" "greater or equal" "in" "less" "less or equal" "like"
  "none" "not equal" "not in" "not none" "weak equal" "weak not equal")
(tome-slot keyword :field "name"
  "a wait" "abstract" "after" "alias" "alt text" "and" "aria label" "as"
  "ascending" "assert" "asynchronous" "auto" "base" "begin" "break" "case"
  "catch" "class" "companion object" "cond" "const" "continue" "create table"
  "data class" "deaf" "deaf module" "deaf private" "default" "defer"
  "defined" "defvar" "delegate" "delete" "descending" "disabled" "distinct"
  "do" "dynamic" "echo" "else" "else when" "end" "enum" "event" "except"
  "export" "extends" "extern" "fall through" "false" "final" "finally"
  "font face" "for" "for each" "from" "function" "global" "go" "go to"
  "group by" "h ref" "having" "id" "if" "implement" "implements" "implicit"
  "import" "important" "include" "inherit" "initial" "inline" "inner join"
  "insert into" "instance of" "interface" "internal" "is" "key frames"
  "lambda" "late init" "lazy val" "left join" "let" "let star" "library"
  "limit" "local" "loop" "match" "media" "module" "move" "mutable" "n a"
  "name" "namespace" "new" "next" "non local" "none" "not" "object" "on"
  "open" "or" "order by" "override" "package" "pass" "placeholder" "private"
  "prog n" "protected" "public" "raise" "range" "read only" "receive" "redo"
  "repeat" "require" "required" "rescue" "retry" "return" "revert" "role"
  "sealed" "select" "self" "set" "size of" "source" "static" "struct" "style"
  "super" "supports" "switch" "target" "template" "this" "throw" "throws"
  "trait" "true" "try" "type" "type define" "undefined" "union" "unless"
  "unsafe" "unset" "unsigned" "until" "update" "use" "using" "val" "value"
  "values" "var" "virtual" "void" "volatile" "when" "where" "while" "with"
  "yield")
(tome-slot codetype :field "name"
  "any" "array" "big integer" "boolean" "box" "byte" "byte array" "bytes"
  "callable" "character" "complex" "date" "decimal" "dictionary" "double"
  "error" "float" "frozen set" "hash" "hash map" "hash set" "integer"
  "iterable" "list" "long" "map" "mixed" "never" "no return" "none" "nothing"
  "number" "object" "option" "result" "rune" "sequence" "set" "short" "size"
  "slice" "string" "symbol" "text" "timestamp" "tuple" "undefined" "union"
  "unit" "unknown" "unsigned" "var char" "vector" "void")
(tome-slot phrase :command "phrase" :field "name"
  "block comment" "borrow" "borrow mutable" "code block" "dock comment"
  "dunder in it" "from import" "heading five" "heading four" "heading one"
  "heading six" "heading three" "heading two" "if err" "if let error"
  "if let okay" "if let some" "self dot" "turbo fish")
(tome-slot codefunction :field "name"
  "abs" "all" "any" "append" "apply" "as character" "as data frame"
  "as factor" "as integer" "as list" "as numeric" "assert" "attribute"
  "average" "ay to eye" "boolean" "calculate" "capacity" "clamp"
  "clear alloc" "close" "column names" "concat" "count" "delete" "dictionary"
  "drop" "each" "entries" "enumerate" "es print eff" "exit" "explode" "fetch"
  "file close" "file open" "filter" "first non null" "float" "floor" "format"
  "format print" "format print line" "format sprint" "free" "from entries"
  "fun call" "get char" "get meta table" "h s l" "head" "i pairs" "if else"
  "implode" "in array" "input" "insert" "inspect" "integer" "is array"
  "is instance" "is n a" "jason decode" "jason encode" "keys" "length"
  "linear gradient" "list" "list of" "log" "make" "malloc" "map" "map car"
  "map of" "max" "mean" "mem copy" "mem set" "merge" "message" "min"
  "min and max" "n column" "n row" "names" "new" "next" "open" "pairs"
  "panic" "parse int" "paste" "print" "print eff" "print format" "print r"
  "puts" "r g b" "r g b a" "range" "re alloc" "reduce" "repeat" "replace"
  "require" "reversed" "rotate" "round" "scale" "sequence along" "set"
  "set meta table" "set of" "set timeout" "size of" "sorted" "string"
  "string cat" "string compare" "string copy" "string dupe" "string len"
  "string match" "string replace" "sum" "summary" "swap" "table insert"
  "table sort" "table unpack" "tail" "time now" "to do" "to number"
  "to string" "translate" "try parse" "tuple" "type" "unique" "url" "values"
  "var dump" "variable" "zip")
(tome-slot codemethod :field "name"
  "add" "any" "append" "as ref" "at" "back" "begin" "char at" "clear" "clone"
  "collect" "concat" "contains" "contains key" "copy" "count" "distinct"
  "each" "empty" "end" "ends with" "equals" "erase" "expect" "extend"
  "filter" "find" "first" "flat map" "for each" "format" "front" "get"
  "in place back" "include" "includes" "index" "index of" "insert" "into"
  "into iterator" "is empty" "items" "iterator" "join" "keys" "last" "length"
  "lower" "map" "order by" "pop" "pop back" "push" "push back" "put" "reduce"
  "reject" "remove" "replace" "reserve" "resize" "reverse" "select" "set"
  "size" "slice" "some" "sort" "split" "starts with" "stream" "strip"
  "substring" "swap" "to list" "to lower" "to string" "to upper" "trim"
  "unwrap" "unwrap or" "update" "upper" "values" "where")
(tome-slot library :field "name"
  "algorithm" "arg parse" "arguments" "array list" "arrays" "assert" "bit"
  "buf i o" "c l lib" "collections" "context" "crypto" "d plier"
  "data classes" "date time" "debug" "definition" "dev tools" "envy" "error"
  "errors" "events" "file path" "file system" "file utils" "files" "float"
  "format" "func tools" "graph plot" "h t t p" "hash map" "here" "i o"
  "i o exception" "i o stream" "input" "iter tools" "jason" "knitter" "l f s"
  "language query" "library" "limits" "list" "locale" "logging" "lubridate"
  "map" "math" "memory" "net http" "o s" "optional" "output" "path lib"
  "purr" "r x" "random" "read r" "regular expression" "sequence" "set"
  "set jump" "signal" "socket" "standard bool" "standard int" "string"
  "string convert" "strings" "sub process" "sync" "system" "table" "tasks"
  "text" "tidier" "tidy verse" "time" "type" "typing" "u t f eight"
  "unordered map" "vector" "yaml")
(tome-slot annotation :field "name"
  "abstract method" "allow" "assert" "assert equal" "assert not equal"
  "cache" "class method" "concatenate" "config test" "data class" "debug"
  "deprecated" "derive" "error" "error print line" "format"
  "functional interface" "info" "macro rules" "maybe unused" "no discard"
  "obsolete" "override" "panic" "print" "print line" "property"
  "serializable" "static method" "suppress warnings" "test" "to do" "vector"
  "warning" "wraps")
(tome-slot exception :field "name"
  "argument error" "argument exception" "argument null" "assertion error"
  "attribute error" "error" "exception" "file not found error"
  "i o exception" "illegal argument" "illegal state" "import error"
  "index error" "invalid argument" "invalid operation" "key error"
  "logic error" "logic exception" "lookup error" "name error"
  "not implemented" "not implemented error" "null pointer" "o s error"
  "out of range" "permission error" "range error" "reference error"
  "runtime error" "runtime exception" "standard error" "stop iteration"
  "syntax error" "timeout error" "type error" "unsupported operation"
  "user error" "value error" "zero division error")
(tome-slot funkwrap :action t
  "funk wrap")
(tome-slot annowrap :action t
  "anno wrap")
(tome-slot void :field "name"
  "void")
(tome-slot callaction :action t
  "call")
(tome-slot reformat :action t
  "format")
(tome-slot position :field "position"
  "to" "after" "before")
(tome-slot modifier :role "simple-modifier"
  "head" "tail" "inside" "bounds" "leading" "trailing" "just" "visible"
  "start of" "end of" "content" "empty" "its" "trim")
(tome-slot range :role "range"
  "past" "until" "between")
(tome-slot slice
  "slice")
(tome-slot pasted
  "paste")
(tome-slot color :role "hat-color"
  "blue" "green" "red" "pink" "yellow" "navy" "apricot" "user color three"
  "user color four")
(tome-slot shape :role "hat-shape"
  "ex" "fox" "wing" "hole" "frame" "curve" "glim" "play" "cross" "bolt")
(tome-slot scope
  "full line" "line" "short block" "block" "code cell" "char"
  "sub sub section" "sub section" "sub paragraph" "sub" "token" "sentence"
  "file" "link" "left paint" "right paint" "short paint" "paint" "instance"
  "string" "pair" "round" "box" "curly" "diamond" "quad" "twin" "skis"
  "escaped round" "escaped box" "escaped quad" "escaped twin" "section"
  "part" "chapter" "paragraph" "environment" "command" "element" "tags"
  "start tag" "end tag")
(tome-slot codescope
  "funk name" "class name" "params" "funk" "arg" "statement" "class" "call"
  "comment" "lambda" "list" "map" "item" "key" "value" "name" "type"
  "condition" "identifier" "invoke" "branch" "if state" "regex" "unit"
  "selector" "attribute")
(tome-slot ordinal
  "first" "second" "third" "fourth" "fifth" "sixth" "seventh" "eighth"
  "ninth" "tenth" "eleventh" "twelfth" "thirteenth" "fourteenth" "fifteenth"
  "sixteenth" "seventeenth" "eighteenth" "nineteenth" "twentieth")
(tome-slot relative :role "relative"
  "next" "previous")
(tome-slot mark :role "mark"
  "this" "that" "source" "nothing" "clip" "primary" "mark" "yank" "match"
  "problem")
(tome-slot register :role "register"
  "register")
(tome-slot row
  "row" "up" "down")
(tome-slot longrow
  "long row")
(tome-slot side :role "side"
  "inside" "outside")
(tome-slot car :role "literal-character"
  "car")
(tome-slot numb :role "literal-number" :command ""
  "number")
(tome-slot formatter :command "dictate" :field "formatter"
  "say" "sentence" "title" "snake" "camel" "pascal" "dash" "constant"
  "all cap" "all down" "dotted" "dub string" "string" "dunder" "packed"
  "padded" "slasher" "conga" "smash" "trot" "proud" "leap")
(tome-slot reformatter :field "formatter"
  "capital" "unformat")
(tome-slot letter :command "key" :field "keys"
  "air" "bomb" "cap" "drum" "elm" "fine" "gust" "hush" "imp" "joy" "crunch"
  "lamp" "mike" "north" "ox" "pit" "queen" "ram" "sun" "trap" "urge" "van"
  "web" "lex" "yard" "zone")
(tome-slot symbol :command "key" :field "keys"
  "dot" "comma" "semi" "colon" "question" "bang" "star" "pound" "percent"
  "at sign" "amper" "minus" "equals" "plus" "tilde" "underscore" "left paren"
  "right paren" "left square" "right square" "left brace" "right brace"
  "left angle" "right angle" "slash" "backslash" "caret" "pipe" "quote"
  "double quote" "grave" "dollar")
(tome-slot special
  "special")
(tome-slot emacs :field "name")
(tome-slot abbreviation :field "name"
  "argument" "arguments" "attribute" "boolean" "buffer" "character"
  "configuration" "context" "database" "directory" "document" "environment"
  "error" "expression" "function" "index" "information" "initialize"
  "iterator" "length" "library" "maximum" "message" "minimum" "number"
  "object" "parameter" "pointer" "previous" "reference" "request" "response"
  "source" "temporary" "utilities" "value" "variable")
(tome-slot macro :field "text")
(tome-slot customaction :action t)
(tome-slot customcommand :command "")
(tome-slot customcount :command "")
(tome-slot customscope)
(tome-slot customplural :role "custom-plural")
(tome-slot custommark :role "mark")
(tome-slot every :role "every"
  "every")
(tome-slot grand :role "ancestor"
  "grand")
(tome-slot last :role "last"
  "last")
(tome-slot language :field "language"
  "python" "java script" "type script" "rust" "go lang" "c plus plus"
  "c sharp" "java" "ruby" "lua" "bash" "c s s" "c lang" "h t m l" "json"
  "yaml" "markdown" "emacs lisp" "kotlin" "p h p" "scala" "elixir" "r lang"
  "s q l")
(tome-slot modkey
  "control" "shift" "meta" "super")
(tome-slot arrow :command "key" :field "keys"
  "up" "down" "left" "right")
(tome-slot specialkey :command "key" :field "keys"
  "enter" "escape" "tab" "space" "wipe" "delete" "forward delete" "home"
  "end" "page up" "page down" "insert")
(tome-slot fkey :command "key" :field "keys"
  "f one" "f two" "f three" "f four" "f five" "f six" "f seven" "f eight"
  "f nine" "f ten" "f eleven" "f twelve")
(tome-slot typed :role "typed" :command "typed" :field "text"
  "new line" "double dash" "triple quote" "triple grave" "dot dot" "ellipsis"
  "comma and" "arrow" "dub arrow" "dot pie" "dot see" "dot see sharp"
  "dot c s s" "dot c s v" "dot h t m l" "dot jason" "dot java"
  "dot java script" "dot type script" "dot go lang" "dot mark down"
  "dot shell" "dot text" "dot toml" "dot log" "dot s v g" "dot tar")
(tome-slot pair :command "pair" :field "name"
  "round" "box" "curly" "diamond" "quad" "twin" "skis" "escaped round"
  "escaped box" "escaped quad" "escaped twin")
(tome-slot plural
  "full lines" "lines" "short blocks" "blocks" "code cells" "chars"
  "sub sub sections" "sub sections" "sub paragraphs" "subs" "tokens"
  "sentences" "files" "links" "left paints" "right paints" "short paints"
  "paints" "instances" "strings" "pairs" "rounds" "boxes" "curlies"
  "diamonds" "quads" "twins" "skis" "escaped rounds" "escaped boxes"
  "escaped quads" "escaped twins" "sections" "parts" "chapters" "paragraphs"
  "environments" "commands" "elements" "tags" "start tags" "end tags")
(tome-slot codeplural
  "funk names" "class names" "params" "funks" "args" "statements" "classes"
  "calls" "comments" "lambdas" "lists" "maps" "items" "keys" "values" "names"
  "types" "conditions" "identifiers" "invokes" "branches" "if states"
  "regexes" "units" "selectors" "attributes")
(tome-slot direction :role "direction"
  "forward" "backward")
(tome-slot zero
  "zero")
(tome-slot unit
  "one" "two" "three" "four" "five" "six" "seven" "eight" "nine")
(tome-slot teen
  "ten" "eleven" "twelve" "thirteen" "fourteen" "fifteen" "sixteen"
  "seventeen" "eighteen" "nineteen")
(tome-slot tens
  "twenty" "thirty" "forty" "fifty" "sixty" "seventy" "eighty" "ninety")
(tome-slot vertical :field "name"
  "up" "down")
(tome-slot horizontal :field "name"
  "left" "right")
(tome-slot lineunit :field "unit"
  "line" "lines")
(tome-slot textunit :field "unit"
  "word" "words" "character" "characters")
(tome-slot press :command "key"
  "press")
(tome-slot split
  "split")
(tome-slot rowcommand :command ""
  "split right" "split down" "split next" "split last" "split solo"
  "split max" "split rebalance" "split clear" "split flip" "tab next"
  "tab previous" "tab close" "tab open" "tab restore" "tab duplicate"
  "go tab final" "mark" "go back" "global go back" "rectangle kill"
  "rectangle copy" "rectangle yank" "rectangle open" "rectangle clear"
  "rectangle type" "rectangle mark" "rectangle number" "find next"
  "find last" "widen buffer" "debug start" "tutorial resume" "tutorial list"
  "command history" "help voxmacs" "help alphabet" "help symbols"
  "help formatters" "help scopes" "help keys" "help pairs" "help operators"
  "help reserved" "help snip")
(tome-slot countcommand :command ""
  "split grow" "split shrink" "split widen" "split narrow" "term left"
  "term right" "term up" "term down" "term kill" "transpose char"
  "transpose word" "transpose line" "transpose term" "transpose sentence")
(tome-slot lookup :command ""
  "describe function" "describe variable" "describe symbol" "customize face"
  "apropos" "manual" "find" "find back" "replace" "switch buffer" "occur"
  "help search")
(tome-slot search
  "seek")
(tome-slot searchback :role "backward"
  "seek back")
(tome-slot hatletter :copy-of letter)
(tome-slot hatzero :copy-of zero)
(tome-slot hatunit :copy-of unit)
(tome-slot hatsymbol :copy-of symbol)
(tome-slot hatspecial :copy-of special)
(tome-slot wake "wake up")

;;;; Rules

(tome-rule target (awake) :interface t :value tome-reader-target :role "list" :target ""
  (span (? "and" span (? "and" span (? "and" span)))))
(tome-rule span (awake) :role "span" :target ""
  ((? chain) line connective number)
  (primitive (? connective primitive))
  (connective primitive))
(tome-rule connective (awake) :role "connective"
  range
  (slice (? range)))
(tome-rule primitive (awake) :role "primitive"
  ((? chain) (? color) (? shape) hat)
  ((? chain) (? "this") split small)
  ((? chain) mark)
  ((? chain) custommark)
  ((? chain) register letter)
  ((? chain) line)
  chain
  ((? chain) car grapheme)
  ((? chain) numb number))
(tome-rule chain (awake) :role "modifiers"
  (mod (? mod (? mod))))
(tome-rule mod (awake)
  modifier
  (side "car" grapheme)
  kind
  (every kind)
  (grand kind)
  (ordinal kind)
  ((? ordinal) last kind)
  (nth range nth kind)
  ((? ordinal) relative kind)
  ((? every) small pkind (? direction))
  (kind direction)
  ((? every) ordinal small pkind)
  ((? every) last small pkind)
  ((? every) relative small pkind))
(tome-rule nth (awake) :role "ordinal-or-last"
  ordinal
  ((? ordinal) last))
(tome-rule kind (awake) :role "scope" :versioned t
  scope
  customscope
  ("glyph" grapheme))
(tome-rule kind (code-scopes) :role "scope" :versioned t
  scope
  codescope
  customscope
  ("glyph" grapheme))
(tome-rule pkind (awake) :role "plural-scope" :versioned t
  plural
  customplural)
(tome-rule pkind (code-scopes) :role "plural-scope" :versioned t
  plural
  codeplural
  customplural)
(tome-rule line (awake) :role "line"
  (row small)
  (longrow number))
(tome-rule small (awake dictation) :field "count"
  zero
  unit
  teen
  (tens (? unit)))
(tome-rule number (awake) :field "text"
  (unit "hundred" (? small))
  (small (? small (? small))))
(tome-rule grapheme (awake) :role "character"
  letter
  zero
  unit
  symbol
  special)
(tome-rule hat (awake) :role "hat"
  hatletter
  hatzero
  hatunit
  hatsymbol
  hatspecial)
(tome-rule unmodified (awake dictation)
  letter
  zero
  unit
  symbol
  arrow
  specialkey
  fkey)
(tome-rule mods (awake dictation) :field "keys"
  (modkey (? modkey (? modkey))))
(tome-rule key (awake dictation)
  ((? mods) unmodified))
(tome-rule keys (awake dictation) :role "keys" :field "keys"
  (key (? key (? key))))
(tome-rule letters (awake dictation) :role "spelling" :field "text"
  (letter (? letter (? letter (? letter (? letter (? letter (? letter (? letter (? letter (? letter)))))))))))
(tome-rule chord (awake) :command "key" :field "keys"
  (mods unmodified))
(tome-rule found (awake) :target "text"
  ((? chain) search)
  ((? chain) searchback))

;;;; Templates

;;; awake

(tome-template awake (action target))
(tome-template awake (transfer target (? position target)))
(tome-template awake (exchange span "with" span) :plain ("with"))
(tome-template awake (paste position target))
(tome-template awake (drag (? target)))
(tome-template awake (pair wrap target))
(tome-template awake (void wrap target))
(tome-template awake (snippet snipwrap target))
(tome-template awake (funkwrap codefunction target))
(tome-template awake (annowrap annotation target))
(tome-template awake (snip snippet (? position target)))
(tome-template awake (callaction target (? "on" target)) :plain ("on"))
(tome-template awake (customaction target))
(tome-template awake (action found text))
(tome-template awake (transfer found text))
(tome-template awake (transfer target position found text))
(tome-template awake (paste position found text))
(tome-template awake (customaction found text))
(tome-template awake (exchange span "with" found text) :plain ("with"))
(tome-template awake (drag found text))
(tome-template awake (pair wrap found text))
(tome-template awake (void wrap found text))
(tome-template awake (snippet snipwrap found text))
(tome-template awake (funkwrap codefunction found text))
(tome-template awake (annowrap annotation found text))
(tome-template awake (snip snippet position found text))
(tome-template awake (callaction found text))
(tome-template awake (callaction target "on" found text) :plain ("on"))
(tome-template awake (reformat formatter "at" found text) :plain ("at"))
(tome-template awake (reformat reformatter "at" found text) :plain ("at"))
(tome-template awake (customcommand))
(tome-template awake (customcount (? small)))
(tome-template awake (reformat formatter "at" target) :plain ("at"))
(tome-template awake (reformat reformatter "at" target) :plain ("at"))
(tome-template awake ("scratch that"))
(tome-template awake ("redo that"))
(tome-template awake ("go ahead"))
(tome-template awake ("cancel"))
(tome-template awake ("clear language mode"))
(tome-template awake ("run" emacs))
(tome-template awake ("force" language))
(tome-template awake (numb number))
(tome-template awake (small "times"))
(tome-template awake ("repeat that" (? small (? "times"))))
(tome-template awake ("twice"))
(tome-template awake ("again"))
(tome-template awake ("cancel cancel") :plain ("cancel cancel"))
(tome-template awake (letter))
(tome-template awake (symbol))
(tome-template awake (arrow))
(tome-template awake (specialkey))
(tome-template awake (fkey))
(tome-template awake (chord))
(tome-template awake (press keys))
(tome-template awake (press mods))
(tome-template awake ("spell" letters))
(tome-template awake ("ship" letters))
(tome-template awake (typed))
(tome-template awake (pair))
(tome-template awake ("brief" abbreviation))
(tome-template awake ("date insert"))
(tome-template awake ("timestamp insert"))
(tome-template awake ("padding"))
(tome-template awake ("pad" symbol))
(tome-template awake ("macro record"))
(tome-template awake ("macro stop"))
(tome-template awake ("macro play" (? macro)))
(tome-template awake ("macro save" "as" text) :plain ("as"))
(tome-template awake (rowcommand))
(tome-template awake (countcommand (? small)))
(tome-template awake (lookup text))
(tome-template awake ("go split" small))
(tome-template awake ("go tab" small))
(tome-template awake ("tutorial" small))
(tome-template awake ("scroll up" (? small)))
(tome-template awake ("scroll down" (? small)))
(tome-template awake ("prefix" (? small)))
(tome-template awake ("dictation mode"))
(tome-template awake ("mixed mode"))
(tome-template awake ("math" operator))
(tome-template awake ("is" comparison))
(tome-template awake ("put" keyword))
(tome-template awake ("type" codetype))
(tome-template awake ("returns" codetype))
(tome-template awake ("funky" text))
(tome-template awake ("is type" codetype))
(tome-template awake ("cast to" codetype))
(tome-template awake (phrase))
(tome-template awake ("funk" codefunction))
(tome-template awake ("dot" codemethod))
(tome-template awake ("import" library))
(tome-template awake ("include" library))
(tome-template awake ("anno" annotation))
(tome-template awake ("raise" exception))
(tome-template awake ("except" exception))
(tome-template awake (formatter pasted))
(tome-template awake (formatter text))

;;; dictation

(tome-template dictation ("command mode"))
(tome-template dictation ("dictation mode"))
(tome-template dictation ("mixed mode"))
(tome-template dictation ("scratch that"))
(tome-template dictation (press keys))
(tome-template dictation (press mods))
(tome-template dictation ("capital"))
(tome-template dictation ("no cap"))
(tome-template dictation ("no space"))
(tome-template dictation ("capital that"))
(tome-template dictation ("no cap that"))
(tome-template dictation ("no space that"))
(tome-template dictation ("go" vertical small lineunit))
(tome-template dictation ("go" horizontal small textunit))
(tome-template dictation ("select" horizontal small textunit))
(tome-template dictation ("clear" horizontal small textunit))
(tome-template dictation ("go line start"))
(tome-template dictation ("go line end"))
(tome-template dictation ("scratch selection"))
(tome-template dictation ("select that"))
(tome-template dictation ("before that"))
(tome-template dictation ("spell that" (? formatter) letters))
(tome-template dictation ("format selection" formatter))
(tome-template dictation ("recent list"))
(tome-template dictation ("recent repeat" small))
(tome-template dictation ("recent copy" small))
(tome-template dictation ("copy to vocabulary"))
(tome-template dictation ("copy to vocabulary" "as" text) :plain ("as"))
(tome-template dictation ("copy to replacements" "as" text) :plain ("as"))
(tome-template dictation ("formatted" formatter text) :plain ("formatted"))
(tome-template dictation ("escape" text) :plain ("escape"))
(tome-template dictation (text))

(provide 'tome-vocabulary)
;;; tome-vocabulary.el ends here
