// Command ns writes a copy of the packages with the namespace of their paths
// changed, for a deploy build.
//
// The repository keeps short placeholder paths (gno.land/p/cutloose/... and
// gno.land/r/cutloose/...). A chain only lets an address publish under its own
// namespace, so a deploy build needs gno.land/p/<namespace>/... and
// gno.land/r/<namespace>/... instead. ns copies p/, r/ and tests/ into a new
// directory, rewrites every path in gnomod files, imports, filetests and
// strings, and with -verify runs the whole test suite on the copy.
//
// The stored objects of a filetest carry the hash of the package path in their
// IDs, so the golden "Realm:" sections of the copy can not match the source.
// With -verify ns refreshes them in the copy only, and then insists that every
// "Output:" section is unchanged from the source: the rules still behave the
// same under the new names.
//
// -version has no default: a deploy that forgets it would publish under the
// wrong paths for good. The test-only realm under tests/ is copied only to run
// the tests on the copy, and is removed again, so a deploy directory never
// holds it. At the end ns prints the two package paths and the directory of
// each, the only two things a deploy publishes.
//
// Usage, from the repository root:
//
//	go build -o ns ./tools/ns   (from inside tools/ns)
//	ns -to g1... -version v1 -out /tmp/deploy -verify
package main

import (
	"flag"
	"fmt"
	"io/fs"
	"os"
	"os/exec"
	"path/filepath"
	"regexp"
	"strings"
)

var (
	from   = flag.String("from", "cutloose", "placeholder namespace used in the repository")
	to     = flag.String("to", "", "namespace to deploy under (an address such as g1...)")
	src    = flag.String("src", ".", "repository root")
	out    = flag.String("out", "", "directory to write the rewritten copy to (must not exist)")
	verify = flag.Bool("verify", false, "run gno test on the copy and compare filetest outputs with the source")
	gnoBin = flag.String("gno", "gno", "gno command")
	ver    = flag.String("version", "", "version suffix of the deployed paths (rigging/v1, cutloose/v1, ...); required")
)

var namespace = regexp.MustCompile(`^[a-z0-9_]+$`)
var version = regexp.MustCompile(`^v[0-9]+$`)

// pkgVersion matches the version suffix of the program's own package paths.
var pkgVersion = regexp.MustCompile(`/(rigging|cutloose|fixture)/v0\b`)

func main() {
	flag.Parse()
	if err := run(); err != nil {
		fmt.Fprintln(os.Stderr, "FAIL:", err)
		os.Exit(1)
	}
}

func run() error {
	if *to == "" || *out == "" || *ver == "" {
		return fmt.Errorf("-to, -out and -version are all required (there is no default version)")
	}
	if !namespace.MatchString(*to) || !namespace.MatchString(*from) {
		return fmt.Errorf("a namespace is lowercase letters, digits and underscores")
	}
	if !version.MatchString(*ver) {
		return fmt.Errorf("a version looks like v0, v1, v2")
	}
	if _, err := os.Stat(*out); err == nil {
		return fmt.Errorf("%s exists already", *out)
	}
	// the short forms cover both the import paths (gno.land/p/...) and the
	// realm's own links as gnoweb writes them (/r/...)
	pairs := []struct{ old, new string }{
		{"/p/" + *from + "/", "/p/" + *to + "/"},
		{"/r/" + *from + "/", "/r/" + *to + "/"},
	}
	rewrite := func(text string) string {
		for _, p := range pairs {
			text = strings.ReplaceAll(text, p.old, p.new)
		}
		if *ver != "v0" {
			text = pkgVersion.ReplaceAllString(text, "/$1/"+*ver)
		}
		return text
	}
	files, changed := 0, 0
	tops := []string{"p", "r"}
	if *verify {
		tops = append(tops, "tests") // only to run the tests on the copy
	}
	for _, top := range tops {
		root := filepath.Join(*src, top)
		err := filepath.WalkDir(root, func(path string, d fs.DirEntry, err error) error {
			if err != nil || d.IsDir() {
				return err
			}
			rel, _ := filepath.Rel(*src, path)
			data, err := os.ReadFile(path)
			if err != nil {
				return err
			}
			text := rewrite(string(data))
			if text != string(data) {
				changed++
			}
			files++
			dst := filepath.Join(*out, rel)
			if err := os.MkdirAll(filepath.Dir(dst), 0o755); err != nil {
				return err
			}
			return os.WriteFile(dst, []byte(text), 0o644)
		})
		if err != nil {
			return err
		}
	}
	if err := os.WriteFile(filepath.Join(*out, "gnowork.toml"), nil, 0o644); err != nil {
		return err
	}
	fmt.Printf("wrote %d files to %s (%d with paths rewritten)\n", files, *out, changed)
	// nothing may still name the placeholder
	var left []string
	filepath.WalkDir(*out, func(path string, d fs.DirEntry, err error) error {
		if err == nil && !d.IsDir() {
			b, _ := os.ReadFile(path)
			if strings.Contains(string(b), "/"+*from+"/") && !strings.HasSuffix(path, "_filetest.gno") {
				for _, p := range pairs {
					if strings.Contains(string(b), p.old) {
						left = append(left, path)
					}
				}
			}
		}
		return nil
	})
	if len(left) > 0 {
		return fmt.Errorf("placeholder paths remain in: %s", strings.Join(left, ", "))
	}
	if !*verify {
		return finish()
	}
	cmd := exec.Command(*gnoBin, "test", "-update-golden-tests", "./...")
	cmd.Dir = *out
	if b, err := cmd.CombinedOutput(); err != nil {
		return fmt.Errorf("gno test on the copy: %v\n%s", err, tail(string(b), 3000))
	}
	cmd = exec.Command(*gnoBin, "test", "./...")
	cmd.Dir = *out
	if b, err := cmd.CombinedOutput(); err != nil {
		return fmt.Errorf("gno test on the copy after refreshing: %v\n%s", err, tail(string(b), 3000))
	}
	n := 0
	for _, top := range tops {
		err := filepath.WalkDir(filepath.Join(*src, top), func(path string, d fs.DirEntry, err error) error {
			if err != nil || d.IsDir() || !strings.HasSuffix(path, "_filetest.gno") {
				return err
			}
			rel, _ := filepath.Rel(*src, path)
			a, _ := os.ReadFile(path)
			b, err := os.ReadFile(filepath.Join(*out, rel))
			if err != nil {
				return err
			}
			oa, ob := outputOf(string(a)), outputOf(string(b))
			oa = rewrite(oa)
			if oa != ob {
				return fmt.Errorf("%s: output differs after the rewrite", rel)
			}
			n++
			return nil
		})
		if err != nil {
			return err
		}
	}
	fmt.Printf("tests pass on the copy; %d filetest outputs identical to the source\n", n)
	return finish()
}

// finish removes the test-only realm from the output, refuses to go on if
// anything of it is left, and prints what a deploy publishes.
func finish() error {
	if err := os.RemoveAll(filepath.Join(*out, "tests")); err != nil {
		return err
	}
	var found []string
	filepath.WalkDir(*out, func(path string, d fs.DirEntry, err error) error {
		if err == nil && strings.Contains(path, "fixture") {
			found = append(found, path)
		}
		return nil
	})
	if len(found) > 0 {
		return fmt.Errorf("the test fixture is still in the output: %s", strings.Join(found, ", "))
	}
	fmt.Println("deploy these two, the package first:")
	fmt.Printf("  package  gno.land/p/%s/rigging/%s   %s\n", *to, *ver, filepath.Join(*out, "p", "rigging"))
	fmt.Printf("  realm    gno.land/r/%s/cutloose/%s   %s\n", *to, *ver, filepath.Join(*out, "r", "cutloose"))
	return nil
}

func outputOf(s string) string {
	i := strings.Index(s, "\n// Output:\n")
	if i < 0 {
		return ""
	}
	j := strings.Index(s[i:], "\n// Realm:\n")
	if j < 0 {
		j = strings.Index(s[i:], "\n// Error:\n")
	}
	if j < 0 {
		return s[i:]
	}
	return s[i : i+j]
}

func tail(s string, n int) string {
	if len(s) > n {
		return "..." + s[len(s)-n:]
	}
	return s
}
