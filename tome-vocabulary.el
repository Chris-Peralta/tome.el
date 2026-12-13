;;; tome-vocabulary.el --- The Tome grammar -*- lexical-binding: t -*-

;; SPDX-License-Identifier: AGPL-3.0-or-later

;;; Commentary:

;; Every word, rule and template Tome recognizes, as phony rules
;; (see `incant-phony.el').  grammar/vocabulary.json is written from
;; these by tools/phony-export.sh; edit them here, then run it.
;;
;; A slot is a list of words; a rule names alternatives of slots, other
;; rules and plain words; a template is a command.  In a template, a
;; string is a renamable literal unless :plain lists it; `text' stands
;; for any words and ends a template.  Meanings (:action, :command,
;; :field, :target) say what the words a slot or rule matches mean.

;;; Code:

(require 'incant-phony)

(incant-vocabulary-data
 :module tome
 :prefix "tome-"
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

(incant-slot action :action t
  "take" "chuck" "front" "post" "change" "clone" "drink" "pour" "place"
  "copy" "carve" "comment" "indent" "dedent" "join" "break" "drop" "float"
  "puff" "clone up" "give" "increment" "decrement" "arrange" "shuffle"
  "reverse" "extend" "extend front" "extend post" "crown" "center" "bottom"
  "collapse" "unfold" "flash" "highlight" "follow" "scout" "scout all"
  "define" "reference" "hover" "type deaf" "relabel" "quick fix" "extract"
  "narrow" "tidy" "fuse" "break point" "clear break point" "snip make"
  "phones")
(incant-slot transfer :action t
  "bring" "move")
(incant-slot exchange :action t
  "swap")
(incant-slot paste :action t
  "paste")
(incant-slot drag :action t
  "drag up" "drag down")
(incant-slot wrap :action t
  "wrap" "repack")
(incant-slot snipwrap :action t
  "wrap")
(incant-slot snip :action t
  "snip")
(incant-slot snippet :field "snippet")
(incant-slot operator :field "name"
  "address of" "and" "bit and" "bit ex or" "bit not" "bit or" "decrement"
  "dereference" "divide" "divide equals" "equals" "floor divide" "increment"
  "lambda" "left shift" "minus" "minus equals" "mod" "mod equals" "not" "or"
  "pipe" "plus" "plus equals" "power" "right shift" "subscript" "times"
  "times equals")
(incant-slot comparison :field "name"
  "equal" "greater" "greater or equal" "in" "less" "less or equal" "like"
  "none" "not equal" "not in" "not none" "weak equal" "weak not equal")
(incant-slot keyword :field "name"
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
(incant-slot codetype :field "name"
  "any" "array" "big integer" "boolean" "box" "byte" "byte array" "bytes"
  "callable" "character" "complex" "date" "decimal" "dictionary" "double"
  "error" "float" "frozen set" "hash" "hash map" "hash set" "integer"
  "iterable" "list" "long" "map" "mixed" "never" "no return" "none" "nothing"
  "number" "object" "option" "result" "rune" "sequence" "set" "short" "size"
  "slice" "string" "symbol" "text" "timestamp" "tuple" "undefined" "union"
  "unit" "unknown" "unsigned" "var char" "vector" "void")
(incant-slot phrase :command "phrase" :field "name"
  "block comment" "borrow" "borrow mutable" "code block" "dock comment"
  "dunder in it" "from import" "heading five" "heading four" "heading one"
  "heading six" "heading three" "heading two" "if err" "if let error"
  "if let okay" "if let some" "self dot" "turbo fish")
(incant-slot codefunction :field "name"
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
(incant-slot codemethod :field "name"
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
(incant-slot library :field "name"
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
(incant-slot annotation :field "name"
  "abstract method" "allow" "assert" "assert equal" "assert not equal"
  "cache" "class method" "concatenate" "config test" "data class" "debug"
  "deprecated" "derive" "error" "error print line" "format"
  "functional interface" "info" "macro rules" "maybe unused" "no discard"
  "obsolete" "override" "panic" "print" "print line" "property"
  "serializable" "static method" "suppress warnings" "test" "to do" "vector"
  "warning" "wraps")
(incant-slot exception :field "name"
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
(incant-slot funkwrap :action t
  "funk wrap")
(incant-slot annowrap :action t
  "anno wrap")
(incant-slot void :field "name"
  "void")
(incant-slot callaction :action t
  "call")
(incant-slot reformat :action t
  "format")
(incant-slot position :field "position"
  "to" "after" "before")
(incant-slot modifier :role "simple-modifier"
  "head" "tail" "inside" "bounds" "leading" "trailing" "just" "visible"
  "start of" "end of" "content" "empty" "its" "trim")
(incant-slot range :role "range"
  "past" "until" "between")
(incant-slot slice
  "slice")
(incant-slot pasted
  "paste")
(incant-slot color :role "hat-color"
  "blue" "green" "red" "pink" "yellow" "navy" "apricot" "user color three"
  "user color four")
(incant-slot shape :role "hat-shape"
  "ex" "fox" "wing" "hole" "frame" "curve" "glim" "play" "cross" "bolt")
(incant-slot scope
  "full line" "line" "short block" "block" "code cell" "char"
  "sub sub section" "sub section" "sub paragraph" "sub" "token" "sentence"
  "file" "link" "left paint" "right paint" "short paint" "paint" "instance"
  "string" "pair" "round" "box" "curly" "diamond" "quad" "twin" "skis"
  "escaped round" "escaped box" "escaped quad" "escaped twin" "section"
  "part" "chapter" "paragraph" "environment" "command" "element" "tags"
  "start tag" "end tag")
(incant-slot codescope
  "funk name" "class name" "params" "funk" "arg" "statement" "class" "call"
  "comment" "lambda" "list" "map" "item" "key" "value" "name" "type"
  "condition" "identifier" "invoke" "branch" "if state" "regex" "unit"
  "selector" "attribute")
(incant-slot ordinal
  "first" "second" "third" "fourth" "fifth" "sixth" "seventh" "eighth"
  "ninth" "tenth" "eleventh" "twelfth" "thirteenth" "fourteenth" "fifteenth"
  "sixteenth" "seventeenth" "eighteenth" "nineteenth" "twentieth")
(incant-slot relative :role "relative"
  "next" "previous")
(incant-slot mark :role "mark"
  "this" "that" "source" "nothing" "clip" "primary" "mark" "yank" "match"
  "problem")
(incant-slot register :role "register"
  "register")
(incant-slot row
  "row" "up" "down")
(incant-slot longrow
  "long row")
(incant-slot side :role "side"
  "inside" "outside")
(incant-slot car :role "literal-character"
  "car")
(incant-slot numb :role "literal-number" :command ""
  "number")
(incant-slot formatter :command "dictate" :field "formatter"
  "say" "sentence" "title" "snake" "camel" "pascal" "dash" "constant"
  "all cap" "all down" "dotted" "dub string" "string" "dunder" "packed"
  "padded" "slasher" "conga" "smash" "trot" "proud" "leap")
(incant-slot reformatter :field "formatter"
  "capital" "unformat")
(incant-slot letter :command "key" :field "keys"
  "air" "bomb" "cap" "drum" "elm" "fine" "gust" "hush" "imp" "joy" "crunch"
  "lamp" "mike" "north" "ox" "pit" "queen" "ram" "sun" "trap" "urge" "van"
  "web" "lex" "yard" "zone")
(incant-slot symbol :command "key" :field "keys"
  "dot" "comma" "semi" "colon" "question" "bang" "star" "pound" "percent"
  "at sign" "amper" "minus" "equals" "plus" "tilde" "underscore" "left paren"
  "right paren" "left square" "right square" "left brace" "right brace"
  "left angle" "right angle" "slash" "backslash" "caret" "pipe" "quote"
  "double quote" "grave" "dollar")
(incant-slot special
  "special")
(incant-slot emacs :field "name")
(incant-slot abbreviation :field "name"
  "argument" "arguments" "attribute" "boolean" "buffer" "character"
  "configuration" "context" "database" "directory" "document" "environment"
  "error" "expression" "function" "index" "information" "initialize"
  "iterator" "length" "library" "maximum" "message" "minimum" "number"
  "object" "parameter" "pointer" "previous" "reference" "request" "response"
  "source" "temporary" "utilities" "value" "variable")
(incant-slot macro :field "text")
(incant-slot customaction :action t)
(incant-slot customcommand :command "")
(incant-slot customcount :command "")
(incant-slot customscope)
(incant-slot customplural :role "custom-plural")
(incant-slot custommark :role "mark")
(incant-slot every :role "every"
  "every")
(incant-slot grand :role "ancestor"
  "grand")
(incant-slot last :role "last"
  "last")
(incant-slot language :field "language"
  "python" "java script" "type script" "rust" "go lang" "c plus plus"
  "c sharp" "java" "ruby" "lua" "bash" "c s s" "c lang" "h t m l" "json"
  "yaml" "markdown" "emacs lisp" "kotlin" "p h p" "scala" "elixir" "r lang"
  "s q l")
(incant-slot modkey
  "control" "shift" "meta" "super")
(incant-slot arrow :command "key" :field "keys"
  "up" "down" "left" "right")
(incant-slot specialkey :command "key" :field "keys"
  "enter" "escape" "tab" "space" "wipe" "delete" "forward delete" "home"
  "end" "page up" "page down" "insert")
(incant-slot fkey :command "key" :field "keys"
  "f one" "f two" "f three" "f four" "f five" "f six" "f seven" "f eight"
  "f nine" "f ten" "f eleven" "f twelve")
(incant-slot typed :role "typed" :command "typed" :field "text"
  "new line" "double dash" "triple quote" "triple grave" "dot dot" "ellipsis"
  "comma and" "arrow" "dub arrow" "dot pie" "dot see" "dot see sharp"
  "dot c s s" "dot c s v" "dot h t m l" "dot jason" "dot java"
  "dot java script" "dot type script" "dot go lang" "dot mark down"
  "dot shell" "dot text" "dot toml" "dot log" "dot s v g" "dot tar")
(incant-slot pair :command "pair" :field "name"
  "round" "box" "curly" "diamond" "quad" "twin" "skis" "escaped round"
  "escaped box" "escaped quad" "escaped twin")
(incant-slot plural
  "full lines" "lines" "short blocks" "blocks" "code cells" "chars"
  "sub sub sections" "sub sections" "sub paragraphs" "subs" "tokens"
  "sentences" "files" "links" "left paints" "right paints" "short paints"
  "paints" "instances" "strings" "pairs" "rounds" "boxes" "curlies"
  "diamonds" "quads" "twins" "skis" "escaped rounds" "escaped boxes"
  "escaped quads" "escaped twins" "sections" "parts" "chapters" "paragraphs"
  "environments" "commands" "elements" "tags" "start tags" "end tags")
(incant-slot codeplural
  "funk names" "class names" "params" "funks" "args" "statements" "classes"
  "calls" "comments" "lambdas" "lists" "maps" "items" "keys" "values" "names"
  "types" "conditions" "identifiers" "invokes" "branches" "if states"
  "regexes" "units" "selectors" "attributes")
(incant-slot direction :role "direction"
  "forward" "backward")
(incant-slot zero
  "zero")
(incant-slot unit
  "one" "two" "three" "four" "five" "six" "seven" "eight" "nine")
(incant-slot teen
  "ten" "eleven" "twelve" "thirteen" "fourteen" "fifteen" "sixteen"
  "seventeen" "eighteen" "nineteen")
(incant-slot tens
  "twenty" "thirty" "forty" "fifty" "sixty" "seventy" "eighty" "ninety")
(incant-slot vertical :field "name"
  "up" "down")
(incant-slot horizontal :field "name"
  "left" "right")
(incant-slot lineunit :field "unit"
  "line" "lines")
(incant-slot textunit :field "unit"
  "word" "words" "character" "characters")
(incant-slot press :command "key"
  "press")
(incant-slot split
  "split")
(incant-slot rowcommand :command ""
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
(incant-slot countcommand :command ""
  "split grow" "split shrink" "split widen" "split narrow" "term left"
  "term right" "term up" "term down" "term kill" "transpose char"
  "transpose word" "transpose line" "transpose term" "transpose sentence")
(incant-slot lookup :command ""
  "describe function" "describe variable" "describe symbol" "customize face"
  "apropos" "manual" "find" "find back" "replace" "switch buffer" "occur"
  "help search")
(incant-slot search
  "seek")
(incant-slot searchback :role "backward"
  "seek back")
(incant-slot hatletter :copy-of letter)
(incant-slot hatzero :copy-of zero)
(incant-slot hatunit :copy-of unit)
(incant-slot hatsymbol :copy-of symbol)
(incant-slot hatspecial :copy-of special)
(incant-slot wake "wake up")

;;;; Rules

(incant-rule target (awake) :interface t :value tome-reader-target :role "list" :target ""
  (span (? "and" span (? "and" span (? "and" span)))))
(incant-rule span (awake) :role "span" :target ""
  ((? chain) line connective number)
  (primitive (? connective primitive))
  (connective primitive))
(incant-rule connective (awake) :role "connective"
  range
  (slice (? range)))
(incant-rule primitive (awake) :role "primitive"
  ((? chain) (? color) (? shape) hat)
  ((? chain) (? "this") split small)
  ((? chain) mark)
  ((? chain) custommark)
  ((? chain) register letter)
  ((? chain) line)
  chain
  ((? chain) car grapheme)
  ((? chain) numb number))
(incant-rule chain (awake) :role "modifiers"
  (mod (? mod (? mod))))
(incant-rule mod (awake)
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
(incant-rule nth (awake) :role "ordinal-or-last"
  ordinal
  ((? ordinal) last))
(incant-rule kind (awake) :role "scope" :versioned t
  scope
  customscope
  ("glyph" grapheme))
(incant-rule kind (code-scopes) :role "scope" :versioned t
  scope
  codescope
  customscope
  ("glyph" grapheme))
(incant-rule pkind (awake) :role "plural-scope" :versioned t
  plural
  customplural)
(incant-rule pkind (code-scopes) :role "plural-scope" :versioned t
  plural
  codeplural
  customplural)
(incant-rule line (awake) :role "line"
  (row small)
  (longrow number))
(incant-rule small (awake dictation) :field "count"
  zero
  unit
  teen
  (tens (? unit)))
(incant-rule number (awake) :field "text"
  (unit "hundred" (? small))
  (small (? small (? small))))
(incant-rule grapheme (awake) :role "character"
  letter
  zero
  unit
  symbol
  special)
(incant-rule hat (awake) :role "hat"
  hatletter
  hatzero
  hatunit
  hatsymbol
  hatspecial)
(incant-rule unmodified (awake dictation)
  letter
  zero
  unit
  symbol
  arrow
  specialkey
  fkey)
(incant-rule mods (awake dictation) :field "keys"
  (modkey (? modkey (? modkey))))
(incant-rule key (awake dictation)
  ((? mods) unmodified))
(incant-rule keys (awake dictation) :role "keys" :field "keys"
  (key (? key (? key))))
(incant-rule letters (awake dictation) :role "spelling" :field "text"
  (letter (? letter (? letter (? letter (? letter (? letter (? letter (? letter (? letter (? letter)))))))))))
(incant-rule chord (awake) :command "key" :field "keys"
  (mods unmodified))
(incant-rule found (awake) :target "text"
  ((? chain) search)
  ((? chain) searchback))

;;;; Templates

;;; awake

(incant-template awake (action target))
(incant-template awake (transfer target (? position target)))
(incant-template awake (exchange span "with" span) :plain ("with"))
(incant-template awake (paste position target))
(incant-template awake (drag (? target)))
(incant-template awake (pair wrap target))
(incant-template awake (void wrap target))
(incant-template awake (snippet snipwrap target))
(incant-template awake (funkwrap codefunction target))
(incant-template awake (annowrap annotation target))
(incant-template awake (snip snippet (? position target)))
(incant-template awake (callaction target (? "on" target)) :plain ("on"))
(incant-template awake (customaction target))
(incant-template awake (action found text))
(incant-template awake (transfer found text))
(incant-template awake (transfer target position found text))
(incant-template awake (paste position found text))
(incant-template awake (customaction found text))
(incant-template awake (exchange span "with" found text) :plain ("with"))
(incant-template awake (drag found text))
(incant-template awake (pair wrap found text))
(incant-template awake (void wrap found text))
(incant-template awake (snippet snipwrap found text))
(incant-template awake (funkwrap codefunction found text))
(incant-template awake (annowrap annotation found text))
(incant-template awake (snip snippet position found text))
(incant-template awake (callaction found text))
(incant-template awake (callaction target "on" found text) :plain ("on"))
(incant-template awake (reformat formatter "at" found text) :plain ("at"))
(incant-template awake (reformat reformatter "at" found text) :plain ("at"))
(incant-template awake (customcommand))
(incant-template awake (customcount (? small)))
(incant-template awake (reformat formatter "at" target) :plain ("at"))
(incant-template awake (reformat reformatter "at" target) :plain ("at"))
(incant-template awake ("scratch that"))
(incant-template awake ("redo that"))
(incant-template awake ("go ahead"))
(incant-template awake ("cancel"))
(incant-template awake ("clear language mode"))
(incant-template awake ("run" emacs))
(incant-template awake ("force" language))
(incant-template awake (numb number))
(incant-template awake (small "times"))
(incant-template awake ("repeat that" (? small (? "times"))))
(incant-template awake ("twice"))
(incant-template awake ("again"))
(incant-template awake ("cancel cancel") :plain ("cancel cancel"))
(incant-template awake (letter))
(incant-template awake (symbol))
(incant-template awake (arrow))
(incant-template awake (specialkey))
(incant-template awake (fkey))
(incant-template awake (chord))
(incant-template awake (press keys))
(incant-template awake (press mods))
(incant-template awake ("spell" letters))
(incant-template awake ("ship" letters))
(incant-template awake (typed))
(incant-template awake (pair))
(incant-template awake ("brief" abbreviation))
(incant-template awake ("date insert"))
(incant-template awake ("timestamp insert"))
(incant-template awake ("padding"))
(incant-template awake ("pad" symbol))
(incant-template awake ("macro record"))
(incant-template awake ("macro stop"))
(incant-template awake ("macro play" (? macro)))
(incant-template awake ("macro save" "as" text) :plain ("as"))
(incant-template awake (rowcommand))
(incant-template awake (countcommand (? small)))
(incant-template awake (lookup text))
(incant-template awake ("go split" small))
(incant-template awake ("go tab" small))
(incant-template awake ("tutorial" small))
(incant-template awake ("scroll up" (? small)))
(incant-template awake ("scroll down" (? small)))
(incant-template awake ("prefix" (? small)))
(incant-template awake ("dictation mode"))
(incant-template awake ("mixed mode"))
(incant-template awake ("math" operator))
(incant-template awake ("is" comparison))
(incant-template awake ("put" keyword))
(incant-template awake ("type" codetype))
(incant-template awake ("returns" codetype))
(incant-template awake ("funky" text))
(incant-template awake ("is type" codetype))
(incant-template awake ("cast to" codetype))
(incant-template awake (phrase))
(incant-template awake ("funk" codefunction))
(incant-template awake ("dot" codemethod))
(incant-template awake ("import" library))
(incant-template awake ("include" library))
(incant-template awake ("anno" annotation))
(incant-template awake ("raise" exception))
(incant-template awake ("except" exception))
(incant-template awake (formatter pasted))
(incant-template awake (formatter text))

;;; dictation

(incant-template dictation ("command mode"))
(incant-template dictation ("dictation mode"))
(incant-template dictation ("mixed mode"))
(incant-template dictation ("scratch that"))
(incant-template dictation (press keys))
(incant-template dictation (press mods))
(incant-template dictation ("capital"))
(incant-template dictation ("no cap"))
(incant-template dictation ("no space"))
(incant-template dictation ("capital that"))
(incant-template dictation ("no cap that"))
(incant-template dictation ("no space that"))
(incant-template dictation ("go" vertical small lineunit))
(incant-template dictation ("go" horizontal small textunit))
(incant-template dictation ("select" horizontal small textunit))
(incant-template dictation ("clear" horizontal small textunit))
(incant-template dictation ("go line start"))
(incant-template dictation ("go line end"))
(incant-template dictation ("scratch selection"))
(incant-template dictation ("select that"))
(incant-template dictation ("before that"))
(incant-template dictation ("spell that" (? formatter) letters))
(incant-template dictation ("format selection" formatter))
(incant-template dictation ("recent list"))
(incant-template dictation ("recent repeat" small))
(incant-template dictation ("recent copy" small))
(incant-template dictation ("copy to vocabulary"))
(incant-template dictation ("copy to vocabulary" "as" text) :plain ("as"))
(incant-template dictation ("copy to replacements" "as" text) :plain ("as"))
(incant-template dictation ("formatted" formatter text) :plain ("formatted"))
(incant-template dictation ("escape" text) :plain ("escape"))
(incant-template dictation (text))

(provide 'tome-vocabulary)
;;; tome-vocabulary.el ends here
