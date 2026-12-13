// Command scripts writes the scripts of Tome's sets that need code;
// Incant's testaudio writes those with a sample, and renders them all.
//
//	go run ./tools/scripts NAME   write testdata/NAME-script.json
//	go run ./tools/scripts check  every set has a writer here or a sample
package main

import (
	"errors"
	"flag"
	"fmt"
	"log"
	"maps"
	"os"
	"slices"
	"strings"

	"github.com/Chris-Peralta/incant/testset"
)

var (
	commands = flag.String("dir", ".", "Tome's directory")
	seed     = flag.Int64("seed", 20261107, "random seed")
)

// scriptWriters write each set of testdata/sets.json that has no sample.
var scriptWriters = map[string]func() error{
	"commands":  writeScript,
	"run":       writeRunScript,
	"marks":     writeMarksScript,
	"marks2":    writeMarks2Script,
	"transfer":  writeTransferScript,
	"lists":     writeListsScript,
	"scopes":    func() error { return writeScopesScript("scopes-script", scopesWords, scopesPerWord) },
	"scopes2":   func() error { return writeScopesScript("scopes2-script", scopes2Words, scopes2PerWord) },
	"scopes3":   func() error { return writeScopesScript("scopes3-script", scopes3Words, scopes3PerWord) },
	"counts":    writeCountsScript,
	"keys":      writeKeysScript,
	"dictate":   writeDictationScript,
	"modes":     writeModesScript,
	"windows":   writeWindowsScript,
	"families":  writeFamiliesScript,
	"edits":     func() error { return writeEditsScript("edits-script") },
	"edits2":    func() error { return writeEditsScript("edits2-script") },
	"edits3":    func() error { return writeEditsScript("edits3-script") },
	"edits4":    writeEdits4Script,
	"edits5":    writeEdits5Script,
	"chains":    writeChainsScript,
	"ranges":    writeRangesScript,
	"edits8":    writeEdits8Script,
	"enders":    writeEndersScript,
	"freewords": writeFreeWordsScript,
}

func main() {
	log.SetFlags(0)
	flag.Usage = func() {
		fmt.Fprintln(os.Stderr, "usage: scripts [flags] NAME|check")
		flag.PrintDefaults()
	}
	flag.Parse()
	if flag.NArg() != 1 {
		flag.Usage()
		os.Exit(2)
	}
	name := flag.Arg(0)
	var err error
	if name == "check" {
		err = checkSets(*commands)
	} else if w := scriptWriters[name]; w != nil {
		err = w()
	} else {
		err = fmt.Errorf("no writer for set %q; a set with a sample is written by Incant's testaudio", name)
	}
	if err != nil {
		log.Fatal(err)
	}
}

// checkSets checks each set of the sets file under dir has a script
// writer or a sample, not both, and each writer a set.
func checkSets(dir string) error {
	sets, err := testset.ReadSets(dir)
	if err != nil {
		return err
	}
	var problems []string
	listed := map[string]bool{}
	for _, s := range sets {
		listed[s.Name] = true
		if (scriptWriters[s.Name] == nil) == (s.Sample == nil) {
			problems = append(problems, fmt.Sprintf("set %s needs a script writer or a sample, not both", s.Name))
		}
	}
	for _, name := range slices.Sorted(maps.Keys(scriptWriters)) {
		if !listed[name] {
			problems = append(problems, fmt.Sprintf("script writer %s is not in testdata/sets.json", name))
		}
	}
	if problems != nil {
		return errors.New(strings.Join(problems, "\n"))
	}
	return nil
}
