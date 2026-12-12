package main

import (
	"encoding/json"
	"os"
	"path/filepath"
	"slices"
	"strings"
	"testing"
)

func setsDir(t *testing.T, sets []map[string]any) string {
	t.Helper()
	dir := t.TempDir()
	os.Mkdir(filepath.Join(dir, "testdata"), 0o755)
	data, _ := json.Marshal(sets)
	if err := os.WriteFile(filepath.Join(dir, "testdata", "sets.json"), data, 0o600); err != nil {
		t.Fatal(err)
	}
	return dir
}

func TestCheckSets(t *testing.T) {
	var sets []map[string]any
	for name := range scriptWriters {
		sets = append(sets, map[string]any{"name": name})
	}
	sampled := map[string]any{"name": "sampled", "sample": map[string]any{"per_entry": 1}}
	if err := checkSets(setsDir(t, append(slices.Clone(sets), sampled))); err != nil {
		t.Errorf("every set written or sampled: %v", err)
	}
	err := checkSets(setsDir(t, append(slices.Clone(sets[1:]), map[string]any{"name": "neither"})))
	if err == nil || !strings.Contains(err.Error(), "set neither") || !strings.Contains(err.Error(), "writer "+sets[0]["name"].(string)) {
		t.Errorf("a set with neither and a writer unlisted: %v", err)
	}
}
